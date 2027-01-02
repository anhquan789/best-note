import '../../core/models/workspace_role.dart';

/// Thành viên của không gian làm việc. [colorIndex] chọn màu avatar trong `eventColors`.
class Member {
  const Member({required this.id, required this.name, required this.initial, required this.colorIndex, this.email, required this.role, this.online = false});
  final String id, name, initial;

  /// Chỉ có với Chủ sở hữu/Quản trị viên. TODO(chờ chủ dự án): bản sao công khai `members/{uid}` chỉ có tên hiển thị và ảnh; email ở `users/{uid}` chỉ chính chủ đọc được.
  final String? email;
  final int colorIndex;
  final WorkspaceRole role;
  final bool online;

  Member withoutEmail() => Member(id: id, name: name, initial: initial, colorIndex: colorIndex, role: role, online: online);

  Member copyWith({WorkspaceRole? role, String? name, String? initial}) => Member(id: id, name: name ?? this.name, initial: initial ?? this.initial, colorIndex: colorIndex, email: email, role: role ?? this.role, online: online);
}

/// Lời mời đang chờ phản hồi. [sentAt] là UTC; giao diện tự định dạng "Gửi 2 giờ trước".
class PendingInvite {
  const PendingInvite({required this.id, required this.email, required this.role, required this.sentAt});
  final String id, email;
  final WorkspaceRole role;
  final DateTime sentAt;
}
