import '../db/outbox_op.dart';
import '../sync/remote_gateway.dart';

/// Cổng giả điều khiển được cho test và debug (không có mạng thật).
class FakeRemoteGateway implements RemoteGateway {
  @override
  Future<PushResult> push(OutboxOp op) => throw UnimplementedError();

  bool online = true;
  final applied = <OutboxOp>[];
  int pushAttempts = 0;
  int revisionOf(String entity, String id) => throw UnimplementedError();
  void setServer(String entity, String id, {required int revision, required String payload}) => throw UnimplementedError();
  void revokeAccess(String entity, String id) => throw UnimplementedError();
  void failNext(int n) => throw UnimplementedError();
  void dropResponseNext(int n) => throw UnimplementedError();
  void failAfterPushes(int n) => throw UnimplementedError();
  void throwUnexpectedNext(String message) => throw UnimplementedError();
}
