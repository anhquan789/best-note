import { FieldValue, Timestamp, getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { INVITE_ROLES, inviteRef, isActive, newToken, takeRate, type InviteData } from './invite_common';
import { PLAN_LIMITS, RATE_LIMITS } from './limits';
import { requireString } from './roles';
import { assertNotPendingDelete, assertShared, roleOf, wsRef, writeAudit } from './workspace_common';

const DAY = 86_400_000;

function intIn(v: unknown, def: number, min: number, max: number, what: string): number {
  if (v === undefined || v === null) return def;
  if (typeof v !== 'number' || !Number.isInteger(v) || v < min || v > max) throw new HttpsError('invalid-argument', `${what} phải là số nguyên từ ${min} đến ${max}`);
  return v;
}

/**
 * Tạo liên kết mời (R3-DESIGN mục 5). Owner/admin; vai viewer/commenter/editor, riêng `admin` chỉ owner mời. Mặc định editor, hạn 7 ngày (tối đa 30), một lượt (tối đa 100).
 * Function sinh token, trả **một lần**; Firestore và nhật ký chỉ có băm/mã lời mời. Tối đa N lời mời còn hiệu lực mỗi không gian; giới hạn tần suất tạo theo người.
 */
export const createInvite = onCall(async (request) => {
  const caller = request.auth?.uid;
  if (!caller) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  const wid = requireString(request.data, 'workspaceId');
  const roleIn = request.data?.role ?? 'editor';
  if (typeof roleIn !== 'string' || ![...INVITE_ROLES, 'admin'].includes(roleIn)) throw new HttpsError('invalid-argument', 'Vai trò không hợp lệ');
  const days = intIn(request.data?.expiresInDays, 7, 1, 30, 'expiresInDays');
  const maxUses = intIn(request.data?.maxUses, 1, 1, 100, 'maxUses');
  assertShared(wid);

  const db = getFirestore();
  await takeRate(db, caller, 'inviteCreate', RATE_LIMITS.createPerHour, 3_600_000);
  const { token, hash, id } = newToken(wid);
  const expiresAt = Timestamp.fromMillis(Date.now() + days * DAY);
  await db.runTransaction(async (txn) => {
    const ws = await txn.get(wsRef(db, wid));
    if (!ws.exists) throw new HttpsError('not-found', 'Không có không gian này');
    const callerRole = await roleOf(txn, db, wid, caller);
    if (callerRole !== 'owner' && callerRole !== 'admin') throw new HttpsError('permission-denied', 'Chỉ chủ sở hữu hoặc quản trị viên được mời');
    if (roleIn === 'admin' && callerRole !== 'owner') throw new HttpsError('permission-denied', 'Chỉ chủ sở hữu được mời quản trị viên');
    assertNotPendingDelete(ws);
    const all = await txn.get(wsRef(db, wid).collection('invites'));
    const now = Date.now();
    const active = all.docs.filter((d) => isActive(d.data() as InviteData, now)).length;
    if (active >= PLAN_LIMITS.free.activeInvites) throw new HttpsError('resource-exhausted', `Tối đa ${PLAN_LIMITS.free.activeInvites} liên kết mời còn hiệu lực`);
    txn.set(inviteRef(db, wid, id), { tokenHash: hash, role: roleIn, createdBy: caller, createdAt: FieldValue.serverTimestamp(), expiresAt, maxUses, uses: 0 });
    writeAudit(txn, db, wid, { action: 'invite.create', actor: caller, detail: { inviteId: id, role: roleIn } });
  });
  return { inviteId: id, token, expiresAt: expiresAt.toMillis() };
});
