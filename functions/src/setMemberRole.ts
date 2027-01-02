import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { canManage, isAssignableRole, requireString } from './roles';
import { assertNotPendingDelete, assertShared, membershipRef, roleOf, wsRef, writeAudit } from './workspace_common';

/**
 * Đổi vai trò một thành viên (R3-DESIGN mục 4, 5). Owner đặt được admin/editor/commenter/viewer cho mọi người trừ chính owner;
 * admin chỉ tác động editor/commenter/viewer và không tạo được admin. Không ai đổi vai của chính mình; `owner` không gán được ở đây.
 */
export const setMemberRole = onCall(async (request) => {
  const caller = request.auth?.uid;
  if (!caller) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  const wid = requireString(request.data, 'workspaceId');
  const target = requireString(request.data, 'targetUid');
  const role = request.data?.role;
  if (!isAssignableRole(role)) throw new HttpsError('invalid-argument', 'Vai trò không hợp lệ');
  assertShared(wid);

  const db = getFirestore();
  await db.runTransaction(async (txn) => {
    const ws = await txn.get(wsRef(db, wid));
    if (!ws.exists) throw new HttpsError('not-found', 'Không có không gian này');
    const callerRole = await roleOf(txn, db, wid, caller);
    if (!callerRole) throw new HttpsError('permission-denied', 'Bạn không thuộc không gian này');
    if (caller === target) throw new HttpsError('permission-denied', 'Không tự đổi vai của chính mình');
    const targetRole = await roleOf(txn, db, wid, target);
    if (!targetRole) throw new HttpsError('not-found', 'Người này không thuộc không gian');
    if (!canManage(callerRole, targetRole) || (callerRole === 'admin' && role === 'admin')) {
      throw new HttpsError('permission-denied', 'Vai trò của bạn không đủ quyền');
    }
    assertNotPendingDelete(ws);
    txn.update(wsRef(db, wid).collection('members').doc(target), { role });
    txn.update(membershipRef(db, target, wid), { role, updatedAt: FieldValue.serverTimestamp() });
    writeAudit(txn, db, wid, { action: 'member.setRole', actor: caller, target, detail: { from: targetRole, to: role } });
  });
  return { ok: true };
});
