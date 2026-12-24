import { FieldValue, getFirestore, Timestamp } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { requireString } from './roles';
import { assertShared, roleOf, wsRef, writeAudit } from './workspace_common';

/** Owner hoàn tác việc hẹn xóa khi còn trong hạn và `purgeWorkspace` chưa bắt đầu. */
export const undoDeleteWorkspace = onCall(async (request) => {
  const caller = request.auth?.uid;
  if (!caller) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  const wid = requireString(request.data, 'workspaceId');
  assertShared(wid);

  const db = getFirestore();
  await db.runTransaction(async (txn) => {
    const ws = await txn.get(wsRef(db, wid));
    if (!ws.exists) throw new HttpsError('not-found', 'Không có không gian này');
    if ((await roleOf(txn, db, wid, caller)) !== 'owner') throw new HttpsError('permission-denied', 'Chỉ chủ sở hữu hoàn tác được');
    const deleteAt = ws.data()?.deleteAt as Timestamp | undefined;
    if (!deleteAt) throw new HttpsError('failed-precondition', 'notPendingDelete');
    if (ws.data()?.purgeStartedAt || deleteAt.toMillis() <= Date.now()) throw new HttpsError('failed-precondition', 'undoExpired');
    txn.update(wsRef(db, wid), { deleteAt: FieldValue.delete(), deletionRequestedAt: FieldValue.delete() });
    writeAudit(txn, db, wid, { action: 'workspace.undoDelete', actor: caller });
  });
  return { ok: true };
});
