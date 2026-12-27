import 'dart:async';

import 'package:flutter/foundation.dart' show kReleaseMode;

import '../db/app_database.dart';
import '../db/outbox_op.dart' show OutboxCounts, retryHorizon;
import '../firebase/doc_store.dart' show DocPermissionDenied;
import 'sync_engine.dart';
import 'sync_policy.dart';

/// Hẹn giờ trừu tượng để test tua thời gian (không dùng `Timer` thật trong logic).
abstract class SyncScheduler {
  SyncTimer schedule(Duration delay, void Function() callback);
}

abstract class SyncTimer {
  void cancel();
}

/// Trạng thái hiển thị: chờ gửi/xử lý, đang đồng bộ, đã đồng bộ, ngoại tuyến, lỗi (có mạng nhưng gửi chưa được).
/// [disabled]: đồng bộ chưa đủ điều kiện (chưa đăng nhập thật, chưa đồng ý hoặc chưa bật): thao tác vẫn nằm trong hàng đợi, không gọi máy chủ.
enum SyncMode { pending, syncing, synced, offline, error, disabled }

/// Mô tả lỗi đồng bộ cho người đọc: `Kiểu: thông điệp`, cắt ở [maxLen] ký tự.
/// [redact] (mặc định bật ở bản release): cắt uid, mã tài liệu dài và email, giữ kiểu lỗi, thao tác và tên bộ sưu tập,
/// vì thông điệp Firestore có thể chứa đường dẫn tài liệu (có uid).
String describeSyncError(Object e, {int maxLen = 280, bool redact = kReleaseMode}) {
  var text = '${e.runtimeType}: $e'.replaceAll(RegExp(r'\s+'), ' ').trim();
  if (redact) text = _redactIds(text);
  return text.length <= maxLen ? text : '${text.substring(0, maxLen - 1)}…';
}

/// Mã dài ≥ 20 ký tự có ít nhất một chữ số (uid, UUID, mã tài liệu) và email → `…`; giữ tiền tố `p_`. Tên kiểu lỗi không có chữ số nên không bị cắt.
String _redactIds(String text) => text
    .replaceAll(RegExp(r'[\w.+-]+@[\w-]+(\.[\w-]+)+'), '…@…')
    .replaceAllMapped(RegExp(r'(p_)?(?=[A-Za-z_-]*\d)[A-Za-z0-9_-]{20,}'), (m) => '${m[1] ?? ''}…');

/// Dòng nhật ký console cho lỗi đồng bộ; null ở bản release (không in uid hay đường dẫn ra console của thiết bị).
String? syncErrorLogLine(Object e, {bool release = kReleaseMode}) => release ? null : '[sync] sync error: ${describeSyncError(e, redact: false)}';

class SyncStatus {
  const SyncStatus({required this.mode, this.pending = 0, this.conflicts = 0, this.rejected = 0, this.lastSyncedAt, this.errorCode, this.errorDetail, this.firstDownload = false});
  final SyncMode mode;

  /// Đang kéo dữ liệu về lần đầu (máy mới cài, máy thứ hai): chưa từng đồng bộ xong và chưa kéo trọn lần nào.
  final bool firstDownload;

  /// Chỉ khi [mode] là `error`: `permission` = máy chủ từ chối quyền ghi/đọc (ví dụ Rules chưa được triển khai), null = lỗi mạng chung.
  final String? errorCode;

  /// Chỉ khi [mode] là `error`: kiểu lỗi và thông điệp thật của lần lỗi gần nhất (cắt ngắn) để người dùng/nhà phát triển biết nguyên nhân; null nếu không rõ.
  final String? errorDetail;

  /// Thao tác chờ gửi (kể cả đang chờ thử lại), xung đột cần gộp, và bị từ chối.
  final int pending, conflicts, rejected;

  /// Bản sao cộng thêm số bị từ chối và xung đột của không gian chung. Còn mục cần xem thì không còn là "đã đồng bộ",
  /// giống cách bộ điều phối xử thay đổi bị từ chối của không gian đang mở.
  SyncStatus withShared({int rejected = 0, int conflicts = 0}) => SyncStatus(
      mode: mode == SyncMode.synced && this.rejected + rejected + this.conflicts + conflicts > 0 ? SyncMode.pending : mode,
      pending: pending, conflicts: this.conflicts + conflicts, rejected: this.rejected + rejected, lastSyncedAt: lastSyncedAt, errorCode: errorCode, errorDetail: errorDetail, firstDownload: firstDownload);
  final DateTime? lastSyncedAt;
}

/// Quyết định KHI NÀO đồng bộ và báo trạng thái: ghi cục bộ (gom trong [debounce]), có mạng trở lại và mở lại app (ngay), tới giờ hẹn thử lại.
/// Mất mạng thì không gọi máy chủ. Kích hoạt chồng lên lượt đang chạy thì chạy thêm một lượt sau đó để không bỏ sót thao tác mới.
class SyncCoordinator {
  // ignore: prefer_initializing_formals (tham số công khai `online`, trạng thái riêng tư `_online` đổi theo thời gian)
  SyncCoordinator({required this.engine, required this.db, required this.now, required this.scheduler, required bool online, this.debounce = const Duration(seconds: 2), SyncGate Function()? gate, this.onFinished, this.onError, bool Function()? eligible, this.prepare, this.pull, this.pullEvery = const Duration(minutes: 1), this.includeOtherWorkspaces = false, DateTime? lastSyncedAt})
      // ignore: prefer_initializing_formals (tham số công khai `online`, trạng thái riêng tư `_online` đổi theo thời gian)
      : _online = online,
        _gate = gate ?? (() => SyncGate.allow),
        _eligible = eligible ?? (() => true),
        _status = SyncStatus(mode: SyncMode.synced, lastSyncedAt: lastSyncedAt) {
    engine.onProgress = _progress;
  }
  final SyncEngine engine;

  /// Tính cả thao tác đang chờ ở các KHÔNG GIAN KHÁC trong cùng DB (không gian chung đồng bộ nền qua hub): cộng vào số đếm và chặn báo "đã đồng bộ" khi còn chờ.
  /// Chỉ MỘT truy vấn cho cả hai số (`countsWithElsewhere`).
  final bool includeOtherWorkspaces;
  final AppDatabase db;
  final DateTime Function() now;
  final SyncScheduler scheduler;

  /// Gọi khi một lượt đồng bộ kết thúc (còn trực tuyến): true = xong không lỗi, false = lỗi/mất mạng giữa chừng. Dùng cho đo lường.
  final void Function(bool ok)? onFinished;

  /// Gọi với lỗi thật (và ngăn xếp) mỗi khi một bước đồng bộ ném lỗi, để ghi log.
  final void Function(Object error, StackTrace stack)? onError;
  final Duration debounce;
  /// Chính sách đồng bộ hiện hành (chỉ Wi-Fi, tiết kiệm dữ liệu, tạm dừng...). Chặn thì thay đổi vẫn nằm trong hàng đợi, chờ tới khi được phép.
  final SyncGate Function() _gate;
  bool get _allowed => _gate() == SyncGate.allow;

  /// Đủ điều kiện đồng bộ chưa (đăng nhập thật + đã đồng ý + đã bật). Khác với [_gate]: "Đồng bộ ngay" do người dùng bấm vẫn KHÔNG vượt qua được.
  final bool Function() _eligible;

  /// Việc làm MỘT lần trước lượt đầu (tạo không gian cá nhân trên máy chủ); lỗi thì lượt sau thử lại.
  final Future<void> Function()? prepare;

  /// Kéo dữ liệu về (sau khi đẩy). Giãn tối thiểu [pullEvery] giữa hai lần trừ khi người dùng bấm, mở lại app hoặc có mạng lại.
  final Future<void> Function()? pull;
  final Duration pullEvery;
  DateTime? _lastPull;
  bool _prepared = false, _forcePull = false;
  var _pullFailures = 0; // lượt kéo lỗi tạm liên tiếp: giãn dần thời gian tự thử lại
  var _elsewhere = 0, _sharedAttempts = 0; // thao tác chờ ở không gian khác (lần đọc gần nhất) và số lần hẹn thử lại liên tiếp

  bool _online, _disposed = false, _again = false;
  Future<SyncReport?>? _running;
  SyncTimer? _debounce, _retry;
  SyncStatus _status;
  final _controller = StreamController<SyncStatus>.broadcast();

  SyncStatus get status => _status;
  Stream<SyncStatus> get changes => _controller.stream;

  void _set(SyncStatus s) {
    if (_disposed) return;
    _status = s;
    _controller.add(s);
  }

  SyncStatus _with(SyncMode mode, {DateTime? lastSyncedAt, int? pending, int? conflicts, int? rejected}) => SyncStatus(
        mode: mode,
        pending: pending ?? _status.pending,
        conflicts: conflicts ?? _status.conflicts,
        rejected: rejected ?? _status.rejected,
        lastSyncedAt: lastSyncedAt ?? _status.lastSyncedAt,
      );

  Future<OutboxCounts> _counts() async {
    if (!includeOtherWorkspaces) return db.outbox.counts();
    final c = await db.outbox.countsWithElsewhere();
    _elsewhere = c.pendingElsewhere;
    return c.pendingElsewhere == 0 ? c.own : OutboxCounts(pending: c.own.pending + c.pendingElsewhere, conflict: c.own.conflict, rejected: c.own.rejected);
  }

  /// Giữa lượt đẩy: số chờ giảm dần trên màn đồng bộ. Đọc số lỗi thì bỏ qua, không được làm hỏng lượt đẩy.
  Future<void> _progress() async {
    try {
      final c = await _counts();
      if (!_disposed && _online) _set(_with(SyncMode.syncing, pending: c.pending, conflicts: c.conflict, rejected: c.rejected));
    } catch (_) {}
  }

  /// Lượt đẩy ở không gian khác (hub) cũng làm số chờ giảm dần trên màn đồng bộ.
  Future<void> reportProgress() => _progress();

  /// Đọc lại số đếm từ hàng đợi và đặt trạng thái nghỉ (ngoại tuyến / chờ xử lý / đã đồng bộ).
  Future<void> refresh() async {
    final OutboxCounts c;
    try {
      c = await _counts();
    } catch (_) {
      if (_disposed) return; // DB đã đóng cùng lúc bộ điều phối bị hủy: bỏ qua lượt đọc dở
      rethrow;
    }
    if (_disposed) return;
    final mode = !_eligible() ? SyncMode.disabled : (!_online ? SyncMode.offline : (c.total > 0 ? SyncMode.pending : SyncMode.synced));
    _set(_with(mode, pending: c.pending, conflicts: c.conflict, rejected: c.rejected));
  }

  /// Gọi sau mỗi lần ghi cục bộ (đã xếp thao tác vào outbox).
  /// [shared]: ghi ở không gian chung (không nằm trong hàng đợi của [db]); lượt kế tiếp phải kéo/đẩy qua hub ngay, không chờ `pullEvery`.
  void onLocalWrite({bool shared = false}) {
    if (_disposed) return;
    if (shared) _forcePull = true;
    if (!_eligible()) {
      unawaited(refresh()); // chưa đủ điều kiện: thao tác nằm lại hàng đợi, không gọi máy chủ
      return;
    }
    if (!_online) return;
    if (!_allowed) {
      unawaited(refresh()); // giữ lại, chờ chính sách cho phép
      return;
    }
    if (_running != null) _again = true;
    _debounce?.cancel();
    _debounce = scheduler.schedule(debounce, () => unawaited(_run()));
  }

  void onConnectivity(bool online) {
    if (_disposed) return;
    _online = online;
    if (!_eligible()) {
      unawaited(refresh());
      return;
    }
    if (!online) {
      _debounce?.cancel();
      _retry?.cancel();
      _set(_with(SyncMode.offline));
      unawaited(refresh());
      return;
    }
    _debounce?.cancel();
    _forcePull = true;
    unawaited(_run());
  }

  /// Gọi khi chính sách đồng bộ hoặc loại mạng đổi.
  void onPolicyChanged() {
    if (_disposed) return;
    _debounce?.cancel();
    _retry?.cancel();
    if (_eligible() && _online && _allowed) {
      unawaited(_run());
    } else {
      unawaited(refresh());
    }
  }

  void onAppResumed() {
    if (_disposed || !_online) return;
    _forcePull = true;
    unawaited(_run());
  }

  /// "Gửi ngay" / "Thử lại" do người dùng bấm: bỏ qua thời gian chờ lùi và thử ngay. Trả báo cáo, hoặc null khi ngoại tuyến / đã hủy.
  Future<SyncReport?> syncNow() async {
    if (_disposed) return null;
    if (!_eligible()) {
      await refresh();
      return null;
    }
    if (!_online) return null;
    includeOtherWorkspaces ? await db.outbox.clearBackoffAll() : await db.outbox.clearBackoff();
    _forcePull = true;
    return _run(force: true); // người dùng chủ động bấm: bỏ qua chính sách
  }

  Future<SyncReport?> _run({bool force = false}) {
    if (_disposed || !_online) return Future.value();
    if (!_eligible()) {
      unawaited(refresh());
      return Future.value();
    }
    if (!force && !_allowed) {
      unawaited(refresh());
      return Future.value();
    }
    if (_running != null) {
      _again = true;
      return _running!;
    }
    return _running = _loop().whenComplete(() => _running = null);
  }

  Future<SyncReport?> _loop() async {
    _retry?.cancel();
    SyncReport? report;
    var failed = false;
    var stuck = false; // có bản ghi bị hoãn vì lỗi bất ngờ: vẫn tải về nhưng trạng thái là lỗi
    String? errorCode, errorDetail;
    var retryPull = false; // lượt này không kéo được vì lỗi tạm: phải tự hẹn, không chờ người dùng (Q308)
    void fail(Object e, StackTrace st) {
      failed = true;
      errorDetail = describeSyncError(e);
      if (e is DocPermissionDenied) errorCode = 'permission';
      onError?.call(e, st);
    }

    if (!_prepared && prepare != null) {
      try {
        await prepare!();
        _prepared = true;
      } catch (e, st) {
        fail(e, st);
        retryPull = pull != null && e is! DocPermissionDenied;
      }
    }
    do {
      if (failed) break;
      _again = false;
      final c = await _counts();
      _set(_with(SyncMode.syncing, pending: c.pending, conflicts: c.conflict, rejected: c.rejected));
      try {
        report = await engine.syncOnce();
        stuck = false;
        if (!report.stoppedOffline && report.error != null) {
          stuck = true;
          errorDetail = describeSyncError(report.error!);
          onError?.call(report.error!, report.errorStack ?? StackTrace.current);
        }
        if (report.stoppedOffline) {
          if (report.error != null) {
            fail(report.error!, report.errorStack ?? StackTrace.current);
          } else {
            failed = true;
          }
        }
      } catch (e, st) {
        fail(e, st);
      }
      // Giờ máy bị chỉnh lùi thì khoảng cách âm: kéo luôn, không chờ giờ đuổi kịp mốc cũ (Q321).
      final since = _lastPull == null ? null : now().difference(_lastPull!);
      if (!failed && pull != null && (_forcePull || since == null || since.isNegative || since >= pullEvery)) {
        _forcePull = false;
        if (_lastPull == null && _status.lastSyncedAt == null) {
          _set(SyncStatus(mode: SyncMode.syncing, pending: _status.pending, conflicts: _status.conflicts, rejected: _status.rejected, firstDownload: true));
        }
        try {
          await pull!();
          _lastPull = now();
          _pullFailures = 0;
        } catch (e, st) {
          fail(e, st);
          if (e is! DocPermissionDenied) {
            _forcePull = true; // lượt kế tiếp chắc chắn kéo
            retryPull = true;
          }
        }
      }
    } while (_again && _online && !_disposed && !failed);
    if (_disposed) return report;
    if (_online) onFinished?.call(!failed && !stuck);
    final c = await _counts();
    final mode = !_eligible()
        ? SyncMode.disabled
        : !_online
        ? SyncMode.offline
        : failed || stuck
            ? SyncMode.error
            : (c.total == 0 ? SyncMode.synced : SyncMode.pending);
    _set(SyncStatus(mode: mode, pending: c.pending, conflicts: c.conflict, rejected: c.rejected, lastSyncedAt: mode == SyncMode.synced ? now() : _status.lastSyncedAt, errorCode: mode == SyncMode.error ? errorCode : null, errorDetail: mode == SyncMode.error ? errorDetail : null));
    final next = await db.outbox.nextRetryAt();
    if (_disposed || !_online) return report;
    // Chỉ MỘT hẹn giờ: lấy việc tới sớm nhất trong hàng đợi gửi, không gian chung và lượt kéo lỗi.
    Duration? wait;
    void atMost(Duration d) {
      final v = d.isNegative ? Duration.zero : d;
      if (wait == null || v < wait!) wait = v;
    }

    var shared = false;
    if (next != null) {
      final d = next.difference(now());
      atMost(d > retryHorizon ? Duration.zero : d);
    } else if (_elsewhere > 0 && _eligible()) {
      // Hub nuốt lỗi từng không gian và `nextRetryAt` chỉ đọc DB gốc: còn thao tác chờ ở không gian chung thì tự thử lại (30 giây, gấp đôi mỗi lần, tối đa 10 phút).
      atMost(Duration(seconds: (30 << _sharedAttempts.clamp(0, 5)).clamp(30, 600)));
      _sharedAttempts++;
      shared = true;
    } else if (_elsewhere == 0) {
      _sharedAttempts = 0;
    }
    if (retryPull && _eligible() && _allowed) atMost(backoffDelay(++_pullFailures, jitter: engine.jitter()));
    if (wait != null) {
      _retry = scheduler.schedule(wait!, () {
        if (shared) _forcePull = true;
        unawaited(_run());
      });
    }
    return report;
  }

  void dispose() {
    if (_disposed) return;
    _disposed = true;
    _debounce?.cancel();
    _retry?.cancel();
    unawaited(_controller.close());
  }
}
