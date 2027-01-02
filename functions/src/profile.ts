import { PROFILE_LIMITS } from './limits';

export interface MemberProfile { displayName?: string; photoUrl?: string }

/** Cắt theo giới hạn UTF-16 mà không xé đôi cặp surrogate. */
function truncate(s: string, max: number): string {
  let out = '';
  for (const ch of s) {
    if (out.length + ch.length > max) break;
    out += ch;
  }
  return out;
}

/**
 * Hồ sơ hiển thị lưu trong `members/{uid}` (R3-DESIGN mục 10 câu 7). CHỈ lấy từ token đăng nhập của chính người đó (không nhận từ dữ liệu client).
 * Không bao giờ ghi email: tên trùng email hoặc trông như email thì bỏ; thiếu tên thì bỏ trường, không điền thay thế. Ảnh chỉ nhận `https`.
 */
export function profileFromToken(token: Record<string, unknown> | undefined): MemberProfile {
  const out: MemberProfile = {};
  const name = typeof token?.name === 'string' ? token.name.trim() : '';
  const email = typeof token?.email === 'string' ? token.email.toLowerCase() : '';
  if (name && name.toLowerCase() !== email && !/\S@\S+\.\S/.test(name)) out.displayName = truncate(name, PROFILE_LIMITS.displayName).trim();
  const picture = token?.picture;
  // Cắt URL sẽ làm hỏng liên kết, nên quá dài thì bỏ.
  if (typeof picture === 'string' && picture.length <= PROFILE_LIMITS.photoUrl && URL.canParse(picture) && new URL(picture).protocol === 'https:') {
    out.photoUrl = picture;
  }
  return out;
}
