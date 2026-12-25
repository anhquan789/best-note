import 'dart:math';

import '../db/app_database.dart';
import 'outbox_recorder.dart' show localOnlyEntities;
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
  const SyncReport({this.pushed = 0, this.conflicts = 0, this.rejected = 0, this.failed = 0, this.stoppedOffline = false, this.autoMerged = 0, this.error, this.errorStack});
  final int pushed, conflicts, rejected, failed;

  /// Số xung đột đã tự gộp (không còn chỗ trùng) và xếp lại để gửi.
  final int autoMerged;

  /// Lượt dừng sớm vì lỗi (mất mạng hoặc lỗi bất ngờ); các thao tác chưa thử vẫn nguyên trong hàng đợi.
  final bool stoppedOffline;

  /// Lỗi thật làm dừng lượt (nếu có) cùng ngăn xếp: để Trung tâm đồng bộ nêu nguyên nhân và ghi log.
  final Object? error;
  final StackTrace? errorStack;
}

/// Đẩy hàng đợi gửi (outbox) lên [RemoteGateway]. Thời gian qua [now] và độ nhiễu qua [jitter] (không gọi đồng hồ/ngẫu nhiên trực tiếp).
/// Mỗi thao tác kết thúc ở một trong: xong (xóa khỏi hàng đợi), xung đột, bị từ chối, hoặc chờ thử lại với thời gian lùi dần.
class SyncEngine {
  SyncEngine({required this.db, required this.gateway, required this.now, required this.jitter, this.autoMerge});
  final AppDatabase db;
  final RemoteGateway gateway;
  final DateTime Function() now;
  final double Function() jitter;

  /// Thử tự gộp một thao tác vừa xung đột (mã thao tác → đã gộp và xếp lại chưa). Không truyền thì mọi xung đột chờ người dùng.
  final Future<bool> Function(String opId)? autoMerge;

  Future<SyncReport>? _running;

  /// Chạy một lượt cho tới khi hết thao tác sẵn sàng. Gọi lại khi đang chạy thì dùng chung lượt đó (mỗi thao tác chỉ gửi một lần).
  Future<SyncReport> syncOnce() => _running ??= _run().whenComplete(() => _running = null);

  Future<SyncReport> _run() async {
    var pushed = 0, conflicts = 0, rejected = 0, autoMerged = 0;
    SyncReport report({int failed = 0, bool stopped = false, Object? error, StackTrace? stack}) => SyncReport(pushed: pushed, conflicts: conflicts, rejected: rejected, failed: failed, autoMerged: autoMerged, stoppedOffline: stopped, error: error, errorStack: stack);
    // Dọn thao tác cũ của loại chưa có đường lên máy chủ (đã xếp trước Q193); sau lượt đầu không còn gì để dọn.
    await db.outbox.removeEntities(localOnlyEntities);
    while (true) {
      final ops = await db.outbox.ready(now());
      if (ops.isEmpty) return report();
      // Cả lượt coi là đang gửi: thao tác ghi thêm trong lúc này không gộp vào chúng (xem OutboxDao.coalesceUpdate).
      final ids = [for (final o in ops) o.opId];
      db.outbox.beginPush(ids);
      try {
        for (final op in ops) {
          try {
            switch (await gateway.push(op)) {
              case PushOk():
                await db.outbox.markDone(op.opId);
                pushed++;
              case PushConflict(:final remotePayload):
                await db.outbox.markConflict(op.opId, remotePayload: remotePayload);
                if (await autoMerge?.call(op.opId) == true) {
                  autoMerged++; // bản gộp đã xếp lại thành thao tác chờ; vòng sau sẽ gửi
                } else {
                  conflicts++;
                }
              case PushRejected(:final reason):
                await db.outbox.markRejected(op.opId, reason: reason);
                rejected++;
            }
          } catch (e, st) {
            // Lỗi mạng hoặc lỗi bất ngờ đều không được làm sập bộ đồng bộ: ghi lỗi, hẹn thử lại, dừng lượt.
            await db.outbox.markFailed(op.opId, error: e.toString(), retryAt: now().add(backoffDelay(op.attempts + 1, jitter: jitter())));
            return report(failed: 1, stopped: true, error: e, stack: st);
          }
        }
      } finally {
        db.outbox.endPush(ids);
      }
    }
  }
}
