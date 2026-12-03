import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../security/app_lock.dart';

/// Dịch vụ xác thực hệ điều hành; null = chưa khả dụng (bản release chưa nối `local_auth`).
final appLockServiceProvider = Provider<AppLockService?>((ref) => null);

class AppLockState {
  const AppLockState({this.enabled = false, this.locked = false, this.obscure = false, this.available = true, this.timeout = LockTimeout.oneMinute, this.retryAfter});
  final bool enabled, locked, obscure, available;
  final LockTimeout timeout;
  final DateTime? retryAfter;
}

class AppLockNotifier extends Notifier<AppLockState> {
  @override
  AppLockState build() => throw UnimplementedError();

  Future<bool> enable() => throw UnimplementedError();
  Future<bool> disable() => throw UnimplementedError();
  void setTimeout(LockTimeout t) => throw UnimplementedError();
  Future<UnlockResult> unlock() => throw UnimplementedError();
  void onBackgrounded() => throw UnimplementedError();
  void onResumed() => throw UnimplementedError();
}

final appLockProvider = NotifierProvider<AppLockNotifier, AppLockState>(AppLockNotifier.new);
