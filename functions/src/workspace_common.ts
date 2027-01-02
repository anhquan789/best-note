import { DocumentReference, DocumentSnapshot, FieldValue, Firestore, Transaction } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import { RECENT_LOGIN_SECONDS } from './limits';
import { isRole, type Role } from './roles';

export function wsRef(db: Firestore, wid: string): DocumentReference {
  return db.collection('workspaces').doc(wid);
}

export function membershipRef(db: Firestore, uid: string, wid: string): DocumentReference {
  return db.collection('users').doc(uid).collection('memberships').doc(wid);
}

export function ownedLimitRef(db: Firestore, uid: string): DocumentReference {
  return db.collection('users').doc(uid).collection('limits').doc('workspaces');
}

/** Không gian cá nhân `p_<uid>` do client tự quản (Rules); các hàm quản trị thành viên chỉ áp dụng cho không gian chung. */
export function assertShared(wid: string): void {
  if (wid.startsWith('p_')) throw new HttpsError('failed-precondition', 'Không gian cá nhân không có thành viên khác');
}

/** Đọc vai trò của `uid` trong không gian (undefined nếu không phải thành viên) bên trong giao dịch. */
export async function roleOf(txn: Transaction, db: Firestore, wid: string, uid: string): Promise<Role | undefined> {
  const snap = await txn.get(wsRef(db, wid).collection('members').doc(uid));
  const r = snap.data()?.role;
  return snap.exists && isRole(r) ? r : undefined;
}

/** Không gian đang chờ xóa (`deleteAt`) thì không mở thêm quyền; rời, đuổi và thu hồi lời mời vẫn được. */
export function assertNotPendingDelete(ws: DocumentSnapshot): void {
  if (ws.data()?.deleteAt) throw new HttpsError('failed-precondition', 'pendingDeletion');
}

/** Thao tác không đảo ngược được đòi đăng nhập gần đây (`auth_time` của token, giây). */
export function assertRecentLogin(authTime: unknown): void {
  if (Date.now() / 1000 - Number(authTime ?? 0) > RECENT_LOGIN_SECONDS) throw new HttpsError('failed-precondition', 'recentLoginRequired');
}

/** Ghi một dòng nhật ký kiểm toán (chỉ mã người dùng và hành động, không nội dung). */
export function writeAudit(txn: Transaction, db: Firestore, wid: string, entry: { action: string; actor: string; target?: string; detail?: Record<string, string> }): void {
  txn.set(wsRef(db, wid).collection('audit').doc(), { ...entry, at: FieldValue.serverTimestamp() });
}
