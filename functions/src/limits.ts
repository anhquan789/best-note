/** Giới hạn theo gói: MỘT chỗ duy nhất (R3-DESIGN mục 10 câu 2). Hằng số phía app/ma trận quyền phải khớp khi cần. */
export const PLAN_LIMITS = {
  free: { ownedWorkspaces: 3, members: 5, activeInvites: 20 },
} as const;

/** Số không gian chung tối đa một người được làm chủ (gói free). */
export const OWNED_WORKSPACE_LIMIT = PLAN_LIMITS.free.ownedWorkspaces;

/** Giới hạn tần suất theo người (bộ đếm trong `users/{uid}/limits/…`). `checkPerMinute` tính cả lần đoán sai của preview/accept (chống dò token). */
export const RATE_LIMITS = { createPerHour: 30, checkPerMinute: 30 } as const;

/** Chuyển quyền chủ đòi đăng nhập gần đây (`auth_time` của token, R3-DESIGN mục 5). */
export const RECENT_LOGIN_SECONDS = 5 * 60;

/** Hạn hoàn tác sau khi hẹn xóa không gian (R3-DESIGN mục 10 câu 6). */
export const DELETE_UNDO_DAYS = 14;
