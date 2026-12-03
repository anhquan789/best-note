import 'dart:async';

import 'connectivity_service.dart';

/// Dịch vụ mạng giả điều khiển được (test và công cụ debug).
class FakeConnectivityService implements ConnectivityService {
  // ignore: prefer_initializing_formals (tham số công khai tên `online`, trường riêng tư `_online`)
  FakeConnectivityService({bool online = true, this.checkGate}) : _online = online;

  bool _online;
  late NetworkKind _kind = _online ? NetworkKind.wifi : NetworkKind.none;
  int _listeners = 0;
  final _events = StreamController<bool>.broadcast(sync: true);
  final _kindEvents = StreamController<NetworkKind>.broadcast(sync: true);

  /// Nếu có, `isOnline()` chờ tới khi gate hoàn tất (mô phỏng kiểm tra ban đầu chậm); kết quả là giá trị TẠI LÚC GỌI (có thể đã cũ).
  final Completer<void>? checkGate;

  /// Số người đang nghe `onChanged` (kiểm hủy đăng ký).
  int get listenerCount => _listeners;

  /// Đổi trạng thái; chỉ phát sự kiện khi giá trị thật sự đổi.
  void setOnline(bool v) {
    if (v == _online) return;
    _online = v;
    _events.add(v);
    _kind = v ? NetworkKind.wifi : NetworkKind.none;
    _kindEvents.add(_kind);
  }

  /// Đổi loại mạng (di động/Wi-Fi/không có); chỉ phát khi đổi. Loại khác `none` nghĩa là có mạng.
  void setKind(NetworkKind k) {
    if (k == _kind) return;
    _kind = k;
    _kindEvents.add(k);
    final online = k != NetworkKind.none;
    if (online != _online) {
      _online = online;
      _events.add(online);
    }
  }

  @override
  Future<NetworkKind> kind() async => _kind;

  @override
  Stream<NetworkKind> get onKindChanged => _kindEvents.stream;

  @override
  Future<bool> isOnline() async {
    final snapshot = _online;
    await checkGate?.future;
    return snapshot;
  }

  @override
  Stream<bool> get onChanged => Stream<bool>.multi((c) {
        _listeners++;
        final sub = _events.stream.listen(c.add);
        c.onCancel = () {
          _listeners--;
          return sub.cancel();
        };
      });
}
