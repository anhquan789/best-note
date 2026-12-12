import '../data/privacy/privacy_state.dart';
import 'app_localizations.dart';

/// Chuỗi của nhóm Quyền riêng tư cần chọn theo giá trị. Văn bản nằm trong ARB.
extension PrivacyL10n on AppLocalizations {
  /// Dòng trạng thái lựa chọn quyền riêng tư (chưa chọn, chính sách đổi, tắt, chỉ dữ liệu sử dụng, cả báo lỗi).
  String privacyStatusText(PrivacyState s, {required bool needsChoice}) {
    if (s.version == null) return privacyStatusNone;
    if (needsChoice) return privacyStatusPolicyChanged;
    if (!s.shareUsage) return privacyStatusOff;
    return s.crashReports ? privacyStatusBoth : privacyStatusUsageOnly;
  }

  /// Tên tính năng bị tắt từ xa; mã lạ thì hiện nguyên mã.
  String privacyFeatureNameText(String id) => switch (id) {
        'gcal' => privacyFeatureGcal,
        'sync' => privacyFeatureSync,
        'notes' => privacyFeatureNotes,
        'calendar' => privacyFeatureCalendar,
        _ => id,
      };

  List<String> get privacySends => [privacySends1, privacySends2, privacySends3];
  List<String> get privacyNever => [privacyNever1, privacyNever2];
}
