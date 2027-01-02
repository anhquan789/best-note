// Ai xem và sửa ghi chú sự kiện (SCR-EVN-ACCESS, Gói WP-09). Quyền theo vai trò trong không gian, KHÔNG theo việc được mời vào sự kiện.
// Đây chỉ để hiển thị; quyền thật do Security Rules thực thi.
import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart' show WorkspaceRolePermissions;
import '../../core/utils/text_fold.dart';
import '../models/member.dart';

class NoteAccess {
  const NoteAccess({required this.view, required this.comment, required this.edit});
  final bool view, comment, edit;

  @override
  bool operator ==(Object other) => other is NoteAccess && other.view == view && other.comment == comment && other.edit == edit;
  @override
  int get hashCode => Object.hash(view, comment, edit);
}

/// Người ngoài không gian: không xem được gì (máy chủ chặn nên nội dung không được tải về).
const noAccess = NoteAccess(view: false, comment: false, edit: false);

/// Quyền với ghi chú của một thành viên có vai trò [role].
NoteAccess accessFor(WorkspaceRole role) => NoteAccess(view: true, comment: role.canComment, edit: role.canEdit);

class AccessRow {
  const AccessRow({required this.member, required this.access, required this.inEvent, required this.isMe});
  final Member member;
  final NoteAccess access;

  /// Có trong danh sách người được mời của sự kiện (chỉ để báo tin, không đổi quyền).
  final bool inEvent;
  final bool isMe;
}

/// Danh sách thành viên kèm quyền: mình lên đầu, rồi theo vai trò mạnh trước (chủ sở hữu, quản trị, sửa, bình luận, xem), cùng vai trò theo tên (bỏ dấu).
List<AccessRow> accessRows(List<Member> members, {required Set<String> attendeeIds, required String meId}) {
  int strength(WorkspaceRole r) => switch (r) { WorkspaceRole.owner => 0, WorkspaceRole.admin => 1, WorkspaceRole.editor => 2, WorkspaceRole.commenter => 3, WorkspaceRole.viewer => 4 };
  final rows = [for (final m in members) AccessRow(member: m, access: accessFor(m.role), inEvent: attendeeIds.contains(m.id), isMe: m.id == meId)];
  rows.sort((a, b) {
    if (a.isMe != b.isMe) return a.isMe ? -1 : 1;
    final c = strength(a.member.role).compareTo(strength(b.member.role));
    return c != 0 ? c : foldText(a.member.name).text.compareTo(foldText(b.member.name).text);
  });
  return rows;
}
