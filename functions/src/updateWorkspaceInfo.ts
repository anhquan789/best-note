import { getFirestore } from 'firebase-admin/firestore';
import { HttpsError, onCall } from 'firebase-functions/v2/https';
import { WORKSPACE_COLOR_COUNT } from './limits';
import { requireString } from './roles';
import { assertNotPendingDelete, assertShared, roleOf, wsRef, writeAudit } from './workspace_common';

/**
 * Đổi tên và màu không gian chung (Q190). Chủ sở hữu và quản trị viên; tên 1–80 như `createWorkspace`; màu là chỉ số trong bảng của app.
 * Từ chối khi đang chờ xóa. Không đổi gì thì không ghi; nhật ký không chứa tên.
 */
export const updateWorkspaceInfo = onCall(async (request) => {
  const caller = request.auth?.uid;
  if (!caller) throw new HttpsError('unauthenticated', 'Cần đăng nhập');
  const wid = requireString(request.data, 'workspaceId');
  const name = typeof request.data?.name === 'string' ? request.data.name.trim() : '';
  if (name.length < 1 || name.length > 80) throw new HttpsError('invalid-argument', 'Tên không gian phải từ 1–80 ký tự');
  const colorIndex = request.data?.colorIndex;
  if (!Number.isInteger(colorIndex) || colorIndex < 0 || colorIndex >= WORKSPACE_COLOR_COUNT) throw new HttpsError('invalid-argument', 'Màu không hợp lệ');
  assertShared(wid);

  const db = getFirestore();
  await db.runTransaction(async (txn) => {
    const ws = await txn.get(wsRef(db, wid));
    if (!ws.exists) throw new HttpsError('not-found', 'Không có không gian này');
    const role = await roleOf(txn, db, wid, caller);
    if (role !== 'owner' && role !== 'admin') throw new HttpsError('permission-denied', 'Chỉ chủ sở hữu hoặc quản trị viên được đổi');
    assertNotPendingDelete(ws);
    if (ws.data()?.name === name && ws.data()?.colorIndex === colorIndex) return;
    txn.update(wsRef(db, wid), { name, colorIndex });
    writeAudit(txn, db, wid, { action: 'workspace.updateInfo', actor: caller });
  });
  return { ok: true };
});
