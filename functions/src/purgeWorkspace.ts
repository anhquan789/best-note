import { FieldValue, getFirestore, Timestamp, type DocumentReference, type Firestore } from 'firebase-admin/firestore';
import { logger } from 'firebase-functions/v2';
import { onSchedule } from 'firebase-functions/v2/scheduler';
import { membershipRef, ownedLimitRef, wsRef } from './workspace_common';

/**
 * Đánh dấu bắt đầu xóa và hạ bộ đếm của chủ, trong MỘT giao dịch: dấu `purgeStartedAt` bảo đảm chỉ hạ một lần
 * dù chạy lại hay chạy song song. Trả `false` nếu không gian không còn hoặc không (còn) quá hạn.
 */
async function claim(db: Firestore, ref: DocumentReference, now: Date): Promise<boolean> {
  return db.runTransaction(async (txn) => {
    const data = (await txn.get(ref)).data();
    const deleteAt = data?.deleteAt as Timestamp | undefined;
    if (!deleteAt || deleteAt.toMillis() > now.getTime()) return false;
    if (data?.purgeStartedAt) return true; // lượt trước đứt giữa chừng: làm tiếp
    const limit = ownedLimitRef(db, String(data?.ownerUid));
    const snap = await txn.get(limit);
    // Chủ đã xóa tài khoản (`leaveAllWorkspaces` xóa bộ đếm) thì không tạo lại.
    if (snap.exists) txn.update(limit, { owned: Math.max(0, Number(snap.data()?.owned ?? 0) - 1), updatedAt: FieldValue.serverTimestamp() });
    txn.update(ref, { purgeStartedAt: FieldValue.serverTimestamp() });
    return true;
  });
}

/**
 * Xóa chỉ mục ngược, mọi tập con (members, invites, audit, dữ liệu) rồi mới đến tài liệu không gian.
 * Tài liệu gốc xóa SAU CÙNG nên đứt giữa chừng thì lượt sau vẫn tìm thấy; `members` xóa sau `memberships` vì là nguồn để gỡ.
 */
async function purgeOne(db: Firestore, wid: string): Promise<void> {
  const ref = wsRef(db, wid);
  const members = await ref.collection('members').listDocuments();
  const writer = db.bulkWriter();
  const deletes = members.map((m) => writer.delete(membershipRef(db, m.id, wid)));
  // Chờ cả từng lần xóa: lỗi phải ném ra TRƯỚC khi xóa `members`, để lượt sau còn nguồn mà gỡ.
  await Promise.all([...deletes, writer.close()]);
  for (const sub of await ref.listCollections()) await db.recursiveDelete(sub);
  await ref.delete();
}

/** Xóa thật mọi không gian đã quá hạn hoàn tác; trả số không gian đã xử lý. Idempotent. */
export async function purgeExpiredWorkspaces(db: Firestore, now: Date = new Date()): Promise<number> {
  const due = await db.collection('workspaces').where('deleteAt', '<=', Timestamp.fromDate(now)).get();
  let purged = 0;
  let failed = 0;
  for (const doc of due.docs) {
    try {
      if (!(await claim(db, doc.ref, now))) continue;
      await purgeOne(db, doc.id);
      purged++;
    } catch (error) {
      // Một không gian lỗi không chặn các không gian khác; lượt sau làm lại.
      failed++;
      logger.error('purgeWorkspace lỗi', { workspaceId: doc.id, error });
    }
  }
  logger.info('purgeWorkspace', { purged, failed });
  return purged;
}

/** Chạy hằng ngày. */
export const purgeWorkspace = onSchedule('every day 03:00', async () => {
  await purgeExpiredWorkspaces(getFirestore());
});
