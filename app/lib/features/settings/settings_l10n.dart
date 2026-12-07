import '../../data/settings/reach.dart';
import '../../l10n/app_localizations.dart';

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
}
