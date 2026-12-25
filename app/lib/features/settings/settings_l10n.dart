import '../../l10n/formats.dart';
import '../../data/security/app_lock.dart' show LockTimeout;
import '../../data/settings/gesture_prefs.dart';
import '../../data/settings/layout_class.dart';
import '../../data/settings/personalize_prefs.dart';
import '../../data/settings/setup_flow.dart';
import '../../data/settings/shortcuts.dart';
import '../../data/settings/reach.dart';
import '../../data/settings/setting_scopes.dart';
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
    return settingsReachReach(dp, formatDecimal(localeName, dp * 0.016, fixed: true));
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
        'local-data' => settingsCatItemLocalDataTitle,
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
        'local-data' => settingsCatItemLocalDataDesc,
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

  /// Tên cài đặt theo mã; mã ngoài danh sách hiện chính mã (không rơi về tiếng Việt).
  String settingsMoreLabel(String id) => switch (id) {
        'language' => settingsMoreLabelLanguage,
        'dark_theme' => settingsMoreLabelDarkTheme,
        'trash_days' => settingsMoreLabelTrashDays,
        'nav_items' => settingsMoreLabelNavItems,
        'offline_months' => settingsMoreLabelOfflineMonths,
        'offline_workspaces' => settingsMoreLabelOfflineWorkspaces,
        'notes_folder' => settingsMoreLabelNotesFolder,
        'notes_font_scale' => settingsMoreLabelNotesFontScale,
        'notes_line_height' => settingsMoreLabelNotesLineHeight,
        'notes_auto_checklist' => settingsMoreLabelNotesAutoChecklist,
        'notes_spell' => settingsMoreLabelNotesSpell,
        'notes_open_last' => settingsMoreLabelNotesOpenLast,
        'gest_swipe_l' => settingsMoreLabelGestSwipeL,
        'gest_swipe_r' => settingsMoreLabelGestSwipeR,
        'gest_long' => settingsMoreLabelGestLong,
        'gest_fab' => settingsMoreLabelGestFab,
        'fb_haptics' => settingsMoreLabelFbHaptics,
        'fb_sounds' => settingsMoreLabelFbSounds,
        'look_accent' => settingsMoreLabelLookAccent,
        'look_density' => settingsMoreLabelLookDensity,
        'look_radius' => settingsMoreLabelLookRadius,
        'look_touch' => settingsMoreLabelLookTouch,
        'look_hand' => settingsMoreLabelLookHand,
        'look_reach' => settingsMoreLabelLookReach,
        'look_onehand' => settingsMoreLabelLookOnehand,
        'setup_done' => settingsMoreLabelSetupDone,
        'setup_offered' => settingsMoreLabelSetupOffered,
        'week_drag_hint_seen' => settingsMoreLabelWeekDragHint,
        'notes_fab_hint_seen' => settingsMoreLabelNotesFabHint,
        _ => id,
      };
  /// Giá trị cài đặt dễ đọc cho nhật ký (bool → Bật/Tắt, mã → tên theo ngôn ngữ). Giá trị lạ hiện nguyên văn.
  String settingsLogValue(String id, Object? v) {
    if (v is bool) return settingsMoreOnOff(v);
    final s = '$v';
    final n = v is int ? v : int.tryParse(s);
    return switch ((id, s)) {
      ('look_accent', '-1') => settingsM2StudioAccentDefault,
      ('look_accent', _) when v is int => settingsM2AccentName(v + 1),
      ('look_density', 'compact') => settingsM2DensityCompact,
      ('look_density', 'comfortable') => settingsM2DensityComfortable,
      ('look_density', 'spacious') => settingsM2DensitySpacious,
      ('look_radius', 'sharp') => settingsM2CornersSharp,
      ('look_radius', 'soft') => settingsM2CornersSoft,
      ('look_radius', 'round') => settingsM2CornersRound,
      ('look_touch', _) => '${s}dp',
      ('look_reach', _) => '${s}dp',
      ('look_hand', 'R') => settingsReachRight,
      ('look_hand', 'L') => settingsReachLeft,
      ('gest_swipe_l' || 'gest_swipe_r', 'trash') => settingsPrefsSwipeTrash,
      ('gest_swipe_l' || 'gest_swipe_r', 'pin') => settingsPrefsSwipePin,
      ('gest_swipe_l' || 'gest_swipe_r', 'move') => settingsPrefsSwipeMove,
      ('gest_swipe_l' || 'gest_swipe_r', 'none') => settingsPrefsSwipeNone,
      ('gest_long', 'select') => settingsPrefsLongSelect,
      ('gest_long', 'menu') => settingsPrefsLongMenu,
      ('gest_long', 'preview') => settingsPrefsLongPreview,
      ('gest_fab', 'note') => settingsPrefsFabNote,
      ('gest_fab', 'checklist') => settingsPrefsFabChecklist,
      ('gest_fab', 'event') => settingsPrefsFabEvent,
      ('gest_fab', 'quick') => settingsPrefsFabQuick,
      // Tên ngôn ngữ viết bằng chính ngôn ngữ đó (không dịch).
      ('language', 'vi') => 'Tiếng Việt',
      ('language', 'en') => 'English',
      ('language', 'ja') => '日本語',
      ('notes_font_scale', _) => '$s%',
      ('trash_days', _) when n != null => settingsLogDays(n),
      ('offline_months', _) when n != null => settingsMoreMonths(n),
      _ => s,
    };
  }

  String settingsMoreOnOff(bool v) => v ? settingsMoreOn : settingsMoreOff;

  /// Nhãn "Sau 5 phút"... theo ngôn ngữ (thay cho `LockTimeout.label` của lớp dữ liệu, chỉ có tiếng Việt).
  String settingsLockTimeoutName(LockTimeout o) => switch (o) { LockTimeout.immediately => settingsLockTimeoutImmediately, LockTimeout.oneMinute => settingsLockTimeoutOneMinute, LockTimeout.fiveMinutes => settingsLockTimeoutFiveMinutes, LockTimeout.fifteenMinutes => settingsLockTimeoutFifteenMinutes };

  List<String> get settingsM2LogResetKeepList => [settingsM2LogResetKeep1, settingsM2LogResetKeep2, settingsM2LogResetKeep3, settingsM2LogResetKeep4];

  String settingsLogScopeName(String s) => switch (s) { 'device' => settingsM2LogScopeDevice, 'account' => settingsM2LogScopeAccount, _ => settingsM2LogScopeWorkspace };

  String settingsSetupStepTitle(SetupStep s) => switch (s) { SetupStep.language => settingsM2StepLanguage, SetupStep.theme => settingsM2StepTheme, SetupStep.textSize => settingsM2StepTextSize };

  String settingsPresetName(String id) => switch (id) { 'focus' => settingsM2PresetFocus, 'airy' => settingsM2PresetAiry, _ => settingsM2PresetDefault };

  String settingsDensityName(Density d) => switch (d) { Density.compact => settingsM2DensityCompact, Density.comfortable => settingsM2DensityComfortable, Density.spacious => settingsM2DensitySpacious };

  String settingsCornersName(Corners c) => switch (c) { Corners.sharp => settingsM2CornersSharp, Corners.soft => settingsM2CornersSoft, Corners.round => settingsM2CornersRound };

  /// "Vừa dùng", "Dùng 5 phút trước", "Dùng 3 giờ trước", "Dùng 2 ngày trước".
  String settingsSecLastActiveText(DateTime nowUtc, DateTime atUtc) {
    final d = nowUtc.difference(atUtc);
    if (d.inMinutes < 1) return settingsSecLastActiveNow;
    if (d.inMinutes < 60) return settingsSecLastActiveMinutes(d.inMinutes);
    if (d.inHours < 24) return settingsSecLastActiveHours(d.inHours);
    return settingsSecLastActiveDays(d.inDays);
  }

  String settingsSecPlatformName(int index) => switch (index) { 0 => settingsSecPlatformApple, 1 => settingsSecPlatformAndroid, _ => settingsSecPlatformWeb };

  List<String> get settingsSecWhy => [settingsSecWhy1, settingsSecWhy2, settingsSecWhy3, settingsSecWhy4];

  /// Năm lý do báo cáo: (tên, mô tả).
  List<(String, String)> get settingsSecReasons => [
        (settingsSecReason1Title, settingsSecReason1Desc),
        (settingsSecReason2Title, settingsSecReason2Desc),
        (settingsSecReason3Title, settingsSecReason3Desc),
        (settingsSecReason4Title, settingsSecReason4Desc),
        (settingsSecReason5Title, settingsSecReason5Desc),
      ];

  String settingsPrefsLineHeightName(int v) => switch (v) { 140 => settingsPrefsLineCompact, 165 => settingsPrefsLineComfortable, _ => settingsPrefsLineSpacious };

  String settingsPrefsSwipeName(SwipeAction a) => switch (a) { SwipeAction.trash => settingsPrefsSwipeTrash, SwipeAction.pin => settingsPrefsSwipePin, SwipeAction.move => settingsPrefsSwipeMove, SwipeAction.none => settingsPrefsSwipeNone };

  String settingsPrefsLongPressName(LongPressAction a) => switch (a) { LongPressAction.select => settingsPrefsLongSelect, LongPressAction.menu => settingsPrefsLongMenu, LongPressAction.preview => settingsPrefsLongPreview };

  String settingsPrefsFabName(FabAction a) => switch (a) { FabAction.note => settingsPrefsFabNote, FabAction.checklist => settingsPrefsFabChecklist, FabAction.event => settingsPrefsFabEvent, FabAction.quick => settingsPrefsFabQuick };

  String settingsPrefsGroupName(ShortcutGroup g) => switch (g) { ShortcutGroup.notes => settingsPrefsGroupNotes, ShortcutGroup.calendar => settingsPrefsGroupCalendar, ShortcutGroup.editing => settingsPrefsGroupEditing, ShortcutGroup.general => settingsPrefsGroupGeneral };

  String settingsPrefsShortcutName(String id) => switch (id) {
        'new' => settingsPrefsShortcutNameNew,
        'quick' => settingsPrefsShortcutNameQuick,
        'search' => settingsPrefsShortcutNameSearch,
        'today' => settingsPrefsShortcutNameToday,
        'prev' => settingsPrefsShortcutNamePrev,
        'next' => settingsPrefsShortcutNameNext,
        'viewDay' => settingsPrefsShortcutNameViewDay,
        'viewWeek' => settingsPrefsShortcutNameViewWeek,
        'viewMonth' => settingsPrefsShortcutNameViewMonth,
        'newEvent' => settingsPrefsShortcutNameNewEvent,
        'bold' => settingsPrefsShortcutNameBold,
        'italic' => settingsPrefsShortcutNameItalic,
        'underline' => settingsPrefsShortcutNameUnderline,
        'undo' => settingsPrefsShortcutNameUndo,
        'redo' => settingsPrefsShortcutNameRedo,
        'settings' => settingsPrefsShortcutNameSettings,
        _ => settingsPrefsShortcutNameBack,
      };

  String settingsPrefsShortcutResult(String id) => switch (id) {
        'new' => settingsPrefsShortcutResultNew,
        'quick' => settingsPrefsShortcutResultQuick,
        'search' => settingsPrefsShortcutResultSearch,
        'today' => settingsPrefsShortcutResultToday,
        'prev' => settingsPrefsShortcutResultPrev,
        'next' => settingsPrefsShortcutResultNext,
        'viewDay' => settingsPrefsShortcutResultViewDay,
        'viewWeek' => settingsPrefsShortcutResultViewWeek,
        'viewMonth' => settingsPrefsShortcutResultViewMonth,
        'newEvent' => settingsPrefsShortcutResultNewEvent,
        'bold' => settingsPrefsShortcutResultBold,
        'italic' => settingsPrefsShortcutResultItalic,
        'underline' => settingsPrefsShortcutResultUnderline,
        'undo' => settingsPrefsShortcutResultUndo,
        'redo' => settingsPrefsShortcutResultRedo,
        'settings' => settingsPrefsShortcutResultSettings,
        _ => settingsPrefsShortcutResultBack,
      };
}

/// Bề rộng cửa sổ dạng "412dp" (không phụ thuộc ngôn ngữ).
String settingsMoreWidth(double dp) => '${dp.round()}dp';

/// "A → B" trong nhật ký cài đặt (không phụ thuộc ngôn ngữ).
String settingsLogChange(String from, String to) => '$from → $to';

/// "130%" (không phụ thuộc ngôn ngữ).
String settingsTextPercent(int p) => '$p%';

/// "48dp" (không phụ thuộc ngôn ngữ).
String settingsDp(int v) => '${v}dp';

/// "Tên — kết quả" khi thử phím tắt (không phụ thuộc ngôn ngữ).
String settingsKeysRan(String name, String result) => '$name — $result';

/// "tệp.zip · 1,2 MB" (không phụ thuộc ngôn ngữ).
String settingsExportFile(String name, String size) => '$name · $size';
