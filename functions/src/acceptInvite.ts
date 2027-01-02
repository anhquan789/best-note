import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { invalidInvite, inviteRef, isActive, parseToken, takeRate, type InviteData } from './invite_common';
import { PLAN_LIMITS, RATE_LIMITS } from './limits';
import { profileFromToken } from './profile';
import { membershipRef, roleOf, wsRef, writeAudit } from './workspace_common';

/**
 * Nhận lời mời (giao dịch): kiểm băm, hạn, thu hồi, lượt, giới hạn thành viên của gói; thêm `members` + `memberships`, `uses+1`, `memberCount+1`, nhật ký.
 * Idempotent: đã là thành viên thì trả thành công NGAY (kể cả khi lời mời đã hết lượt/hạn), không đổi vai (không nâng, không hạ), không tốn lượt.
 */
export const acceptInvite = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  const db = getFirestore();
  await takeRate(db, uid, 'inviteCheck', RATE_LIMITS.checkPerMinute, 60_000);
  const { wid, hash, id } = parseToken(request.data?.token);

  return db.runTransaction(async (txn) => {
    const invRef = inviteRef(db, wid, id);
    const [invSnap, wsSnap] = await Promise.all([txn.get(invRef), txn.get(wsRef(db, wid))]);
    const inv = invSnap.data() as InviteData | undefined;
    if (!inv || inv.tokenHash !== hash || !wsSnap.exists) throw invalidInvite();

    const existing = await roleOf(txn, db, wid, uid);
    if (existing) return { workspaceId: wid, role: existing, alreadyMember: true };

    // Đang chờ xóa: không nhận người mới (tránh chỉ mục mồ côi khi purge chạy).
    if (!isActive(inv, Date.now()) || wsSnap.data()?.deleteAt) throw invalidInvite();
    const count = Number(wsSnap.data()?.memberCount ?? 0);
    if (count >= PLAN_LIMITS.free.members) throw new HttpsError('resource-exhausted', `Không gian đã đủ ${PLAN_LIMITS.free.members} thành viên (gói miễn phí)`);

    txn.set(wsRef(db, wid).collection('members').doc(uid), { role: inv.role, joinedAt: FieldValue.serverTimestamp(), invitedBy: inv.createdBy, joinedVia: 'link', ...profileFromToken(request.auth?.token) });
    txn.set(membershipRef(db, uid, wid), { wid, role: inv.role, joinedAt: FieldValue.serverTimestamp() });
    txn.update(wsRef(db, wid), { memberCount: FieldValue.increment(1) });
    txn.update(invRef, { uses: FieldValue.increment(1), lastUsedAt: FieldValue.serverTimestamp() });
    writeAudit(txn, db, wid, { action: 'member.join', actor: uid, detail: { via: 'link', inviteId: id, role: inv.role } });
    return { workspaceId: wid, role: inv.role, alreadyMember: false };
  });
});
