import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { OWNED_WORKSPACE_LIMIT, RECENT_LOGIN_SECONDS } from './limits';
import { requireString } from './roles';
import { assertShared, membershipRef, ownedLimitRef, roleOf, wsRef, writeAudit } from './workspace_common';

/**
 * Owner chuyển quyền cho một thành viên khác; owner cũ thành admin (R3-DESIGN mục 4, 5).
 * Đổi vai hai người, `ownerUid` và bộ đếm không gian làm chủ của hai bên trong CÙNG giao dịch: luôn đúng một owner
 * và người nhận không vượt giới hạn, kể cả khi gọi đồng thời. Đòi đăng nhập gần đây (`auth_time`).
 */
export const transferOwnership = onCall(async (request) => {
  const caller = request.auth?.uid;
  if (!caller) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  const wid = requireString(request.data, 'workspaceId');
  const target = requireString(request.data, 'targetUid');
  assertShared(wid);
  const authTime = Number(request.auth?.token.auth_time ?? 0);

  const db = getFirestore();
  await db.runTransaction(async (txn) => {
    const ws = await txn.get(wsRef(db, wid));
    if (!ws.exists) throw new HttpsError('not-found', 'Không có không gian này');
    if ((await roleOf(txn, db, wid, caller)) !== 'owner') throw new HttpsError('permission-denied', 'Chỉ chủ sở hữu chuyển được quyền');
    if (Date.now() / 1000 - authTime > RECENT_LOGIN_SECONDS) throw new HttpsError('failed-precondition', 'recentLoginRequired');
    if (ws.data()?.deleteAt) throw new HttpsError('failed-precondition', 'pendingDeletion');
    if (target === caller) throw new HttpsError('invalid-argument', 'Bạn đang là chủ sở hữu');
    const targetRole = await roleOf(txn, db, wid, target);
    if (!targetRole) throw new HttpsError('not-found', 'Người này không thuộc không gian');

    const fromLimit = ownedLimitRef(db, caller);
    const toLimit = ownedLimitRef(db, target);
    const fromOwned = Number((await txn.get(fromLimit)).data()?.owned ?? 0);
    const toOwned = Number((await txn.get(toLimit)).data()?.owned ?? 0);
    if (toOwned >= OWNED_WORKSPACE_LIMIT) {
      throw new HttpsError('resource-exhausted', `Người nhận đã làm chủ tối đa ${OWNED_WORKSPACE_LIMIT} không gian`);
    }

    const updatedAt = FieldValue.serverTimestamp();
    txn.update(wsRef(db, wid), { ownerUid: target });
    txn.update(wsRef(db, wid).collection('members').doc(caller), { role: 'admin' });
    txn.update(wsRef(db, wid).collection('members').doc(target), { role: 'owner' });
    txn.update(membershipRef(db, caller, wid), { role: 'admin', updatedAt });
    txn.update(membershipRef(db, target, wid), { role: 'owner', updatedAt });
    txn.set(fromLimit, { owned: Math.max(0, fromOwned - 1), updatedAt }, { merge: true });
    txn.set(toLimit, { owned: toOwned + 1, updatedAt }, { merge: true });
    writeAudit(txn, db, wid, { action: 'ownership.transfer', actor: caller, target, detail: { targetFrom: targetRole } });
  });
  return { ok: true };
});
