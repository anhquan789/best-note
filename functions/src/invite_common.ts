import { createHash, randomBytes } from 'node:crypto';
import { DocumentReference, Firestore, Timestamp } from 'firebase-admin/firestore';
import { HttpsError } from 'firebase-functions/v2/https';
import { wsRef } from './workspace_common';

export const INVITE_ROLES = ['viewer', 'commenter', 'editor'] as const;

/** Token = `<mã không gian>.<256 bit ngẫu nhiên base64url>`. Chỉ phần bí mật được băm; mã không gian cho phép tra thẳng, không phải quét. */
export function newToken(wid: string): { token: string; hash: string; id: string } {
  const secret = randomBytes(32).toString('base64url');
  const hash = hashSecret(secret);
  return { token: `${wid}.${secret}`, hash, id: hash.slice(0, 16) };
}

export function hashSecret(secret: string): string {
  return createHash('sha256').update(secret).digest('hex');
}

/** Một thông báo duy nhất cho mọi lý do hỏng (sai, hết hạn, thu hồi, hết lượt, không gian không có): không lộ gì cho người dò. */
export function invalidInvite(): HttpsError {
  return new HttpsError('not-found', 'Liên kết mời không hợp lệ hoặc đã hết hiệu lực');
}

export interface ParsedToken { wid: string; hash: string; id: string }

/** Tách token; sai định dạng thì ném lỗi đồng nhất. */
export function parseToken(token: unknown): ParsedToken {
  if (typeof token !== 'string' || token.length > 300) throw invalidInvite();
  const i = token.indexOf('.');
  if (i < 1 || i === token.length - 1) throw invalidInvite();
  const wid = token.slice(0, i);
  const hash = hashSecret(token.slice(i + 1));
  return { wid, hash, id: hash.slice(0, 16) };
}

export function inviteRef(db: Firestore, wid: string, id: string): DocumentReference {
  return wsRef(db, wid).collection('invites').doc(id);
}

export interface InviteData { tokenHash: string; role: string; createdBy: string; expiresAt: Timestamp; maxUses: number; uses: number; revokedAt?: Timestamp }

/** Còn hiệu lực: chưa thu hồi, chưa hết hạn, còn lượt. */
export function isActive(inv: InviteData, now: number): boolean {
  return !inv.revokedAt && inv.expiresAt.toMillis() > now && inv.uses < inv.maxUses;
}

/**
 * Lấy một lượt trong bộ đếm tần suất của `uid` (giao dịch RIÊNG, cam kết kể cả khi bước sau ném lỗi, nên lần đoán sai vẫn bị tính).
 * Cửa sổ cố định: hết `windowMs` thì đếm lại từ 0.
 */
export async function takeRate(db: Firestore, uid: string, bucket: string, max: number, windowMs: number): Promise<void> {
  const ref = db.collection('users').doc(uid).collection('limits').doc(bucket);
  await db.runTransaction(async (txn) => {
    const d = (await txn.get(ref)).data();
    const now = Date.now();
    const fresh = !d || now - Number(d.windowStart) >= windowMs;
    const count = fresh ? 0 : Number(d.count);
    if (count >= max) throw new HttpsError('resource-exhausted', 'Thao tác quá nhanh, hãy thử lại sau');
    txn.set(ref, { windowStart: fresh ? now : d!.windowStart, count: count + 1 });
  });
}
