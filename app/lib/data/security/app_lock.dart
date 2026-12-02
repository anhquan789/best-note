enum AuthOutcome { success, failed, cancelled, unavailable }

abstract class AppLockService {
  Future<AuthOutcome> authenticate(String reason);
}

enum LockTimeout {
  immediately,
  oneMinute,
  fiveMinutes,
  fifteenMinutes;

  Duration get duration => throw UnimplementedError();
  String get label => throw UnimplementedError();
}

enum UnlockResult { success, failed, cancelled, unavailable, tooManyAttempts }

class AppLockController {
  AppLockController({required this.service, required this.now, required bool enabled, required LockTimeout timeout});
  final AppLockService service;
  final DateTime Function() now;
  bool get locked => throw UnimplementedError();
  bool get enabled => throw UnimplementedError();
  int get failedAttempts => throw UnimplementedError();
  DateTime? get retryAfter => throw UnimplementedError();
  bool get shouldObscureSnapshot => throw UnimplementedError();
  void onBackgrounded() => throw UnimplementedError();
  void onResumed() => throw UnimplementedError();
  Future<UnlockResult> unlock() => throw UnimplementedError();
  Future<bool> enable() => throw UnimplementedError();
  Future<bool> disable() => throw UnimplementedError();
  void setTimeout(LockTimeout t) => throw UnimplementedError();
}
