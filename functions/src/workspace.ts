import { getFirestore, FieldValue } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';

/**
 * Tạo không gian làm việc và đặt người gọi làm Chủ sở hữu.
 * Mọi thay đổi quyền đi qua Functions (client không ghi trực tiếp, xem firestore.rules).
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
  const batch = db.batch();
  batch.set(ref, { name, ownerUid: uid, plan: 'free', createdAt: FieldValue.serverTimestamp() });
  batch.set(ref.collection('members').doc(uid), { role: 'owner', joinedAt: FieldValue.serverTimestamp() });
  await batch.commit();

  return { workspaceId: ref.id };
});
