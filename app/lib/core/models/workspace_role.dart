/// Vai trò trong không gian làm việc (docs/ARCHITECTURE.md mục 4).
enum WorkspaceRole { owner, admin, editor, commenter, viewer }

extension WorkspaceRoleText on WorkspaceRole {
  String get label => switch (this) {
        WorkspaceRole.owner => 'Chủ sở hữu',
        WorkspaceRole.admin => 'Quản trị viên',
        WorkspaceRole.editor => 'Người chỉnh sửa',
        WorkspaceRole.commenter => 'Người bình luận',
        WorkspaceRole.viewer => 'Người xem',
      };

  String get description => switch (this) {
        WorkspaceRole.owner => 'Quản lý mọi thứ: thành viên, gói, xóa không gian làm việc, chuyển quyền.',
        WorkspaceRole.admin => 'Quản lý thành viên và cài đặt chung; không xóa được không gian làm việc.',
        WorkspaceRole.editor => 'Tạo, sửa, xóa ghi chú, sự kiện và công việc.',
        WorkspaceRole.commenter => 'Đọc mọi thứ và bình luận; không sửa nội dung.',
        WorkspaceRole.viewer => 'Chỉ đọc.',
      };

  /// (được làm, không được làm) — hiện trong thẻ lời mời.
  (List<String>, List<String>) get abilities => switch (this) {
        WorkspaceRole.commenter => (['Đọc mọi thứ và bình luận'], ['Sửa nội dung']),
        WorkspaceRole.viewer => (['Đọc ghi chú và lịch'], ['Bình luận hoặc sửa']),
        _ => (['Xem và sửa mọi ghi chú', 'Tạo sự kiện lịch, giao việc'], ['Mời hay xóa thành viên']),
      };
}
