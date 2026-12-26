import { getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { invalidInvite, inviteRef, isActive, parseToken, takeRate, type InviteData } from './invite_common';
import { RATE_LIMITS } from './limits';
import { wsRef } from './workspace_common';

/**
 * Xem trước lời mời trước khi tham gia: tên không gian và vai. Không lộ thành viên, mã người hay lý do hỏng
 * (sai/hết hạn/thu hồi/hết lượt/không gian không có đều cho CÙNG một lỗi). Giới hạn tần suất tính cả lần đoán sai.
 */
export const previewInvite = onCall(async (request) => {
  const uid = request.auth?.uid;
  if (!uid) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  const db = getFirestore();
  await takeRate(db, uid, 'inviteCheck', RATE_LIMITS.checkPerMinute, 60_000);
  const { wid, hash, id } = parseToken(request.data?.token);
  const [inv, ws] = await Promise.all([inviteRef(db, wid, id).get(), wsRef(db, wid).get()]);
  const data = inv.data() as InviteData | undefined;
  if (!data || data.tokenHash !== hash || !ws.exists || !isActive(data, Date.now()) || ws.data()?.deleteAt) throw invalidInvite();
  return { workspaceName: String(ws.data()?.name ?? ''), role: data.role };
});
