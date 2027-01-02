import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { requireString } from './roles';
import { assertShared, membershipRef, roleOf, wsRef, writeAudit } from './workspace_common';

/**
 * Thành viên tự rời không gian. Owner không rời được: còn người khác thì phải chuyển quyền trước (`ownerMustTransfer`),
 * là người duy nhất thì đi đường xóa không gian (`onlyMember`, lát F4). Không có đường nào để không gian không còn owner.
 */
export const leaveWorkspace = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  const wid = requireString(request.data, 'workspaceId');
  assertShared(wid);

  const db = getFirestore();
  await db.runTransaction(async (txn) => {
    const ws = await txn.get(wsRef(db, wid));
    if (!ws.exists) throw new HttpsError('not-found', 'Không có không gian này');
    const role = await roleOf(txn, db, wid, uid);
    if (!role) throw new HttpsError('permission-denied', 'Bạn không thuộc không gian này');
    if (role === 'owner') {
      const only = Number(ws.data()?.memberCount ?? 1) <= 1;
      throw new HttpsError('failed-precondition', only ? 'onlyMember' : 'ownerMustTransfer');
    }
    txn.delete(wsRef(db, wid).collection('members').doc(uid));
    txn.delete(membershipRef(db, uid, wid));
    txn.update(wsRef(db, wid), { memberCount: FieldValue.increment(-1) });
    writeAudit(txn, db, wid, { action: 'member.leave', actor: uid, detail: { role } });
  });
  return { ok: true };
});
