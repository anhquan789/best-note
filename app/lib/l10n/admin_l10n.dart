import '../data/repositories/workspace_admin_repository.dart';
import 'app_localizations.dart';

/// Chuỗi của nhóm quản trị không gian và thành viên cần chọn/ghép theo giá trị. Văn bản nằm trong ARB.
extension AdminL10n on AppLocalizations {
  /// Lý do lỗi của thao tác quản trị không gian.
  String wsAdminErrorText(WorkspaceAdminError e) => switch (e) {
        WorkspaceAdminError.unavailable => wsAdminUnavailable,
        WorkspaceAdminError.forbidden => wsAdminErrForbidden,
        WorkspaceAdminError.needsNetwork => wsAdminNeedNet,
        WorkspaceAdminError.emptyName => wsAdminErrEmptyName,
        WorkspaceAdminError.nameTooLong => wsAdminErrNameTooLong(workspaceNameMax),
        WorkspaceAdminError.notFound => wsAdminErrNotFound,
        WorkspaceAdminError.removed => wsAdminErrRemoved,
        WorkspaceAdminError.ownerMustTransfer => wsAdminErrOwnerMustTransfer,
        WorkspaceAdminError.onlyMember => wsAdminErrOnlyMember,
        WorkspaceAdminError.notMember => wsAdminErrNotMember,
        WorkspaceAdminError.nameMismatch => wsAdminErrNameMismatch,
        WorkspaceAdminError.invalidTarget => wsAdminErrInvalidTarget,
        WorkspaceAdminError.undoExpired => wsAdminErrUndoExpired,
        WorkspaceAdminError.pendingDeletion => wsAdminErrPendingDeletion,
        WorkspaceAdminError.recentLoginRequired => wsAdminErrRecentLogin,
        WorkspaceAdminError.limitReached => wsAdminErrLimit,
      };

  /// "5 chưa đọc"; từ 100 trở lên hiện "99+ chưa đọc".
  String wsAdminUnreadText(int n) => n > 99 ? wsAdminUnreadMore : wsAdminUnread(n);

  /// "Gửi vừa xong", "Gửi 5 phút trước", "Gửi hôm qua"...
  String membersPageSentText(Duration ago) {
    if (ago.inMinutes < 1) return membersPageSentNow;
    if (ago.inHours < 1) return membersPageSentMinutes(ago.inMinutes);
    if (ago.inHours < 24) return membersPageSentHours(ago.inHours);
    if (ago.inDays == 1) return membersPageSentYesterday;
    return membersPageSentDays(ago.inDays);
  }
}
