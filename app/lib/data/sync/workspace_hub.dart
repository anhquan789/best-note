import '../../core/utils/ids.dart';
import '../db/app_database.dart';
import '../drift/attachment_cleanup.dart';
import '../firebase/doc_store.dart';
import '../firebase/firestore_remote_gateway.dart';
import 'conflict_resolver.dart';
import 'field_conflict_resolver.dart';
import 'outbox_recorder.dart';
import 'pull_engine.dart';
import 'sync_engine.dart';

/// Kết quả một lượt đồng bộ các không gian chung.
class WorkspaceSyncReport {
  /// Không gian đã gửi và kéo xong.
  final synced = <String>[];

  /// Không gian đã kéo được dữ liệu về, kể cả khi một thao tác gửi còn lỗi (khi đó nằm cả ở [failed]).
  final pulled = <String>[];

  /// Không gian đã mất quyền nên dữ liệu trên máy đã bị xóa.
  final purged = <String>[];

  /// Tổng thao tác chưa gửi đã bị xóa theo các không gian [purged] (Q319).
  var unsentLost = 0;

  /// Không gian lỗi (mã → lỗi); các không gian khác vẫn chạy.
  final failed = <String, Object>{};

  /// Không đọc được danh sách `memberships` (mạng, quyền): lượt này không thêm cũng không xóa gì.
  bool listFailed = false;

  /// Lỗi khi đọc danh sách, khi [listFailed].
  Object? listError;

  /// Lỗi đáng tự thử lại của lượt này: danh sách hoặc một không gian lỗi tạm. Lỗi quyền thì không (thử lại cũng vậy).
  Object? get retryableError {
    for (final e in [?listError, ...failed.values]) {
      if (e is! DocPermissionDenied) return e;
    }
    return null;
  }
}

/// Không gian chung chưa tải được vì lỗi tạm: lượt đồng bộ coi là chưa xong để bộ điều phối hẹn thử lại (Q311).
class SharedSyncFailed implements Exception {
  const SharedSyncFailed(this.cause);
  final Object cause;
  @override
  String toString() => 'SharedSyncFailed: $cause';
}

/// Đồng bộ các không gian CHUNG của người dùng (R3-DESIGN lát A2). Danh sách lấy từ chỉ mục `users/{uid}/memberships` (chỉ chính chủ đọc, Functions ghi);
/// mỗi không gian có khung nhìn DB riêng ([AppDatabase.view], cùng tệp, lọc theo `workspace_id`), cổng và bộ kéo riêng. Không gian cá nhân `p_<uid>`
/// do bộ điều phối hiện có lo, hub không đụng tới.
///
/// Mất quyền (bị đuổi, không gian bị xóa): chỉ xóa dữ liệu máy khi (1) đọc được danh sách `memberships` và không gian vắng mặt, VÀ (2) máy chủ xác nhận
/// không còn là thành viên (`members/{uid}` không có hoặc bị từ chối). Chỉ mục lỗi thời hoặc lỗi mạng thì giữ nguyên dữ liệu.
class WorkspaceSyncHub {
  WorkspaceSyncHub({required this.base, required this.store, required this.uid, required this.now, double Function()? jitter, this.isSyncExcluded, this.removeFiles, this.beforePurge, this.onProgress, this.onMerged, this.onData}) : _jitter = jitter ?? (() => 0.5);
  final AppDatabase base;
  final DocStore store;
  final String uid;
  final DateTime Function() now;
  final double Function() _jitter;
  final bool Function(String entity, String id)? isSyncExcluded;

  /// Xóa tệp đính kèm của không gian đã mất quyền (null = chỉ dọn DB).
  final LocalFileRemover? removeFiles;

  /// Gọi TRƯỚC khi xóa một không gian đã mất quyền, để trình soạn đang mở ở đó thôi ghi (không ghi ngược lại dữ liệu vừa xóa).
  final void Function(String workspaceId)? beforePurge;

  /// Gọi giữa lượt đẩy của mỗi không gian (màn đồng bộ đếm lùi).
  final Future<void> Function()? onProgress;

  /// Gọi ngay khi vừa tự gộp một xung đột trên máy: lượt này có thể đứt trước khi kéo, mà màn đang mở vẫn phải đọc lại bản gộp.
  final void Function()? onMerged;

  /// Gọi trong lúc kéo một không gian chung khi có thêm đáng kể dữ liệu (Q365).
  final Future<void> Function()? onData;

  static const _limit = 200;

  /// [first]: không gian đang mở, kéo trước; [afterFirst] chạy ngay sau nó (một lần, kể cả khi [first] không có trong danh sách).
  Future<WorkspaceSyncReport> syncAll({String? first, Future<void> Function()? afterFirst}) async {
    final report = WorkspaceSyncReport();
    final List<String> ids;
    try {
      ids = [for (final d in await store.list('users/$uid/memberships', limit: _limit)) d.id];
    } catch (e) {
      report.listFailed = true;
      report.listError = e;
      return report;
    }
    final personal = personalWorkspaceId(uid);
    final shared = [for (final w in ids) if (w != personal) w];
    for (final wid in shared) {
      try {
        await _syncOne(wid, report);
        report.synced.add(wid);
      } catch (e) {
        report.failed[wid] = e;
      }
    }
    // Chỉ xét xóa những không gian CHUNG (không phải p_*): p_local và p_<mã khác> không bao giờ bị xóa ở đây.
    final known = [for (final w in await base.knownWorkspaceIds()) if (!isPersonalCloudId(w)) w];
    for (final wid in known) {
      if (shared.contains(wid)) continue;
      if (await _confirmedLost(wid)) {
        beforePurge?.call(wid);
        report.unsentLost += await base.purgeWorkspace(wid, removeFiles: removeFiles);
        report.purged.add(wid);
      }
    }
    return report;
  }

  Future<void> _syncOne(String wid, WorkspaceSyncReport report) async {
    final view = AppDatabase.view(base, wid);
    final gateway = FirestoreRemoteGateway(store: store, uid: uid, workspaceIdOverride: wid, isSyncExcluded: isSyncExcluded);
    // Tự gộp xung đột như không gian cá nhân (Q335), trên ĐÚNG khung nhìn của không gian đang đẩy: không có thì hai người sửa hai khối khác nhau
    // cũng phải gỡ tay.
    final recorder = OutboxRecorder(view, now: now, newOpId: newUuid);
    final notes = ConflictResolver(view, recorder: recorder, now: now), fields = FieldConflictResolver(view, recorder: recorder, now: now);
    Future<bool> autoMerge(String opId) async {
      final merged = await notes.tryAutoMerge(opId) || await fields.tryAutoMerge(opId);
      if (merged) onMerged?.call();
      return merged;
    }

    final engine = SyncEngine(db: view, gateway: gateway, now: now, jitter: _jitter, autoMerge: autoMerge)..onProgress = onProgress;
    final push = await engine.syncOnce();
    // Mất mạng hoặc mất quyền thì dừng. Lỗi bất ngờ chỉ ở một bản ghi thì vẫn kéo thay đổi của người khác rồi mới báo lỗi (Q313),
    // như không gian cá nhân.
    if (push.stoppedOffline) throw push.error ?? const DocUnavailable();
    final stuck = push.error;
    if (stuck is DocPermissionDenied) throw stuck;
    await PullEngine(db: view, store: store, uid: uid, workspaceIdOverride: wid, isSyncExcluded: isSyncExcluded).pull();
    report.pulled.add(wid);
    if (stuck != null) throw stuck;
  }

  Future<bool> _confirmedLost(String wid) async {
    try {
      return await store.get('workspaces/$wid/members/$uid') == null;
    } on DocPermissionDenied {
      return true;
    } catch (_) {
      return false;
    }
  }
}
