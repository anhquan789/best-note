import '../../data/settings/layout_class.dart';
import '../../data/settings/reach.dart';
import '../../data/settings/setting_scopes.dart';
import '../../data/settings/settings_log.dart' show settingLabel;
import '../../l10n/app_localizations.dart';
import 'settings_catalog.dart';

/// Số lần chạm đã dùng trên tối đa, ví dụ "3/8" (không phụ thuộc ngôn ngữ).
String reachCount(int n) => '$n/$maxTaps';

/// Chuỗi của nhóm Cài đặt cần ghép hoặc chọn theo giá trị. Văn bản nằm trong ARB; ở đây chỉ chọn khóa và ghép số.
extension SettingsL10n on AppLocalizations {
  List<String> get settingsLockLimits => [settingsLockLimit1, settingsLockLimit2, settingsLockLimit3, settingsLockLimit4];

  String settingsUsageHistoryText(String when, bool share, bool crash) => settingsUsageHistoryLine(when, share ? settingsUsageOn : settingsUsageOff, crash ? settingsUsageOn : settingsUsageOff);

  /// "45 phút", "2 giờ", "1 giờ 30 phút".
  String settingsCalDurationText(int m) => m < 60 ? settingsCalMinutes(m) : (m % 60 == 0 ? settingsCalHours(m ~/ 60) : settingsCalHoursMinutes(m ~/ 60, m % 60));

  /// "Tầm với của bạn: khoảng 280 dp (≈ 4,5 cm)": dấu thập phân theo ngôn ngữ (vi dùng dấu phẩy).
  String settingsReachText(int dp) {
    final cm = (dp * 0.016).toStringAsFixed(1);
    return settingsReachReach(dp, localeName == 'vi' ? cm.replaceAll('.', ',') : cm);
  }

  String settingsReachZoneText(ReachZone z) => switch (z) { ReachZone.green => settingsReachZoneGreen, ReachZone.yellow => settingsReachZoneYellow, ReachZone.red => settingsReachZoneRed };

  String editSimMergedAutoText(int n) => n == 0 ? editSimMergedAutoNone : editSimMergedAuto(n);

  String settingsGroupTitle(SettingsGroup g) => switch (g.id) {
        'account' => settingsCatGroupAccountTitle,
        'ws' => settingsCatGroupWsTitle,
        'notif' => settingsCatGroupNotifTitle,
        'look' => settingsCatGroupLookTitle,
        'calendar' => settingsCatGroupCalendarTitle,
        'data' => settingsCatGroupDataTitle,
        'plan' => settingsCatGroupPlanTitle,
        'privacy' => settingsCatGroupPrivacyTitle,
        'help' => settingsCatGroupHelpTitle,
        _ => g.id,
      };
  String settingsGroupDesc(SettingsGroup g) => switch (g.id) {
        'account' => settingsCatGroupAccountDesc,
        'ws' => settingsCatGroupWsDesc,
        'notif' => settingsCatGroupNotifDesc,
        'look' => settingsCatGroupLookDesc,
        'calendar' => settingsCatGroupCalendarDesc,
        'data' => settingsCatGroupDataDesc,
        'plan' => settingsCatGroupPlanDesc,
        'privacy' => settingsCatGroupPrivacyDesc,
        'help' => settingsCatGroupHelpDesc,
        _ => '',
      };
  String settingsItemTitle(SettingsItem i) => switch (i.id) {
        'profile' => settingsCatItemProfileTitle,
        'account' => settingsCatItemAccountTitle,
        'applock' => settingsCatItemApplockTitle,
        'devices' => settingsCatItemDevicesTitle,
        'security' => settingsCatItemSecurityTitle,
        'ws-settings' => settingsCatItemWsSettingsTitle,
        'ws-admin' => settingsCatItemWsAdminTitle,
        'members' => settingsCatItemMembersTitle,
        'export' => settingsCatItemExportTitle,
        'ws-leave' => settingsCatItemWsLeaveTitle,
        'ws-delete' => settingsCatItemWsDeleteTitle,
        'notif' => settingsCatItemNotifTitle,
        'lang' => settingsCatItemLangTitle,
        'theme' => settingsCatItemThemeTitle,
        'text' => settingsCatItemTextTitle,
        'notes' => settingsCatItemNotesTitle,
        'gestures' => settingsCatItemGesturesTitle,
        'shortcuts' => settingsCatItemShortcutsTitle,
        'studio' => settingsCatItemStudioTitle,
        'reach' => settingsCatItemReachTitle,
        'quick' => settingsCatItemQuickTitle,
        'setup' => settingsCatItemSetupTitle,
        'region' => settingsCatItemRegionTitle,
        'layout' => settingsCatItemLayoutTitle,
        'scopes' => settingsCatItemScopesTitle,
        'cal' => settingsCatItemCalTitle,
        'gcal' => settingsCatItemGcalTitle,
        'storage' => settingsCatItemStorageTitle,
        'offline' => settingsCatItemOfflineTitle,
        'sync' => settingsCatItemSyncTitle,
        'offline-actions' => settingsCatItemOfflineActionsTitle,
        'log' => settingsCatItemLogTitle,
        'sync-status' => settingsCatItemSyncStatusTitle,
        'plan' => settingsCatItemPlanTitle,
        'privacy' => settingsCatItemPrivacyTitle,
        'usage' => settingsCatItemUsageTitle,
        'legal' => settingsCatItemLegalTitle,
        'help' => settingsCatItemHelpTitle,
        'ime-lab' => settingsCatItemImeLabTitle,
        'merge-lab' => settingsCatItemMergeLabTitle,
        'day-done' => settingsCatItemDayDoneTitle,
        'about' => settingsCatItemAboutTitle,
        'whatsnew' => settingsCatItemWhatsnewTitle,
        'report' => settingsCatItemReportTitle,
        _ => i.id,
      };

  /// Dòng mô tả của mục, null nếu mục không có.
  String? settingsItemDesc(SettingsItem i) => !i.hasDesc ? null : switch (i.id) {
        'profile' => settingsCatItemProfileDesc,
        'account' => settingsCatItemAccountDesc,
        'applock' => settingsCatItemApplockDesc,
        'devices' => settingsCatItemDevicesDesc,
        'security' => settingsCatItemSecurityDesc,
        'ws-settings' => settingsCatItemWsSettingsDesc,
        'ws-admin' => settingsCatItemWsAdminDesc,
        'export' => settingsCatItemExportDesc,
        'notif' => settingsCatItemNotifDesc,
        'notes' => settingsCatItemNotesDesc,
        'gestures' => settingsCatItemGesturesDesc,
        'shortcuts' => settingsCatItemShortcutsDesc,
        'studio' => settingsCatItemStudioDesc,
        'reach' => settingsCatItemReachDesc,
        'quick' => settingsCatItemQuickDesc,
        'setup' => settingsCatItemSetupDesc,
        'layout' => settingsCatItemLayoutDesc,
        'scopes' => settingsCatItemScopesDesc,
        'cal' => settingsCatItemCalDesc,
        'gcal' => settingsCatItemGcalDesc,
        'storage' => settingsCatItemStorageDesc,
        'offline' => settingsCatItemOfflineDesc,
        'sync' => settingsCatItemSyncDesc,
        'offline-actions' => settingsCatItemOfflineActionsDesc,
        'log' => settingsCatItemLogDesc,
        'sync-status' => settingsCatItemSyncStatusDesc,
        'plan' => settingsCatItemPlanDesc,
        'privacy' => settingsCatItemPrivacyDesc,
        'help' => settingsCatItemHelpDesc,
        'ime-lab' => settingsCatItemImeLabDesc,
        'merge-lab' => settingsCatItemMergeLabDesc,
        'day-done' => settingsCatItemDayDoneDesc,
        'whatsnew' => settingsCatItemWhatsnewDesc,
        _ => null,
      };

  List<String> get settingsMoreRotatePoints => [settingsMoreRotatePoint1, settingsMoreRotatePoint2, settingsMoreRotatePoint3, settingsMoreRotatePoint4];

  String settingsMoreLayoutName(LayoutClass c) => switch (c) { LayoutClass.compact => 'Compact', LayoutClass.medium => 'Medium', LayoutClass.expanded => 'Expanded' };
  String settingsMoreLayoutRange(LayoutClass c) => switch (c) { LayoutClass.compact => settingsMoreRangeCompact, LayoutClass.medium => settingsMoreRangeMedium, LayoutClass.expanded => settingsMoreRangeExpanded };

  String settingsMoreScopeTitle(SettingScope s, {String? workspaceName}) => switch (s) {
        SettingScope.account => settingsMoreScopeAccount,
        SettingScope.device => settingsMoreScopeDevice,
        SettingScope.workspace => workspaceName == null ? settingsMoreScopeWorkspaceOpen : settingsMoreScopeWorkspaceNamed(workspaceName),
      };
  String settingsMoreScopeSub(SettingScope s) => switch (s) { SettingScope.account => settingsMoreScopeSubAccount, SettingScope.device => settingsMoreScopeSubDevice, SettingScope.workspace => settingsMoreScopeSubWorkspace };

  /// Tên cài đặt theo mã; mã ngoài danh sách thì dùng nhãn của lớp dữ liệu (còn tiếng Việt, chuyển ở lát dữ liệu).
  String settingsMoreLabel(String id) => switch (id) {
        'language' => settingsMoreLabelLanguage,
        'dark_theme' => settingsMoreLabelDarkTheme,
        'trash_days' => settingsMoreLabelTrashDays,
        'nav_items' => settingsMoreLabelNavItems,
        'offline_months' => settingsMoreLabelOfflineMonths,
        'offline_workspaces' => settingsMoreLabelOfflineWorkspaces,
        _ => settingLabel(id),
      };
  String settingsMoreOnOff(bool v) => v ? settingsMoreOn : settingsMoreOff;
}

/// Bề rộng cửa sổ dạng "412dp" (không phụ thuộc ngôn ngữ).
String settingsMoreWidth(double dp) => '${dp.round()}dp';
