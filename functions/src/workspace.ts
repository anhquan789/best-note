import { getFirestore, FieldValue } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { OWNED_WORKSPACE_LIMIT } from './limits';
import { profileFromToken } from './profile';
import { membershipRef, ownedLimitRef, wsRef, writeAudit } from './workspace_common';

/**
 * Tạo không gian chung và đặt người gọi làm Chủ sở hữu.
 * Mọi thay đổi quyền đi qua Functions (client không ghi trực tiếp, xem firestore.rules).
 * Giới hạn số không gian một người làm chủ (gói free) kiểm bằng bộ đếm trong cùng giao dịch: hai lần gọi đồng thời không vượt giới hạn.
 */
export const createWorkspace = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Cần đăng nhập');

  const name = String(request.data?.name ?? '').trim();
  if (name.length < 1 || name.length > 80) {
    throw new HttpsError('invalid-argument', 'Tên không gian phải từ 1–80 ký tự');
  }

  const db = getFirestore();
  const ref = db.collection('workspaces').doc();
  await db.runTransaction(async (txn) => {
    const limRef = ownedLimitRef(db, uid);
    const owned = Number((await txn.get(limRef)).data()?.owned ?? 0);
    if (owned >= OWNED_WORKSPACE_LIMIT) {
      throw new HttpsError('resource-exhausted', `Mỗi người làm chủ tối đa ${OWNED_WORKSPACE_LIMIT} không gian`);
    }
    txn.set(limRef, { owned: owned + 1, updatedAt: FieldValue.serverTimestamp() }, { merge: true });
    txn.set(ref, { name, ownerUid: uid, plan: 'free', kind: 'shared', memberCount: 1, createdAt: FieldValue.serverTimestamp() });
    txn.set(ref.collection('members').doc(uid), { role: 'owner', joinedAt: FieldValue.serverTimestamp(), ...profileFromToken(request.auth?.token) });
    txn.set(membershipRef(db, uid, ref.id), { wid: ref.id, role: 'owner', joinedAt: FieldValue.serverTimestamp() });
    writeAudit(txn, db, ref.id, { action: 'workspace.create', actor: uid });
  });

  return { workspaceId: ref.id };
});
