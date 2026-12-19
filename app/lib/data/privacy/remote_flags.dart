import 'dart:convert';

/// Công tắc từ xa (Remote Config) do người vận hành điều khiển: tắt đo lường/báo lỗi trong sự cố riêng tư, tắt từng tính năng khi cần.
/// Không có cờ (chưa tải được, lần đầu ngoại tuyến) = không tắt gì; quyền gửi đo lường vẫn cần người dùng đồng ý nên không bị mở rộng thêm.
class RemoteFlags {
  const RemoteFlags({this.analyticsKilled = false, this.crashReportsKilled = false, this.disabledFeatures = const {}});
  static const none = RemoteFlags();

  final bool analyticsKilled, crashReportsKilled;

  /// Tên tính năng bị tắt (ví dụ `gcal`, `sync`).
  final Set<String> disabledFeatures;

  /// Đọc khoan dung: khóa lạ bị bỏ qua, sai kiểu coi như không tắt.
  factory RemoteFlags.fromMap(Map<String, Object?> m) {
    final f = m['disabledFeatures'];
    return RemoteFlags(
      analyticsKilled: m['analyticsKilled'] == true,
      crashReportsKilled: m['crashReportsKilled'] == true,
      disabledFeatures: {if (f is List) ...f.whereType<String>()},
    );
  }

  factory RemoteFlags.tryParse(String? s) {
    if (s == null) return none;
    try {
      final v = jsonDecode(s);
      return v is Map<String, Object?> ? RemoteFlags.fromMap(v) : none;
    } catch (_) {
      return none;
    }
  }

  Map<String, Object?> toJson() => {'analyticsKilled': analyticsKilled, 'crashReportsKilled': crashReportsKilled, 'disabledFeatures': disabledFeatures.toList()..sort()};

  bool featureAvailable(String feature) => !disabledFeatures.contains(feature);
}

/// Tính năng có thể bị tắt từ xa (mã khớp [RemoteFlags.disabledFeatures]).
const managedFeatures = ['gcal', 'sync'];

/// Phần còn dùng được khi công tắc từ xa tắt vài tính năng.
const baseFeatures = ['notes', 'calendar'];

class KillSwitchView {
  const KillSwitchView({required this.off, required this.working});
  final List<String> off, working;
  bool get anyOff => off.isNotEmpty;
}

/// Tính năng nào đang tắt / còn dùng bình thường. Cờ lạ bị bỏ qua; ghi chú và lịch của không gian luôn còn.
KillSwitchView killSwitchView(RemoteFlags f) {
  final off = [for (final m in managedFeatures) if (f.disabledFeatures.contains(m)) m];
  return KillSwitchView(off: off, working: [...baseFeatures, for (final m in managedFeatures) if (!off.contains(m)) m]);
}
