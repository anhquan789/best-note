import 'dart:async';

import 'connectivity_service.dart';

/// Khung khai báo (bước ĐỎ).
class FakeConnectivityService implements ConnectivityService {
  FakeConnectivityService({bool online = true, Completer<void>? checkGate});

  void setOnline(bool v) => throw UnimplementedError('setOnline');
  int get listenerCount => throw UnimplementedError('listenerCount');

  @override
  Future<bool> isOnline() => throw UnimplementedError('isOnline');

  @override
  Stream<bool> get onChanged => throw UnimplementedError('onChanged');
}
