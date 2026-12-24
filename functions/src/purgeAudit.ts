import { getFirestore, Timestamp, type Firestore } from 'firebase-admin/firestore';
import { logger } from 'firebase-functions/v2';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { AUDIT_RETENTION } from './limits';

/**
 * Xóa nhật ký kiểm toán cũ hơn 90 ngày, theo lô; trả số bản ghi đã xóa. Idempotent.
 * Truy vấn từng không gian (chỉ mục một trường có sẵn) thay vì collection group (cần cấu hình chỉ mục riêng).
 * Không gian cá nhân `p_<uid>` không có nhật ký (client không ghi được) nên bỏ qua.
 */
export async function purgeOldAudit(db: Firestore, now: Date = new Date(), batchSize: number = AUDIT_RETENTION.batch): Promise<number> {
  const cutoff = Timestamp.fromMillis(now.getTime() - AUDIT_RETENTION.days * 86_400_000);
  let deleted = 0;
  let failed = 0;
  for (const ws of await db.collection('workspaces').listDocuments()) {
    if (ws.id.startsWith('p_')) continue;
    try {
      const old = ws.collection('audit').where('at', '<', cutoff).limit(batchSize);
      for (let page = await old.get(); !page.empty; page = await old.get()) {
        const batch = db.batch();
        for (const doc of page.docs) batch.delete(doc.ref);
        await batch.commit();
        deleted += page.size;
      }
    } catch (error) {
      // Một không gian lỗi không chặn các không gian khác; lượt sau làm lại.
      failed++;
      logger.error('purgeAudit lỗi', { workspaceId: ws.id, error });
    }
  }
  logger.info('purgeAudit', { deleted, failed });
  return deleted;
}

/** Chạy hằng ngày. */
export const purgeAudit = onSchedule({ schedule: 'every day 04:00', timeoutSeconds: 540 }, async () => {
  await purgeOldAudit(getFirestore());
});
