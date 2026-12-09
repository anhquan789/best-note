import '../core/models/workspace_role.dart';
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
}
