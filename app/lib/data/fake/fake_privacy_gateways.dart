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
  Future<RemoteFlags> fetch() async {
    fetchCalls++;
    if (fail) throw Exception('mạng');
    return flags;
  }
}

class FakeCrashSink implements CrashSink {
  final sent = <CrashReport>[];
  bool fail = false;

  @override
  Future<void> send(List<CrashReport> reports) async {
    if (fail) throw Exception('mạng');
    sent.addAll(reports);
  }
}
