import { HttpsError } from 'firebase-functions/v2/https';

/** Vai trò thành viên, thứ tự quyền giảm dần (nguồn: firebase/permissions.json). */
export const ROLES = ['owner', 'admin', 'editor', 'commenter', 'viewer'] as const;
export type Role = (typeof ROLES)[number];

/** Vai gán được qua setMemberRole: không bao giờ `owner` (chuyển quyền là hàm riêng, lát F4). */
export const ASSIGNABLE_ROLES = ['admin', 'editor', 'commenter', 'viewer'] as const;
export type AssignableRole = (typeof ASSIGNABLE_ROLES)[number];

export function isRole(v: unknown): v is Role {
  return typeof v === 'string' && (ROLES as readonly string[]).includes(v);
}

export function isAssignableRole(v: unknown): v is AssignableRole {
  return typeof v === 'string' && (ASSIGNABLE_ROLES as readonly string[]).includes(v);
}

/** Người gọi có được tác động lên thành viên `target` (đổi vai/đuổi) không. Owner: mọi người trừ chính owner; admin: chỉ vai thấp hơn admin. */
export function canManage(caller: Role, target: Role): boolean {
  if (caller === 'owner') return target !== 'owner';
  if (caller === 'admin') return target === 'editor' || target === 'commenter' || target === 'viewer';
  return false;
}

/** Đọc chuỗi bắt buộc từ dữ liệu gọi hàm. */
export function requireString(data: unknown, key: string): string {
  const v = (data as Record<string, unknown> | undefined)?.[key];
  if (typeof v !== 'string' || v.length < 1 || v.length > 200) throw new HttpsError('invalid-argument', `Thiếu hoặc sai ${key}`);
  return v;
}
