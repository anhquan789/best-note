import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { inviteRef, type InviteData } from './invite_common';
import { requireString } from './roles';
import { assertShared, roleOf, wsRef, writeAudit } from './workspace_common';

/** Thu hồi lời mời (owner/admin; lời mời vai admin chỉ owner thu hồi). Idempotent: thu hồi lại thành công, không ghi nhật ký thêm. */
export const revokeInvite = onCall(async (request) => {
  const caller = request.auth?.uid;
  if (!caller) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  const wid = requireString(request.data, 'workspaceId');
  const id = requireString(request.data, 'inviteId');
  assertShared(wid);

  const db = getFirestore();
  await db.runTransaction(async (txn) => {
    if (!(await txn.get(wsRef(db, wid))).exists) throw new HttpsError('not-found', 'Không có không gian này');
    const role = await roleOf(txn, db, wid, caller);
    if (role !== 'owner' && role !== 'admin') throw new HttpsError('permission-denied', 'Chỉ chủ sở hữu hoặc quản trị viên được thu hồi');
    const ref = inviteRef(db, wid, id);
    const snap = await txn.get(ref);
    const inv = snap.data() as InviteData | undefined;
    if (!inv) throw new HttpsError('not-found', 'Không có lời mời này');
    if (inv.role === 'admin' && role !== 'owner') throw new HttpsError('permission-denied', 'Chỉ chủ sở hữu được thu hồi lời mời quản trị viên');
    if (inv.revokedAt) return;
    txn.update(ref, { revokedAt: FieldValue.serverTimestamp() });
    writeAudit(txn, db, wid, { action: 'invite.revoke', actor: caller, detail: { inviteId: id } });
  });
  return { ok: true };
});
