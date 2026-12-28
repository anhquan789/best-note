import 'dart:math';

import '../db/app_database.dart';
import '../db/outbox_op.dart';
import '../firebase/doc_store.dart' show DocUnavailable;
import 'outbox_recorder.dart' show localOnlyEntities;
import 'remote_gateway.dart';

const _baseDelayMs = 5000;
const _maxDelayMs = maxRetryDelayMs;

/// Số lần lỗi bất ngờ (không phải lỗi mạng) liên tiếp của một thao tác trước khi đưa vào mục bị từ chối.
const maxUnexpectedAttempts = 8;

/// Số lần lỗi bất ngờ được ghi ở đầu `lastError` (không cần đổi lược đồ DB); lỗi mạng ghi đè nên đếm lại từ đầu.
final _unexpectedMark = RegExp(r'^unexpected:(\d+) ');

/// Số ghi chú KHÁC NHAU gửi cùng lúc. Mỗi ghi chú là một giao dịch đi về máy chủ hai lượt, gửi lần lượt thì 500 ghi chú mất vài phút (Q298).
const maxParallelNotePushes = 6;

/// Máy chủ phải trả lời ngần này lần trong lượt rồi mới gửi song song: mạng chết thì chỉ một thao tác bị tính là thất bại.
const _probePushes = 3;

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

  /// Lượt dừng sớm vì lỗi (mất mạng); các thao tác chưa thử vẫn nguyên trong hàng đợi.
  final bool stoppedOffline;

  /// Lỗi thật gặp trong lượt (làm dừng lượt, hoặc chỉ làm hoãn một bản ghi) cùng ngăn xếp: để Trung tâm đồng bộ nêu nguyên nhân và ghi log.
  final Object? error;
  final StackTrace? errorStack;
}

/// Đẩy hàng đợi gửi (outbox) lên [RemoteGateway]. Thời gian qua [now] và độ nhiễu qua [jitter] (không gọi đồng hồ/ngẫu nhiên trực tiếp).
/// Mỗi thao tác kết thúc ở một trong: xong (xóa khỏi hàng đợi), xung đột, bị từ chối, hoặc chờ thử lại với thời gian lùi dần.
/// Lỗi mạng dừng cả lượt; lỗi khác chỉ hoãn bản ghi đó (bản ghi khác vẫn gửi), quá [maxUnexpectedAttempts] lần thì bị từ chối.
class SyncEngine {
  SyncEngine({required this.db, required this.gateway, required this.now, required this.jitter, this.autoMerge});
  final AppDatabase db;
  final RemoteGateway gateway;
  final DateTime Function() now;
  final double Function() jitter;

  /// Thử tự gộp một thao tác vừa xung đột (mã thao tác → đã gộp và xếp lại chưa). Không truyền thì mọi xung đột chờ người dùng.
  final Future<bool> Function(String opId)? autoMerge;

  /// Gọi giữa các đợt gửi (còn việc sau đó), để màn đồng bộ cho thấy số chờ giảm dần.
  Future<void> Function()? onProgress;

  Future<SyncReport>? _running;

  /// Chạy một lượt cho tới khi hết thao tác sẵn sàng. Gọi lại khi đang chạy thì dùng chung lượt đó (mỗi thao tác chỉ gửi một lần).
  Future<SyncReport> syncOnce() => _running ??= _run().whenComplete(() => _running = null);

  Future<SyncReport> _run() async {
    var pushed = 0, conflicts = 0, rejected = 0, autoMerged = 0, failed = 0;
    Object? error;
    StackTrace? errorStack;
    final skipped = <String>{}; // đã lỗi bất ngờ trong lượt này: không thử lại ngay dù đã tới giờ hẹn
    SyncReport report({bool stopped = false}) => SyncReport(pushed: pushed, conflicts: conflicts, rejected: rejected, failed: failed, autoMerged: autoMerged, stoppedOffline: stopped, error: error, errorStack: errorStack);
    // Dọn thao tác cũ của loại chưa có đường lên máy chủ (đã xếp trước Q193); sau lượt đầu không còn gì để dọn.
    await db.outbox.removeEntities(localOnlyEntities);
    // Sự kiện, việc còn kẹt xung đột (bản trước, tắt app giữa lúc gộp): gửi lại để tự gỡ (Q394).
    if (autoMerge != null) await db.outbox.requeueConflicts(const {'event', 'task'});
    while (true) {
      final ops = [for (final o in await db.outbox.ready(now())) if (!skipped.contains(o.opId)) o];
      if (ops.isEmpty) return report();
      // Cả lượt coi là đang gửi: thao tác ghi thêm trong lúc này không gộp vào chúng (xem OutboxDao.coalesceUpdate).
      final ids = [for (final o in ops) o.opId];
      db.outbox.beginPush(ids);
      try {
        var i = 0;
        while (i < ops.length) {
          if (pushed + conflicts + rejected + autoMerged > 0) await onProgress?.call();
          // Chỉ ghi chú liền nhau được gửi cùng lúc (mỗi ghi chú tối đa một thao tác trong `ready`). Thư mục, thẻ và mọi loại khác gửi một mình,
          // đúng thứ tự trong hàng đợi, nên ghi chú không bao giờ tới trước thư mục hay thẻ của nó.
          var end = i + 1;
          if (ops[i].entity == 'note' && pushed + conflicts + rejected + autoMerged >= _probePushes) {
            while (end < ops.length && end - i < maxParallelNotePushes && ops[end].entity == 'note') {
              end++;
            }
          }
          final window = ops.sublist(i, end);
          i = end;
          // Chờ cả đợt rồi mới ghi kết quả: cái đã tới máy chủ phải được ghi nhận dù cái khác lỗi mạng.
          await db.outbox.markSending([for (final op in window) op.opId]);
          final sent = await Future.wait([for (final op in window) _send(op)]);
          var offline = false;
          for (var k = 0; k < window.length; k++) {
            final op = window[k];
            var (result, failure, trace) = sent[k];
            if (result != null) {
              try {
                switch (result) {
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
                failure = e;
                trace = st;
              }
            }
            if (failure == null) continue;
            // Không lỗi nào được làm sập bộ đồng bộ: ghi lại rồi hẹn thử lại.
            error = failure;
            errorStack = trace;
            failed++;
            // Lỗi mạng (hoặc lỗi khi ghi kết quả đã nhận vào máy): dừng lượt sau khi xử lý xong đợt này.
            if (failure is RemoteUnavailable || failure is DocUnavailable || result != null) {
              await _retryLater(op, failure.toString());
              offline = true;
              continue;
            }
            skipped.add(op.opId);
            final times = 1 + (int.tryParse(_unexpectedMark.firstMatch(op.lastError ?? '')?.group(1) ?? '') ?? 0);
            if (times >= maxUnexpectedAttempts) {
              await db.outbox.markRejected(op.opId, reason: 'unexpected_error');
              rejected++;
            } else {
              await _retryLater(op, 'unexpected:$times $failure');
            }
          }
          if (offline) return report(stopped: true);
        }
      } finally {
        db.outbox.endPush(ids);
      }
    }
  }

  Future<(PushResult?, Object?, StackTrace?)> _send(OutboxOp op) async {
    try {
      return (await gateway.push(op), null, null);
    } catch (e, st) {
      return (null, e, st);
    }
  }

  Future<void> _retryLater(OutboxOp op, String error) => db.outbox.markFailed(op.opId, error: error, retryAt: now().add(backoffDelay(op.attempts + 1, jitter: jitter())));
}
