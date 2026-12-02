import 'dart:convert';

import 'remote_flags.dart';

/// Một lần người dùng chọn (để hiện "Lịch sử lựa chọn").
class ConsentEvent {
  const ConsentEvent({required this.at, required this.shareUsage, required this.crashReports, required this.version});
  final DateTime at;
  final bool shareUsage, crashReports;

  /// Phiên bản chính sách quyền riêng tư lúc chọn.
  final int version;
}

/// Lựa chọn quyền riêng tư của THIẾT BỊ (không cần đăng nhập, ngoại tuyến vẫn đổi được). Chưa chọn thì app không gửi gì.
class PrivacyState {
  const PrivacyState({this.version, this.shareUsage = false, this.crashReports = false, this.history = const []});
  static const initial = PrivacyState();

  /// Phiên bản chính sách mà lựa chọn hiện tại áp dụng; null = chưa từng chọn.
  final int? version;
  final bool shareUsage, crashReports;
  final List<ConsentEvent> history;

  /// Đọc khoan dung: dữ liệu hỏng/sai kiểu cho trạng thái an toàn (chưa chọn, không gửi gì); mục lịch sử hỏng bị bỏ.
  factory PrivacyState.fromJson(Map<String, Object?> m) {
    final v = m['version'];
    if (v is! int) return initial;
    final h = m['history'];
    return PrivacyState(
      version: v,
      shareUsage: m['shareUsage'] == true,
      crashReports: m['crashReports'] == true,
      history: [
        if (h is List)
          for (final e in h)
            if (e is Map<String, Object?> && e['at'] is String && DateTime.tryParse(e['at'] as String) != null && e['version'] is int)
              ConsentEvent(at: DateTime.parse(e['at'] as String).toUtc(), shareUsage: e['shareUsage'] == true, crashReports: e['crashReports'] == true, version: e['version'] as int),
      ],
    );
  }

  factory PrivacyState.tryParse(String? s) {
    if (s == null) return initial;
    try {
      final v = jsonDecode(s);
      return v is Map<String, Object?> ? PrivacyState.fromJson(v) : initial;
    } catch (_) {
      return initial;
    }
  }

  Map<String, Object?> toJson() => {
        'version': version,
        'shareUsage': shareUsage,
        'crashReports': crashReports,
        'history': [for (final e in history) {'at': e.at.toUtc().toIso8601String(), 'shareUsage': e.shareUsage, 'crashReports': e.crashReports, 'version': e.version}],
      };
}

/// Ghi lựa chọn mới (không sửa [s]); thêm một mục vào lịch sử.
PrivacyState choose(PrivacyState s, {required bool shareUsage, required bool crashReports, required int version, required DateTime now}) => PrivacyState(
      version: version,
      shareUsage: shareUsage,
      crashReports: crashReports,
      history: [...s.history, ConsentEvent(at: now.toUtc(), shareUsage: shareUsage, crashReports: crashReports, version: version)],
    );

/// Cần hỏi (lại) khi chưa từng chọn hoặc chính sách đã sang phiên bản mới hơn lựa chọn. Chọn ở phiên bản MỚI hơn app (hạ cấp) vẫn tính là đã chọn.
bool needsChoice(PrivacyState s, {required int currentVersion}) => s.version == null || s.version! < currentVersion;

/// Đo lường chỉ gửi khi đã chọn ở phiên bản chính sách hiện hành, đồng ý chia sẻ, máy KHÔNG hạn chế theo dõi và người vận hành chưa tắt từ xa.
bool canSendAnalytics(PrivacyState s, {required int currentVersion, required RemoteFlags flags, bool osTrackingRestricted = false}) =>
    !needsChoice(s, currentVersion: currentVersion) && s.shareUsage && !osTrackingRestricted && !flags.analyticsKilled;

/// Báo lỗi chỉ gửi khi đã chọn ở phiên bản hiện hành, đồng ý chia sẻ dữ liệu VÀ bật báo lỗi, người vận hành chưa tắt. (Báo lỗi kỹ thuật không chứa nội dung
/// nên không bị ảnh hưởng bởi hạn chế theo dõi của hệ điều hành.)
bool canSendCrashReports(PrivacyState s, {required int currentVersion, required RemoteFlags flags, bool osTrackingRestricted = false}) =>
    !needsChoice(s, currentVersion: currentVersion) && s.shareUsage && s.crashReports && !flags.crashReportsKilled;
