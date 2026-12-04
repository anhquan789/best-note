import '../privacy/crash_report.dart';
import '../privacy/remote_flags.dart';
import '../repositories/privacy_gateways.dart';

/// Bản giả điều khiển được. Chỉ debug và test.
class FakeRemoteFlagsGateway implements RemoteFlagsGateway {
  FakeRemoteFlagsGateway([this.flags = RemoteFlags.none]);
  RemoteFlags flags;
  bool fail = false;
  int fetchCalls = 0;

  @override
  Future<RemoteFlags> fetch() => throw UnimplementedError();
}

class FakeCrashSink implements CrashSink {
  final sent = <CrashReport>[];
  bool fail = false;

  @override
  Future<void> send(List<CrashReport> reports) => throw UnimplementedError();
}
