import 'dart:async';

import 'connectivity_service.dart';

/// Dịch vụ mạng giả điều khiển được (test và công cụ debug).
class FakeConnectivityService implements ConnectivityService {
  // ignore: prefer_initializing_formals (tham số công khai tên `online`, trường riêng tư `_online`)
  FakeConnectivityService({bool online = true, this.checkGate}) : _online = online;

  bool _online;
  int _listeners = 0;
  final _events = StreamController<bool>.broadcast(sync: true);

  /// Nếu có, `isOnline()` chờ tới khi gate hoàn tất (mô phỏng kiểm tra ban đầu chậm); kết quả là giá trị TẠI LÚC GỌI (có thể đã cũ).
  final Completer<void>? checkGate;

  /// Số người đang nghe `onChanged` (kiểm hủy đăng ký).
  int get listenerCount => _listeners;

  /// Đổi trạng thái; chỉ phát sự kiện khi giá trị thật sự đổi.
  void setOnline(bool v) {
    if (v == _online) return;
    _online = v;
    _events.add(v);
  }

  void setKind(NetworkKind k) => throw UnimplementedError();

  @override
  Future<NetworkKind> kind() => throw UnimplementedError();

  @override
  Stream<NetworkKind> get onKindChanged => throw UnimplementedError();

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
