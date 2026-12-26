import 'dart:async';

import '../security/app_lock.dart';

/// Dịch vụ xác thực giả điều khiển được (test và debug): [results] là chuỗi kết quả lần lượt (hết thì thành công).
class FakeAppLockService implements AppLockService {
  List<AuthOutcome> results = [];
  bool throwOnAuth = false, delay = false;
  int calls = 0;
  final List<AuthReason> reasons = [];
  Completer<void>? _gate;

  /// Cho phép các lần xác thực đang chờ (khi [delay] bật) hoàn tất.
  void release() => _gate?.complete();

  @override
  Future<AuthOutcome> authenticate(AuthReason reason) async {
    calls++;
    reasons.add(reason);
    if (throwOnAuth) throw StateError('lỗi plugin');
    if (delay) {
      _gate ??= Completer<void>();
      await _gate!.future;
    }
    return results.isEmpty ? AuthOutcome.success : results.removeAt(0);
  }
}
