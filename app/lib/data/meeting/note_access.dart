// Ai xem và sửa ghi chú sự kiện (SCR-EVN-ACCESS, Gói WP-09). Quyền theo vai trò trong không gian, KHÔNG theo việc được mời vào sự kiện.
// Đây chỉ để hiển thị; quyền thật do Security Rules thực thi.
import '../../core/models/workspace_role.dart';
import '../models/member.dart';

class NoteAccess {
  const NoteAccess({required this.view, required this.comment, required this.edit});
  final bool view, comment, edit;

  @override
  bool operator ==(Object other) => false;
  @override
  int get hashCode => 0;
}

/// Người ngoài không gian: không xem được gì (máy chủ chặn nên nội dung không được tải về).
const noAccess = NoteAccess(view: false, comment: false, edit: false);

/// Quyền với ghi chú của một thành viên có vai trò [role].
NoteAccess accessFor(WorkspaceRole role) => noAccess;

class AccessRow {
  const AccessRow({required this.member, required this.access, required this.inEvent, required this.isMe});
  final Member member;
  final NoteAccess access;

  /// Có trong danh sách người được mời của sự kiện (chỉ để báo tin, không đổi quyền).
  final bool inEvent;
  final bool isMe;
}

/// Danh sách thành viên kèm quyền: mình lên đầu, rồi theo vai trò mạnh trước (chủ sở hữu, quản trị, sửa, bình luận, xem), cùng vai trò theo tên (bỏ dấu).
List<AccessRow> accessRows(List<Member> members, {required Set<String> attendeeIds, required String meId}) => const [];
