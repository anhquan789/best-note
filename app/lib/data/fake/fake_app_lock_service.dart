import '../security/app_lock.dart';

class FakeAppLockService implements AppLockService {
  List<AuthOutcome> results = [];
  bool throwOnAuth = false, delay = false;
  int calls = 0;
  void release() => throw UnimplementedError();
  @override
  Future<AuthOutcome> authenticate(String reason) => throw UnimplementedError();
}
