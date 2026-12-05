// Quyền và trạng thái của không gian làm việc (Gói WP-13). Logic thuần.
import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart' show WorkspaceRolePermissions;
import '../models/member.dart';

enum PermCell { yes, conditional, no }

class PermRow {
  const PermRow({required this.id, required this.label, this.capability, this.ownerOnly = false, this.conditionalFor = const {}, this.note});
  final String id, label;

  /// Tên khả năng trong `firebase/permissions.json` (nguồn duy nhất của ma trận). Null với việc chỉ Cloud Functions làm (chuyển quyền, xóa).
  final String? capability;

  /// Chỉ chủ sở hữu (không có trong permissions.json).
  final bool ownerOnly;

  /// Vai trò được nhưng có điều kiện (chạm dòng để xem [note]).
  final Set<WorkspaceRole> conditionalFor;
  final String? note;
}

/// Ma trận hiển thị ở SCR-WS-ROLES. Mỗi dòng có `capability` đều được test đối chiếu với `permissions.json`.
const permRows = <PermRow>[
  PermRow(id: 'view', label: 'Xem ghi chú, lịch và việc', capability: 'member'),
  PermRow(id: 'comment', label: 'Bình luận', capability: 'canComment'),
  PermRow(id: 'edit', label: 'Tạo, sửa, xóa ghi chú, sự kiện và việc', capability: 'canEdit'),
  PermRow(id: 'info', label: 'Đổi tên và màu không gian', capability: 'canAdmin'),
  PermRow(id: 'manage', label: 'Mời và đổi vai trò thành viên', capability: 'canAdmin', conditionalFor: {WorkspaceRole.admin}, note: 'Quản trị viên chỉ đổi được vai trò Người chỉnh sửa, Người bình luận, Người xem; không đụng tới Chủ sở hữu hay Quản trị viên khác.'),
  PermRow(id: 'transfer', label: 'Chuyển quyền chủ sở hữu', ownerOnly: true),
  PermRow(id: 'delete', label: 'Xóa không gian làm việc', ownerOnly: true),
];

bool _hasCapability(String cap, WorkspaceRole r) => switch (cap) {
      'member' => true,
      'canComment' => r.canComment,
      'canEdit' => r.canEdit,
      'canAdmin' => r.canAdmin,
      _ => false,
    };

PermCell permCell(PermRow row, WorkspaceRole role) {
  if (row.ownerOnly) return role == WorkspaceRole.owner ? PermCell.yes : PermCell.no;
  if (!_hasCapability(row.capability ?? '', role)) return PermCell.no;
  return row.conditionalFor.contains(role) ? PermCell.conditional : PermCell.yes;
}

bool canEditWorkspaceInfo(WorkspaceRole role) => role.canAdmin;
bool canTransferOwnership(WorkspaceRole role) => role == WorkspaceRole.owner;
bool canDeleteWorkspace(WorkspaceRole role) => role == WorkspaceRole.owner;

int ownerCount(List<Member> members) => members.where((m) => m.role == WorkspaceRole.owner).length;

/// Không gian không có chủ sở hữu là lỗi bất thường (SCR-WS-SETTINGS trạng thái noowner): app không cho tự nhận quyền.
bool hasNoOwner(List<Member> members) => ownerCount(members) == 0;

/// Xóa [target] khỏi không gian: không xóa chủ sở hữu (kể cả chủ sở hữu cuối) hay chính mình ("Rời khỏi" là việc khác);
/// chủ sở hữu xóa được mọi vai trò còn lại; quản trị viên chỉ xóa editor, commenter, viewer.
bool canRemoveMember(WorkspaceRole actor, String meId, Member target, List<Member> all) {
  if (target.id == meId || target.role == WorkspaceRole.owner) return false;
  return switch (actor) {
    WorkspaceRole.owner => true,
    WorkspaceRole.admin => target.role != WorkspaceRole.admin,
    _ => false,
  };
}

class WorkspaceSummary {
  const WorkspaceSummary({required this.id, required this.name, required this.initial, required this.colorIndex, required this.role, this.unread = 0, this.removed = false, this.deletionUndoUntilUtc});
  final String id, name, initial;
  final int colorIndex, unread;
  final WorkspaceRole role;
  final bool removed;

  /// Không gian đã được yêu cầu xóa và còn trong thời hạn hoàn tác (null = không có yêu cầu xóa).
  final DateTime? deletionUndoUntilUtc;
  bool get pendingDeletion => deletionUndoUntilUtc != null;

  /// Đổi tên thì chữ cái đầu đổi theo (viết hoa).
  WorkspaceSummary copyWith({String? name, int? colorIndex, WorkspaceRole? role, DateTime? deletionUndoUntilUtc, bool clearDeletion = false}) => WorkspaceSummary(
        id: id,
        name: name ?? this.name,
        initial: name == null ? initial : initialOf(name),
        colorIndex: colorIndex ?? this.colorIndex,
        role: role ?? this.role,
        unread: unread,
        removed: removed,
        deletionUndoUntilUtc: clearDeletion ? null : (deletionUndoUntilUtc ?? this.deletionUndoUntilUtc),
      );
}

/// Chữ cái đầu của tên (viết hoa); tên rỗng thì "?".
String initialOf(String name) {
  final t = name.trim();
  return t.isEmpty ? '?' : String.fromCharCode(t.runes.first).toUpperCase();
}

enum SwitcherState { single, many }

SwitcherState switcherState(List<WorkspaceSummary> all) => switchable(all).length <= 1 ? SwitcherState.single : SwitcherState.many;

/// Nơi còn vào được (bỏ nơi đã bị gỡ khỏi).
List<WorkspaceSummary> switchable(List<WorkspaceSummary> all) => [for (final w in all) if (!w.removed && !w.pendingDeletion) w];

/// Nơi người dùng đã bị gỡ (hiện thông báo một lần).
List<WorkspaceSummary> removedFrom(List<WorkspaceSummary> all) => [for (final w in all) if (w.removed) w];

int totalUnreadElsewhere(List<WorkspaceSummary> all, String currentId) => switchable(all).where((w) => w.id != currentId).fold(0, (a, w) => a + w.unread);
