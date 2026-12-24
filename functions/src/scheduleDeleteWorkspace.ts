import { FieldValue, getFirestore, Timestamp } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { DELETE_UNDO_DAYS } from './limits';
import { requireString } from './roles';
import { assertShared, roleOf, wsRef, writeAudit } from './workspace_common';

/**
 * Owner hẹn xóa không gian: đặt `deleteAt` = bây giờ + 14 ngày; `purgeWorkspace` xóa thật sau hạn.
 * Gọi lại khi đang chờ xóa trả về hạn cũ (không gia hạn). `confirmName` (nếu gửi) phải đúng tên không gian.
 */
export const scheduleDeleteWorkspace = onCall(async (request) => {
  const caller = request.auth?.uid;
  if (!caller) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  const wid = requireString(request.data, 'workspaceId');
  assertShared(wid);
  const confirmName = request.data?.confirmName;

  const db = getFirestore();
  const deleteAt = await db.runTransaction(async (txn) => {
    const ws = await txn.get(wsRef(db, wid));
    if (!ws.exists) throw new HttpsError('not-found', 'Không có không gian này');
    if ((await roleOf(txn, db, wid, caller)) !== 'owner') throw new HttpsError('permission-denied', 'Chỉ chủ sở hữu xóa được không gian');
    if (confirmName !== undefined && String(confirmName).trim() !== ws.data()?.name) {
      throw new HttpsError('failed-precondition', 'nameMismatch');
    }
    const pending = ws.data()?.deleteAt as Timestamp | undefined;
    if (pending) return pending.toMillis();

    const at = Date.now() + DELETE_UNDO_DAYS * 24 * 60 * 60 * 1000;
    txn.update(wsRef(db, wid), { deletionRequestedAt: FieldValue.serverTimestamp(), deleteAt: Timestamp.fromMillis(at) });
    writeAudit(txn, db, wid, { action: 'workspace.scheduleDelete', actor: caller });
    return at;
  });
  return { ok: true, deleteAt };
});
