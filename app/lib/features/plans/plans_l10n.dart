import '../../data/plans/plans.dart';
import '../../l10n/app_localizations.dart';

/// Chuỗi của nhóm Gói cần chọn theo giá trị. Văn bản nằm trong ARB; ở đây chỉ chọn khóa.
extension PlansL10n on AppLocalizations {
  String planLimitTitle(LimitKind k) => switch (k) {
        LimitKind.members => planLimitTitleMembers,
        LimitKind.workspaces => planLimitTitleWorkspaces,
        LimitKind.storage => planLimitTitleStorage,
      };
  String planName(PlanId p) => p == PlanId.team ? planTeam : planFree;
  String planKindName(LimitKind k) => switch (k) { LimitKind.members => planMembers, LimitKind.workspaces => planWorkspaces, LimitKind.storage => planStorage };

  /// "giữ 2 năm gần nhất" / "giữ 90 ngày gần nhất": số ngày tròn năm thì nói theo năm.
  String planHistoryText(int d) => d >= 365 && d % 365 == 0 ? planHistoryYears(d ~/ 365) : planHistoryDays(d);
}
