import 'dart:math';

import '../db/app_database.dart';
import 'remote_gateway.dart';

const _baseDelayMs = 5000;
const _maxDelayMs = 15 * 60 * 1000;

/// Thời gian chờ trước lần thử thứ [attempts] (1 = sau lần thất bại đầu tiên): 5 giây, nhân đôi mỗi lần, tối đa 15 phút.
/// [jitter] trong [0, 1] co thời gian về [50%, 100%] để nhiều máy không đồng loạt thử lại cùng lúc.
Duration backoffDelay(int attempts, {required double jitter}) {
  final n = max(1, attempts);
  final raw = n >= 18 ? _maxDelayMs : min(_maxDelayMs, _baseDelayMs * (1 << (n - 1)));
  final factor = 0.5 + 0.5 * jitter.clamp(0.0, 1.0);
  return Duration(milliseconds: (raw * factor).round());
}

class SyncReport {
  const SyncReport({this.pushed = 0, this.conflicts = 0, this.rejected = 0, this.failed = 0, this.stoppedOffline = false});
  final int pushed, conflicts, rejected, failed;

  /// Lượt dừng sớm vì lỗi (mất mạng hoặc lỗi bất ngờ); các thao tác chưa thử vẫn nguyên trong hàng đợi.
  final bool stoppedOffline;
}

/// Đẩy hàng đợi gửi (outbox) lên [RemoteGateway]. Thời gian qua [now] và độ nhiễu qua [jitter] (không gọi đồng hồ/ngẫu nhiên trực tiếp).
/// Mỗi thao tác kết thúc ở một trong: xong (xóa khỏi hàng đợi), xung đột, bị từ chối, hoặc chờ thử lại với thời gian lùi dần.
class SyncEngine {
  SyncEngine({required this.db, required this.gateway, required this.now, required this.jitter});
  final AppDatabase db;
  final RemoteGateway gateway;
  final DateTime Function() now;
  final double Function() jitter;

  Future<SyncReport>? _running;

  /// Chạy một lượt cho tới khi hết thao tác sẵn sàng. Gọi lại khi đang chạy thì dùng chung lượt đó (mỗi thao tác chỉ gửi một lần).
  Future<SyncReport> syncOnce() => _running ??= _run().whenComplete(() => _running = null);

  Future<SyncReport> _run() async {
    var pushed = 0, conflicts = 0, rejected = 0;
    SyncReport report({int failed = 0, bool stopped = false}) => SyncReport(pushed: pushed, conflicts: conflicts, rejected: rejected, failed: failed, stoppedOffline: stopped);
    while (true) {
      final ops = await db.outbox.ready(now());
      if (ops.isEmpty) return report();
      for (final op in ops) {
        try {
          switch (await gateway.push(op)) {
            case PushOk():
              await db.outbox.markDone(op.opId);
              pushed++;
            case PushConflict(:final remotePayload):
              await db.outbox.markConflict(op.opId, remotePayload: remotePayload);
              conflicts++;
            case PushRejected(:final reason):
              await db.outbox.markRejected(op.opId, reason: reason);
              rejected++;
          }
        } catch (e) {
          // Lỗi mạng hoặc lỗi bất ngờ đều không được làm sập bộ đồng bộ: ghi lỗi, hẹn thử lại, dừng lượt.
          await db.outbox.markFailed(op.opId, error: e.toString(), retryAt: now().add(backoffDelay(op.attempts + 1, jitter: jitter())));
          return report(failed: 1, stopped: true);
        }
      }
    }
  }
}
