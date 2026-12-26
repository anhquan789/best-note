import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { canManage, requireString } from './roles';
import { assertShared, membershipRef, roleOf, wsRef, writeAudit } from './workspace_common';

/**
 * Đuổi một thành viên khỏi không gian (R3-DESIGN mục 5). Owner đuổi được mọi người trừ chính owner; admin chỉ đuổi editor/commenter/viewer.
 * Tự rời dùng `leaveWorkspace`. Mất quyền có hiệu lực ngay (Rules đọc `members/{uid}` ở mỗi thao tác).
 */
export const removeMember = onCall(async (request) => {
  const caller = request.auth?.uid;
  if (!caller) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  const wid = requireString(request.data, 'workspaceId');
  const target = requireString(request.data, 'targetUid');
  assertShared(wid);

  const db = getFirestore();
  await db.runTransaction(async (txn) => {
    if (!(await txn.get(wsRef(db, wid))).exists) throw new HttpsError('not-found', 'Không có không gian này');
    const callerRole = await roleOf(txn, db, wid, caller);
    if (!callerRole) throw new HttpsError('permission-denied', 'Bạn không thuộc không gian này');
    if (caller === target) throw new HttpsError('permission-denied', 'Muốn rời không gian hãy dùng leaveWorkspace');
    const targetRole = await roleOf(txn, db, wid, target);
    if (!targetRole) throw new HttpsError('not-found', 'Người này không thuộc không gian');
    if (!canManage(callerRole, targetRole)) throw new HttpsError('permission-denied', 'Vai trò của bạn không đủ quyền');
    txn.delete(wsRef(db, wid).collection('members').doc(target));
    txn.delete(membershipRef(db, target, wid));
    txn.update(wsRef(db, wid), { memberCount: FieldValue.increment(-1) });
    writeAudit(txn, db, wid, { action: 'member.remove', actor: caller, target, detail: { role: targetRole } });
  });
  return { ok: true };
});
