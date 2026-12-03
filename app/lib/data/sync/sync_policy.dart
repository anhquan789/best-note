import 'dart:convert';

/// Loại mạng hiện tại của thiết bị.
enum NetworkKind { wifi, cellular, none }

/// Loại dữ liệu cần gửi: chữ (nhẹ) hay ảnh/tệp lớn.
enum PayloadKind { text, attachment }

/// Kết quả quyết định: gửi ngay, hay chờ (mọi thay đổi vẫn được giữ trên máy).
enum SyncGate { allow, waitOnline, waitWifi, paused }

/// Cài đặt đồng bộ (SCR-SET-SYNC). Bất biến.
class SyncSettings {
  const SyncSettings({this.wifiOnly = false, this.lowData = false, this.pausedUntil});
  final bool wifiOnly, lowData;
  final DateTime? pausedUntil;

  String toJsonString() => throw UnimplementedError();
  static SyncSettings tryParse(String? s) => throw UnimplementedError();
}

SyncGate decideSync(SyncSettings s, NetworkKind network, PayloadKind kind, {required DateTime now}) => throw UnimplementedError();
