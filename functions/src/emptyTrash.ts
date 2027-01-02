import { FieldValue, getFirestore, Timestamp, type DocumentReference, type Firestore } from 'firebase-admin/firestore';
import { logger } from 'firebase-functions/v2';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { TRASH_RETENTION } from './limits';

/**
 * Xóa hẳn ghi chú nằm trong thùng rác quá 30 ngày ở không gian CHUNG; trả số ghi chú đã xóa. Idempotent.
 * Không gian cá nhân do app tự dọn (Q264); không gian đang chờ xóa thì để nguyên vì còn hoàn tác được.
 *
 * Ghi tombstone giống app (`purged`, xóa nội dung, tăng revision) để máy khách kéo về và gỡ bản cục bộ; nhánh con do `purgeNoteChildren` dọn.
 * `trashedAt` có thể do máy khách ghi theo giờ máy, nên đòi cả `updatedAt` (giờ máy chủ, Rules ép) cũng đã quá hạn.
 * [beforeWrite] chỉ để test chen vào giữa lúc đọc danh sách và lúc ghi.
 */
export async function emptyOldTrash(db: Firestore, now: Date = new Date(), batchSize: number = TRASH_RETENTION.batch, beforeWrite?: (note: DocumentReference) => Promise<void>): Promise<number> {
  const cutoff = Timestamp.fromMillis(now.getTime() - TRASH_RETENTION.days * 86_400_000);
  let purged = 0;
  let failed = 0;
  for (const ws of await db.collection('workspaces').listDocuments()) {
    if (ws.id.startsWith('p_')) continue;
    try {
      if ((await ws.get()).data()?.deleteAt !== undefined) continue;
      const old = ws.collection('notes').where('trashedAt', '<=', cutoff).orderBy('trashedAt').limit(batchSize);
      // Phân trang bằng con trỏ: tombstone do app ghi vẫn còn `trashedAt` nên truy vấn lại từ đầu sẽ gặp lại chúng mãi.
      for (let page = await old.get(); !page.empty; page = await old.startAfter(page.docs[page.docs.length - 1]).get()) {
        for (const doc of page.docs) {
          if (doc.data().purged === true) continue;
          try {
            await beforeWrite?.(doc.ref);
            if (await purgeNote(db, ws, doc.ref, cutoff)) purged++;
          } catch (error) {
            failed++;
            logger.error('emptyTrash lỗi', { workspaceId: ws.id, noteId: doc.id, error });
          }
        }
      }
    } catch (error) {
      // Một không gian lỗi không chặn các không gian khác; lượt sau làm lại.
      failed++;
      logger.error('emptyTrash lỗi', { workspaceId: ws.id, error });
    }
  }
  logger.info('emptyTrash', { purged, failed });
  return purged;
}

/** Kiểm lại TRONG transaction rồi mới ghi: ghi chú vừa khôi phục (hoặc bỏ lại vào thùng rác) thì không đụng. */
function purgeNote(db: Firestore, ws: DocumentReference, note: DocumentReference, cutoff: Timestamp): Promise<boolean> {
  const old = (v: unknown) => v instanceof Timestamp && v.toMillis() <= cutoff.toMillis();
  return db.runTransaction(async (txn) => {
    const cur = (await txn.get(note)).data();
    if (!cur || cur.purged === true || !old(cur.trashedAt) || !old(cur.updatedAt)) return false;
    const links = await txn.get(ws.collection('eventNotes').where('noteId', '==', note.id));
    const stamp = { updatedAt: FieldValue.serverTimestamp(), updatedBy: 'system' };
    txn.update(note, { purged: true, title: '', blocks: [], tagIds: [], trashedAt: null, deletedBy: FieldValue.delete(), revision: Number(cur.revision ?? 0) + 1, lastBumps: 1, ...stamp });
    for (const link of links.docs) txn.update(link.ref, { purged: true, noteId: '', ...stamp });
    return true;
  });
}

/** Chạy hằng ngày. */
export const emptyTrash = onSchedule({ schedule: 'every day 04:30', timeoutSeconds: 540 }, async () => {
  await emptyOldTrash(getFirestore());
});
