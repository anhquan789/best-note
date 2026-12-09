import '../core/models/workspace_role.dart';
import '../data/workspace/workspace_policy.dart';
import 'app_localizations.dart';

/// Tên vai trò theo ngôn ngữ đang chọn (thay cho `WorkspaceRole.label` chỉ có tiếng Việt ở nơi đã chuyển sang ARB).
extension RoleL10n on AppLocalizations {
  String roleName(WorkspaceRole r) => switch (r) {
        WorkspaceRole.owner => roleNameOwner,
        WorkspaceRole.admin => roleNameAdmin,
        WorkspaceRole.editor => roleNameEditor,
        WorkspaceRole.commenter => roleNameCommenter,
        WorkspaceRole.viewer => roleNameViewer,
      };

  String roleDescription(WorkspaceRole r) => switch (r) {
        WorkspaceRole.owner => wsfRoleDescOwner,
        WorkspaceRole.admin => wsfRoleDescAdmin,
        WorkspaceRole.editor => wsfRoleDescEditor,
        WorkspaceRole.commenter => wsfRoleDescCommenter,
        WorkspaceRole.viewer => wsfRoleDescViewer,
      };

  /// (được làm, không được làm) — hiện trong thẻ lời mời.
  (List<String>, List<String>) roleAbilities(WorkspaceRole r) => switch (r) {
        WorkspaceRole.commenter => ([wsfAbilityCommenterYes1], [wsfAbilityCommenterNo1]),
        WorkspaceRole.viewer => ([wsfAbilityViewerYes1], [wsfAbilityViewerNo1]),
        _ => ([wsfAbilityEditYes1, wsfAbilityEditYes2], [wsfAbilityEditNo1]),
      };

  /// Nhãn một dòng của ma trận quyền (SCR-WS-ROLES) theo ngôn ngữ.
  String permLabel(PermRow r) => switch (r.id) {
        'view' => wsfPermView,
        'comment' => wsfPermComment,
        'edit' => wsfPermEdit,
        'info' => wsfPermInfo,
        'manage' => wsfPermManage,
        'transfer' => wsfPermTransfer,
        'delete' => wsfPermDelete,
        _ => r.label,
      };

  /// Ghi chú điều kiện của dòng quyền (null nếu dòng không có).
  String? permNote(PermRow r) => r.note == null ? null : (r.id == 'manage' ? wsfPermManageNote : r.note);
}
