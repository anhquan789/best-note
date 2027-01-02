import 'dart:convert';

import '../../core/services/connectivity_service.dart' show NetworkKind;

export '../../core/services/connectivity_service.dart' show NetworkKind;

/// Loại dữ liệu cần gửi: chữ (nhẹ) hay ảnh/tệp lớn.
enum PayloadKind { text, attachment }

/// Kết quả quyết định: gửi ngay, hay chờ (mọi thay đổi vẫn được giữ trên máy, không bao giờ mất).
enum SyncGate { allow, waitOnline, waitWifi, paused }

/// Thời gian của nút "tạm dừng".
const pauseLength = Duration(hours: 1);

/// Cài đặt đồng bộ (SCR-SET-SYNC). Bất biến.
class SyncSettings {
  const SyncSettings({this.wifiOnly = false, this.lowData = false, this.pausedUntil});
  final bool wifiOnly, lowData;

  /// Tạm dừng đồng bộ tới thời điểm này (UTC); null hoặc đã qua = không tạm dừng.
  final DateTime? pausedUntil;

  SyncSettings copyWith({bool? wifiOnly, bool? lowData, DateTime? pausedUntil, bool clearPause = false}) =>
      SyncSettings(wifiOnly: wifiOnly ?? this.wifiOnly, lowData: lowData ?? this.lowData, pausedUntil: clearPause ? null : (pausedUntil ?? this.pausedUntil));

  /// Chỉ có nút "tạm dừng một giờ": mốc xa hơn thế là do giờ máy lúc bấm chạy nhanh, coi như không tạm dừng (Q321).
  bool isPaused(DateTime now) => pausedUntil != null && now.isBefore(pausedUntil!) && pausedUntil!.difference(now) <= pauseLength + const Duration(minutes: 1);

  String toJsonString() => jsonEncode({'wifiOnly': wifiOnly, 'lowData': lowData, 'pausedUntil': pausedUntil?.toUtc().toIso8601String()});

  /// Đọc khoan dung: hỏng/sai kiểu thì dùng mặc định từng trường.
  static SyncSettings tryParse(String? s) {
    if (s == null) return const SyncSettings();
    try {
      final v = jsonDecode(s);
      if (v is! Map) return const SyncSettings();
      final p = v['pausedUntil'];
      return SyncSettings(
        wifiOnly: v['wifiOnly'] == true,
        lowData: v['lowData'] == true,
        pausedUntil: p is String ? DateTime.tryParse(p)?.toUtc() : null,
      );
    } catch (_) {
      return const SyncSettings();
    }
  }
}

/// Quyết định gửi hay chờ. Thứ tự: đang tạm dừng (ý người dùng) → không mạng → quy tắc trên mạng di động
/// ("Chỉ Wi-Fi" thắng "Tiết kiệm dữ liệu"; tiết kiệm dữ liệu chỉ giữ lại ảnh/tệp lớn) → Wi-Fi gửi hết.
SyncGate decideSync(SyncSettings s, NetworkKind network, PayloadKind kind, {required DateTime now}) {
  if (s.isPaused(now)) return SyncGate.paused;
  switch (network) {
    case NetworkKind.none:
      return SyncGate.waitOnline;
    case NetworkKind.wifi:
      return SyncGate.allow;
    case NetworkKind.cellular:
      if (s.wifiOnly) return SyncGate.waitWifi;
      if (s.lowData && kind == PayloadKind.attachment) return SyncGate.waitWifi;
      return SyncGate.allow;
  }
}
