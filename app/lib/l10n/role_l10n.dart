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
}
