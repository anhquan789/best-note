import { FieldValue, getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { takeRate } from './invite_common';
import { RATE_LIMITS } from './limits';
import { profileFromToken } from './profile';
import { wsRef, writeAudit } from './workspace_common';

/**
 * Đưa tên/ảnh trong token hiện tại của người gọi vào `members/{uid}` của mọi không gian họ thuộc (gọi sau khi đổi tên; client cần làm mới token trước).
 * Chỉ sửa hồ sơ của CHÍNH người gọi, không đụng `role`; trường không còn trong token thì xóa. Idempotent: không đổi thì không ghi.
 */
export const syncMemberProfile = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  const db = getFirestore();
  await takeRate(db, uid, 'profileSync', RATE_LIMITS.profileSyncPerHour, 3_600_000);
  const profile = profileFromToken(request.auth?.token);
  const memberships = await db.collection('users').doc(uid).collection('memberships').listDocuments();

  let updated = 0;
  for (const { id: wid } of memberships) {
    const ref = wsRef(db, wid).collection('members').doc(uid);
    const changed = await db.runTransaction(async (txn) => {
      const member = (await txn.get(ref)).data();
      // Chỉ mục cũ: không tạo lại thành viên đã bị gỡ.
      if (!member || (member.displayName === profile.displayName && member.photoUrl === profile.photoUrl)) return false;
      txn.update(ref, {
        displayName: profile.displayName ?? FieldValue.delete(),
        photoUrl: profile.photoUrl ?? FieldValue.delete(),
      });
      writeAudit(txn, db, wid, { action: 'member.syncProfile', actor: uid });
      return true;
    });
    if (changed) updated++;
  }
  return { ok: true, updated };
});
