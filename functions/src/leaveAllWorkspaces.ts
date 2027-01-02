import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { assertRecentLogin, membershipRef, roleOf, wsRef, writeAudit } from './workspace_common';

/** Lỗi khi còn làm chủ không gian chưa hẹn xóa; `details.workspaceIds` để app chỉ ra nơi cần chuyển quyền hoặc xóa. */
function mustTransfer(workspaceIds: string[]): HttpsError {
  return new HttpsError('failed-precondition', 'ownerMustTransfer', { workspaceIds });
}

/**
 * Rời mọi không gian chung trước khi xóa tài khoản (Q186); xóa luôn `users/{uid}/limits`. Không đụng `p_<uid>` (client tự xóa).
 * Còn làm chủ không gian chưa hẹn xóa thì không đổi gì. Mỗi không gian một giao dịch nên đứt giữa chừng thì gọi lại là xong tiếp;
 * giao dịch kiểm lại vai, nên nếu vừa được chuyển quyền chủ trong lúc đang rời thì dừng, không để không gian mất chủ.
 * Chủ của không gian ĐANG CHỜ XÓA được rời: không gian đó chỉ còn chờ `purgeWorkspace`.
 */
export const leaveAllWorkspaces = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  assertRecentLogin(request.auth?.token.auth_time);

  const db = getFirestore();
  const user = db.collection('users').doc(uid);
  const wids = (await user.collection('memberships').listDocuments()).map((d) => d.id).filter((id) => !id.startsWith('p_'));

  const owned: string[] = [];
  for (const wid of wids) {
    const [ws, member] = await db.getAll(wsRef(db, wid), wsRef(db, wid).collection('members').doc(uid));
    if (member.data()?.role === 'owner' && !ws.data()?.deleteAt) owned.push(wid);
  }
  if (owned.length > 0) throw mustTransfer(owned);

  let left = 0;
  for (const wid of wids) {
    const removed = await db.runTransaction(async (txn) => {
      const ws = await txn.get(wsRef(db, wid));
      const role = await roleOf(txn, db, wid, uid);
      if (role === 'owner' && !ws.data()?.deleteAt) throw mustTransfer([wid]);
      txn.delete(membershipRef(db, uid, wid));
      // Chỉ mục cũ (đã không còn là thành viên): chỉ gỡ chỉ mục, không trừ số thành viên lần nữa.
      if (!role || !ws.exists) return false;
      txn.delete(wsRef(db, wid).collection('members').doc(uid));
      txn.update(wsRef(db, wid), { memberCount: FieldValue.increment(-1) });
      writeAudit(txn, db, wid, { action: 'member.leave', actor: uid, detail: { role, via: 'accountDelete' } });
      return true;
    });
    if (removed) left++;
  }

  const batch = db.batch();
  for (const doc of await user.collection('limits').listDocuments()) batch.delete(doc);
  await batch.commit();
  return { ok: true, left };
});
