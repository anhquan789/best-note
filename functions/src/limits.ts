/** Giới hạn theo gói: MỘT chỗ duy nhất (R3-DESIGN mục 10 câu 2). Hằng số phía app/ma trận quyền phải khớp khi cần. */
export const PLAN_LIMITS = {
  free: { ownedWorkspaces: 3, members: 5, activeInvites: 20 },
} as const;

/** Số không gian chung tối đa một người được làm chủ (gói free). */
export const OWNED_WORKSPACE_LIMIT = PLAN_LIMITS.free.ownedWorkspaces;

/** Giới hạn tần suất theo người (bộ đếm trong `users/{uid}/limits/…`). `checkPerMinute` tính cả lần đoán sai của preview/accept (chống dò token). */
export const RATE_LIMITS = { createPerHour: 30, checkPerMinute: 30, profileSyncPerHour: 30 } as const;

/** Chuyển quyền chủ đòi đăng nhập gần đây (`auth_time` của token, R3-DESIGN mục 5). */
export const RECENT_LOGIN_SECONDS = 5 * 60;

/** Hạn hoàn tác sau khi hẹn xóa không gian (R3-DESIGN mục 10 câu 6). */
export const DELETE_UNDO_DAYS = 14;

/** Độ dài tối đa (UTF-16) của tên hiển thị và đường dẫn ảnh lưu trong `members` (R3-DESIGN mục 10 câu 7). */
export const PROFILE_LIMITS = { displayName: 80, photoUrl: 2000 } as const;

/** Nhật ký kiểm toán giữ 90 ngày (R3-DESIGN mục 10 câu 8); `batch` là số bản ghi xóa mỗi lô. */
export const AUDIT_RETENTION = { days: 90, batch: 500 } as const;

/** Số màu không gian chọn được (khớp `eventColors` trong `app/lib/core/theme/tokens.dart`); `colorIndex` hợp lệ là 0..(n-1). */
export const WORKSPACE_COLOR_COUNT = 8;

/** Ghi chú trong thùng rác giữ 30 ngày (khớp `TrashedNote.retentionDays` của app); `batch` là số ghi chú đọc mỗi lô. */
export const TRASH_RETENTION = { days: 30, batch: 300 } as const;
