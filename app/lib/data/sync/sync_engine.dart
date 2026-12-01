import '../db/app_database.dart';
import 'remote_gateway.dart';

/// Thời gian chờ trước lần thử thứ [attempts] (1 = sau lần thất bại đầu tiên): 5 giây, nhân đôi mỗi lần, tối đa 15 phút.
/// [jitter] trong [0, 1] co thời gian về [50%, 100%] để nhiều máy không đồng loạt thử lại cùng lúc.
Duration backoffDelay(int attempts, {required double jitter}) => throw UnimplementedError();

class SyncReport {
  const SyncReport({this.pushed = 0, this.conflicts = 0, this.rejected = 0, this.failed = 0, this.stoppedOffline = false});
  final int pushed, conflicts, rejected, failed;
  final bool stoppedOffline;
}

class SyncEngine {
  SyncEngine({required this.db, required this.gateway, required this.now, required this.jitter});
  final AppDatabase db;
  final RemoteGateway gateway;
  final DateTime Function() now;
  final double Function() jitter;

  Future<SyncReport> syncOnce() => throw UnimplementedError();
}
