import 'dart:async';
import '../../core/error/write_failure.dart';
import 'dart:math';
import 'dart:ui' show Locale;

import '../../core/router/guards.dart' show sessionProvider;
import '../../core/state/prefs.dart' show effectiveLocaleProvider, sharedPreferencesProvider;
import '../../l10n/app_localizations.dart';
import '../db/app_database.dart' show AppDatabase;
import '../db/database_file_name.dart' show encodeUidForKey;
import '../firebase/doc_store.dart';
import '../firebase/firebase_auth_repository.dart';
import '../firebase/firestore_remote_gateway.dart';
import '../firebase/plugin_doc_store.dart';
import '../profile/account_identity.dart';
import '../sync/pull_engine.dart';
import 'auth_providers.dart';
import 'note_lock_providers.dart';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/services.dart' show Clipboard, ClipboardData;
import '../errors/error_log.dart' show ErrorSource;
import 'error_providers.dart' show crashReporterProvider;
import 'package:flutter/widgets.dart' show AppLifecycleListener;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'attachments_providers.dart' show localFileRemoverProvider;
import '../../core/services/connectivity_service.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/ids.dart';
import '../db/outbox_op.dart';
import '../sync/conflict_resolver.dart';
import '../sync/field_conflict_resolver.dart';
import '../sync/note_merge.dart';
import '../sync/rejected_resolver.dart';
import '../sync/remote_gateway.dart';
import '../sync/sync_coordinator.dart';
import '../sync/workspace_hub.dart';
import 'workspace_guard_providers.dart';
import '../sync/sync_engine.dart';
import '../sync/timer_scheduler.dart';
import '../sync/unconfigured_gateway.dart';
import '../sync/sync_policy.dart';
import 'analytics_providers.dart';
import 'database_providers.dart';
import 'sync_settings_providers.dart';
import 'workspace_admin_providers.dart' show workspacesProvider;
import 'live_role.dart' show openRoleRefreshProvider;
import '../local/local_workspace_store.dart' show localWorkspaceId;

/// Loại mạng hiện tại (Wi-Fi / di động / không có).
/// Chưa biết thì coi là Wi-Fi (không chặn đồng bộ nhầm); sự kiện mạng luôn thắng kết quả kiểm tra ban đầu về muộn.
class NetworkKindNotifier extends Notifier<NetworkKind> {
  @override
  NetworkKind build() {
    final service = ref.watch(connectivityServiceProvider);
    var gotEvent = false;
    final sub = service.onKindChanged.listen((k) {
      gotEvent = true;
      state = k;
    });
    ref.onDispose(sub.cancel);
    service.kind().then((k) {
      if (!gotEvent && ref.mounted) state = k;
    }, onError: (Object _) {});
    return NetworkKind.wifi;
  }
}

final networkKindProvider = NotifierProvider<NetworkKindNotifier, NetworkKind>(NetworkKindNotifier.new);

/// Kho tài liệu Firestore thật khi Firebase đã khởi tạo (dev/staging); null khi chưa (cục bộ, bản giả, prod chưa có project). Test ghi đè bằng kho trong bộ nhớ.
final docStoreProvider = Provider<DocStore?>((ref) => ref.watch(firebaseReadyProvider) ? PluginDocStore() : null);

/// Lựa chọn "Đồng bộ lên tài khoản" của người dùng. Mặc định TẮT; `asked` ghi nhận đã hỏi MỘT lần sau lần đăng nhập thật đầu tiên.
class SyncOptIn {
  const SyncOptIn({this.enabled = false, this.asked = false});
  final bool enabled, asked;
}

/// Lựa chọn lưu THEO TỪNG TÀI KHOẢN (khóa kèm mã tài khoản đã mã hóa): người đăng nhập sau trên cùng máy không thừa hưởng lựa chọn của người trước
/// (không bị đồng bộ khi chưa từng được hỏi) và được hỏi riêng. Đổi tài khoản thì dựng lại.
class SyncOptInNotifier extends Notifier<SyncOptIn> {
  String get _enabledKey => 'pref.syncEnabled.${encodeUidForKey(_uid)}';
  String get _askedKey => 'pref.syncAsked.${encodeUidForKey(_uid)}';
  late String _uid;

  @override
  SyncOptIn build() {
    _uid = ref.watch(currentUserIdProvider);
    final p = ref.read(sharedPreferencesProvider);
    return SyncOptIn(enabled: p?.getBool(_enabledKey) ?? false, asked: p?.getBool(_askedKey) ?? false);
  }

  void enable() => _set(const SyncOptIn(enabled: true, asked: true));
  void disable() => _set(SyncOptIn(enabled: false, asked: state.asked));

  /// Đã hỏi (dù chọn gì): không hỏi lại. Không bật đồng bộ.
  void markAsked() => _set(SyncOptIn(enabled: state.enabled, asked: true));

  void _set(SyncOptIn s) {
    state = s;
    final p = ref.read(sharedPreferencesProvider);
    if (p == null) return;
    () async {
      try {
        await p.setBool(_enabledKey, s.enabled);
        await p.setBool(_askedKey, s.asked);
      } catch (_) {}
    }();
  }
}

final syncOptInProvider = NotifierProvider<SyncOptInNotifier, SyncOptIn>(SyncOptInNotifier.new);

/// Vì sao đồng bộ chưa chạy (hoặc [none] khi đủ điều kiện). Thứ tự kiểm: tài khoản thật → đã đồng ý → đã bật → có máy chủ.
enum SyncBlock { none, notRealAccount, noConsent, disabled, noServer }

/// Ba điều kiện bắt buộc (SYNC-DESIGN §4): (1) đăng nhập THẬT bằng Firebase Auth (không phải phiên cục bộ/bản giả), (2) đã đồng ý, (3) người dùng đã bật.
final syncBlockProvider = Provider<SyncBlock>((ref) {
  final session = ref.watch(sessionProvider);
  final real = ref.watch(authRepositoryProvider) is FirebaseAuthRepository;
  if (!real || !session.signedIn) return SyncBlock.notRealAccount;
  if (!session.consented) return SyncBlock.noConsent;
  if (!ref.watch(syncOptInProvider).enabled) return SyncBlock.disabled;
  if (ref.watch(docStoreProvider) == null) return SyncBlock.noServer;
  return SyncBlock.none;
});

final syncEligibleProvider = Provider<bool>((ref) {
  // Chưa mở được cơ sở dữ liệu thì không đồng bộ (Q325).
  final db = ref.watch(databaseStateProvider);
  return !db.checking && db.failure == null && ref.watch(syncBlockProvider) == SyncBlock.none;
});

/// Giữ bộ điều phối sống (và dựng lại ngay khi điều kiện đổi) CHỈ khi đủ điều kiện đồng bộ; chưa đủ thì không dựng gì, không hẹn giờ.
/// `BestNoteApp` theo dõi provider này.
final syncBootProvider = Provider<void>((ref) {
  if (ref.watch(syncEligibleProvider)) ref.watch(syncCoordinatorProvider);
});

/// Bản ghi nào bị loại khỏi đồng bộ (ghi chú đang khóa: khóa là chặn mở trên máy, không phải mã hóa, nên nội dung không rời máy).
final syncExcludedProvider = Provider<bool Function(String entity, String id)>((ref) {
  return (entity, id) => entity == 'note' && ref.read(noteLockSettingsProvider).containsKey(id);
});

/// Cổng tới máy chủ: Firestore (không gian cá nhân `p_<uid>`) khi đủ điều kiện, ngược lại cổng "chưa kết nối".
final remoteGatewayProvider = Provider<RemoteGateway>((ref) {
  final store = ref.watch(docStoreProvider);
  if (store == null || !ref.watch(syncEligibleProvider)) return UnconfiguredRemoteGateway();
  return FirestoreRemoteGateway(store: store, uid: ref.watch(currentUserIdProvider), isSyncExcluded: ref.read(syncExcludedProvider));
});

final syncSchedulerProvider = Provider<SyncScheduler>((ref) => TimerSyncScheduler());

/// Độ nhiễu của thời gian lùi (0..1); thay được trong test.
final syncJitterProvider = Provider<double Function()>((ref) {
  final rng = Random();
  return rng.nextDouble;
});

/// Tạo không gian cá nhân trên máy chủ (một lần; đã có thì không làm gì) trước lượt đồng bộ đầu tiên.
Future<void> _prepareWorkspace(Ref ref) async {
  final store = ref.read(docStoreProvider);
  if (store == null) return;
  final code = ref.read(effectiveLocaleProvider).languageCode;
  final l = lookupAppLocalizations(Locale(AppLocalizations.supportedLocales.any((x) => x.languageCode == code) ? code : 'vi'));
  await FirestoreRemoteGateway(store: store, uid: ref.read(currentUserIdProvider)).ensurePersonalWorkspace(l.wsDefaultName);
}

Future<void> _pullAll(Ref ref, AppDatabase db, Future<void> Function() onProgress) async {
  final store = ref.read(docStoreProvider);
  if (store == null) return;
  // Kéo lâu (máy mới, không gian lớn) thì danh sách đọc lại dần để dùng được phần đã về (Q362).
  Future<void> showMore() async => ref.read(localWriteTickProvider.notifier).bump();
  Future<void> pullMine() async {
    final mine = await PullEngine(db: db, store: store, uid: ref.read(currentUserIdProvider), isSyncExcluded: ref.read(syncExcludedProvider), onData: showMore).pull();
    if (mine.applied + mine.removed > 0) ref.read(localWriteTickProvider.notifier).bump(); // các danh sách đọc lại dữ liệu vừa kéo
  }

  // Đang mở một không gian chung thì kéo nó trước, rồi mới tới không gian cá nhân và các nơi khác (Q365).
  final open = ref.read(appDatabaseProvider).workspaceId;
  // Không gian chung (R3 lát A2): gửi/kéo từng không gian trong `users/{uid}/memberships`; lỗi từng không gian đã được cô lập trong hub.
  final r = await WorkspaceSyncHub(base: db, store: store, uid: ref.read(currentUserIdProvider), now: () => DateTime.now().toUtc(), isSyncExcluded: ref.read(syncExcludedProvider), removeFiles: ref.read(localFileRemoverProvider), beforePurge: (wid) => ref.read(lostWorkspaceIdsProvider.notifier).add(wid), onProgress: onProgress, onMerged: ref.read(localWriteTickProvider.notifier).bump, onData: showMore).syncAll(first: open, afterFirst: pullMine);
  if (r.purged.isNotEmpty || r.pulled.isNotEmpty) ref.read(localWriteTickProvider.notifier).bump();
  if (r.unsentLost > 0) ref.read(lostUnsentProvider.notifier).add(r.unsentLost);
  if (r.purged.isNotEmpty) await ref.read(workspaceLostHandlerProvider)(r.purged.toSet()); // đang mở nơi vừa mất quyền: về cá nhân có thông báo
  if (!r.purged.contains(open)) ref.read(openRoleRefreshProvider)(r.roles); // vai ở không gian đang mở có thể đã bị người khác đổi
  // Ném SAU khi phần đã tải được hiện ra: nơi khác và dữ liệu cá nhân không bị ảnh hưởng.
  if (r.afterFirstError case final e?) Error.throwWithStackTrace(e.error, e.stack);
  if (r.retryableError case final e?) throw SharedSyncFailed(e);
}

/// Bộ điều phối đồng bộ: nghe ghi cục bộ (qua `OutboxRecorder.onRecorded`), trạng thái mạng của app và vòng đời app.
/// Được tạo lười ở lần ghi đầu tiên hoặc khi một màn hình đọc trạng thái.
final Provider<SyncCoordinator> syncCoordinatorProvider = Provider<SyncCoordinator>((ref) {
  final db = ref.watch(baseDatabaseProvider); // luôn DB gốc: đổi không gian đang mở không dựng lại bộ điều phối (hub đồng bộ từng không gian bằng khung nhìn)
  DateTime now() => DateTime.now().toUtc();
  final lastSyncedKey = lastSyncedUidKey(ref.read(currentUserIdProvider));
  late final SyncCoordinator coordinator;
  final diskFull = OncePerStreak();
  coordinator = SyncCoordinator(
    engine: SyncEngine(db: db, gateway: ref.watch(remoteGatewayProvider), now: now, jitter: ref.watch(syncJitterProvider), autoMerge: (opId) async => await ref.read(baseConflictResolverProvider).tryAutoMerge(opId) || await ref.read(baseFieldConflictResolverProvider).tryAutoMerge(opId)),
    db: db,
    includeOtherWorkspaces: true,
    lastSyncedAt: DateTime.tryParse(ref.read(sharedPreferencesProvider)?.getString(lastSyncedKey) ?? ''),
    now: now,
    scheduler: ref.watch(syncSchedulerProvider),
    online: !ref.read(offlineProvider),
    eligible: () => ref.read(syncEligibleProvider),
    prepare: () => _prepareWorkspace(ref),
    pull: () => _pullAll(ref, db, coordinator.reportProgress),
    gate: () => decideSync(ref.read(syncSettingsProvider), ref.read(networkKindProvider), PayloadKind.text, now: now()),
    onFinished: (ok) {
      if (ok) diskFull.reset();
      if (ref.mounted) ref.read(analyticsSinkProvider).log('sync_finished', {'result': ok ? 'ok' : 'error'});
    },
    // Lỗi thật: nhật ký cục bộ (chỉ kiểu lỗi) và console (đầy đủ nhưng chỉ ở debug/profile, release không in vì có uid).
    onError: (e, st) {
      final line = syncErrorLogLine(e);
      if (line != null) debugPrint(line);
      if (ref.mounted && diskFull.allow(e)) ref.read(crashReporterProvider).record(ErrorSource.platform, e, st); // bộ điều phối cũ có thể báo lỗi sau khi provider đã bị hủy
    },
  );
  // Nhớ giờ đồng bộ xong gần nhất để lần mở app sau không báo "chưa từng đồng bộ".
  final remember = coordinator.changes.listen((s) {
    final at = s.lastSyncedAt;
    if (at != null) unawaited(ref.read(sharedPreferencesProvider)?.setString(lastSyncedKey, at.toIso8601String()).catchError((Object _) => false));
  });
  ref.onDispose(remember.cancel);
  ref.listen(offlineProvider, (_, offline) => coordinator.onConnectivity(!offline));
  // Chính sách hoặc loại mạng đổi: cho bộ điều phối cân lại; tạm dừng thì hẹn giờ chạy lại đúng lúc hết hạn.
  SyncTimer? pauseTimer;
  void schedulePause() {
    pauseTimer?.cancel();
    pauseTimer = null;
    final until = ref.read(syncSettingsProvider).pausedUntil;
    if (until != null && ref.read(syncSettingsProvider).isPaused(now())) {
      pauseTimer = ref.read(syncSchedulerProvider).schedule(until.difference(now()), coordinator.onPolicyChanged);
    }
  }
  schedulePause(); // đã tạm dừng từ trước khi bộ điều phối được tạo
  ref.listen(syncSettingsProvider, (_, _) {
    schedulePause();
    coordinator.onPolicyChanged();
  });
  ref.listen(networkKindProvider, (_, _) => coordinator.onPolicyChanged());
  final lifecycle = AppLifecycleListener(onResume: coordinator.onAppResumed);
  ref.onDispose(() {
    pauseTimer?.cancel();
    lifecycle.dispose();
    coordinator.dispose();
  });
  // Khởi động: đọc số đếm rồi đồng bộ phần còn tồn từ lần chạy trước.
  unawaited(coordinator.refresh().then((_) => coordinator.onAppResumed()));
  return coordinator;
});

/// Trạng thái đồng bộ cho các màn hình: giá trị hiện tại rồi mọi thay đổi.
final syncStatusProvider = StreamProvider<SyncStatus>((ref) async* {
  final coordinator = ref.watch(syncCoordinatorProvider);
  yield coordinator.status;
  yield* coordinator.changes;
});

/// Số thao tác đầu hàng đợi mà màn hình đọc và hiện (Q357).
const syncQueueShown = 200;

/// Các thao tác đang chờ gửi (theo thứ tự xếp hàng), đọc lại mỗi khi trạng thái đồng bộ đổi.
final syncQueueProvider = FutureProvider<List<OutboxOp>>((ref) async {
  ref.watch(syncStatusProvider);
  // Không đọc cả hàng: sau lượt nhập lớn có hàng chục nghìn thao tác, mà provider này đọc lại sau mỗi đợt đẩy.
  return ref.watch(baseDatabaseProvider).outbox.pendingShown(syncQueueShown); // mọi không gian
});

/// Số thao tác sự kiện đang chờ gửi (số thật trên cả hàng, không phải số dòng màn hình đọc).
final syncPendingEventsProvider = FutureProvider<int>((ref) async {
  ref.watch(syncStatusProvider);
  ref.watch(localWriteTickProvider);
  return ref.watch(baseDatabaseProvider).outbox.pendingEventCount();
});

/// Mã thao tác theo trạng thái của mọi không gian, nơi đang mở xếp trước (danh sách khớp số đếm).
Future<List<String>> _opIdsEverywhere(Ref ref, OutboxStatus status) async {
  final active = ref.watch(appDatabaseProvider).workspaceId;
  final all = await ref.watch(baseDatabaseProvider).outbox.byStatusEverywhere(status);
  return [for (final r in all.where((r) => r.workspaceId == active)) r.op.opId, for (final r in all.where((r) => r.workspaceId != active)) r.op.opId];
}

/// Mở chi tiết một thao tác: nếu nó thuộc không gian khác không gian đang mở thì chuyển sang đúng không gian trước (về cá nhân nếu là của cá nhân).
final syncOpOpenerProvider = Provider<Future<void> Function(String opId)>((ref) => (opId) async {
      final base = ref.read(baseDatabaseProvider);
      final wid = await base.outbox.workspaceOfOp(opId);
      if (wid == null || wid == ref.read(appDatabaseProvider).workspaceId) return;
      try {
        await ref.read(workspacesProvider.notifier).switchTo(wid == base.workspaceId ? localWorkspaceId : wid); // switchTo đổi cả vai
      } catch (_) {} // nơi đã bị gỡ/không còn: giữ nguyên, trang chi tiết sẽ báo không còn
    });

/// "Đồng bộ ngay" / "Thử lại" / "Kiểm tra lại"; thay được trong test.
final syncNowActionProvider = Provider<Future<void> Function()>((ref) => () async {
      await ref.read(syncCoordinatorProvider).syncNow();
    });

/// Bộ gộp xung đột gắn DB GỐC cho bộ máy đồng bộ gốc (tự gộp thao tác của không gian cá nhân dù đang mở không gian chung).
final Provider<ConflictResolver> baseConflictResolverProvider = Provider<ConflictResolver>(
  (ref) => ConflictResolver(ref.watch(baseDatabaseProvider), recorder: ref.watch(baseOutboxRecorderProvider), now: () => DateTime.now().toUtc()),
);

final Provider<FieldConflictResolver> baseFieldConflictResolverProvider = Provider<FieldConflictResolver>(
  (ref) => FieldConflictResolver(ref.watch(baseDatabaseProvider), recorder: ref.watch(baseOutboxRecorderProvider), now: () => DateTime.now().toUtc()),
);

final Provider<ConflictResolver> conflictResolverProvider = Provider<ConflictResolver>(
  (ref) => ConflictResolver(ref.watch(appDatabaseProvider), recorder: ref.watch(outboxRecorderProvider), now: () => DateTime.now().toUtc()),
);

/// Tự gộp xung đột sự kiện/việc theo từng trường (xem `FieldConflictResolver`).
final Provider<FieldConflictResolver> fieldConflictResolverProvider = Provider<FieldConflictResolver>(
  (ref) => FieldConflictResolver(ref.watch(appDatabaseProvider), recorder: ref.watch(outboxRecorderProvider), now: () => DateTime.now().toUtc()),
);

/// Xung đột ghi chú đã dựng sẵn để gộp; null khi thao tác không còn là xung đột (đã xử lý ở nơi khác) hoặc không gộp được.
final noteConflictProvider = FutureProvider.autoDispose.family<NoteConflict?, String>((ref, opId) => ref.watch(conflictResolverProvider).load(opId));

/// Lưu bản gộp theo lựa chọn của người dùng rồi làm mới số đếm đồng bộ; thay được trong test.
final resolveConflictProvider = Provider<Future<void> Function(String opId, Map<String, MergeChoice> choices, MergeChoice title)>(
  (ref) => (opId, choices, title) async {
    await ref.read(conflictResolverProvider).resolve(opId, choices: choices, title: title);
    await ref.read(syncCoordinatorProvider).refresh();
  },
);

/// Mã các thao tác đang xung đột (theo thứ tự xếp hàng), đọc lại khi trạng thái đồng bộ đổi.
final conflictOpIdsProvider = FutureProvider<List<String>>((ref) async {
  ref.watch(syncStatusProvider);
  return _opIdsEverywhere(ref, OutboxStatus.conflict);
});

final rejectedResolverProvider = Provider<RejectedResolver>(
  (ref) => RejectedResolver(ref.watch(appDatabaseProvider), recorder: ref.watch(outboxRecorderProvider), now: () => DateTime.now().toUtc(), newId: newUuid, removeFiles: ref.read(localFileRemoverProvider), personal: ref.watch(baseDatabaseProvider), personalRecorder: ref.watch(baseOutboxRecorderProvider)),
);

/// Thay đổi bị từ chối đã dựng sẵn để hiển thị; null khi không còn bị từ chối (đã xử lý).
final rejectedChangeProvider = FutureProvider.autoDispose.family<RejectedChange?, String>((ref, opId) => ref.watch(rejectedResolverProvider).load(opId));

/// Mã các thao tác bị từ chối (theo thứ tự xếp hàng), đọc lại khi trạng thái đồng bộ đổi.
final rejectedOpIdsProvider = FutureProvider<List<String>>((ref) async {
  ref.watch(syncStatusProvider);
  return _opIdsEverywhere(ref, OutboxStatus.rejected);
});

/// Số thao tác bị từ chối ở các không gian khác không gian đang mở.
final sharedRejectedCountProvider = FutureProvider<int>((ref) async {
  ref.watch(syncStatusProvider);
  return ref.watch(baseDatabaseProvider).outbox.countRejectedElsewhere();
});

/// Số xung đột ở các không gian khác không gian cá nhân (bộ điều phối chỉ đếm của cá nhân).
final sharedConflictCountProvider = FutureProvider<int>((ref) async {
  ref.watch(syncStatusProvider);
  return ref.watch(baseDatabaseProvider).outbox.countElsewhere(OutboxStatus.conflict);
});

/// Các hành động của màn "Thay đổi bị từ chối"; thay được trong test. Sau mỗi hành động số đếm đồng bộ được làm mới.
class RejectedActions {
  const RejectedActions({required this.keepAsNewNote, required this.discard, required this.copy, this.keepAsPersonalNote = _none, this.retry = _nothing});
  final Future<String?> Function(String opId) keepAsNewNote, keepAsPersonalNote;
  static Future<String?> _none(String _) async => null;
  static Future<void> _nothing(String _) async {}
  final Future<void> Function(String opId) retry;
  final Future<void> Function(String opId) discard;
  final Future<void> Function(String opId) copy;
}

final rejectedActionsProvider = Provider<RejectedActions>((ref) {
  final resolver = ref.watch(rejectedResolverProvider);
  Future<void> refresh() => ref.read(syncCoordinatorProvider).refresh();
  return RejectedActions(
    keepAsNewNote: (id) async {
      final newId = await resolver.keepAsNewNote(id);
      await refresh();
      return newId;
    },
    keepAsPersonalNote: (id) async {
      final newId = await resolver.keepAsPersonalNote(id);
      await refresh();
      return newId;
    },
    discard: (id) async {
      await resolver.discard(id);
      await refresh();
    },
    retry: (id) async {
      await resolver.retry(id);
      await refresh();
      // Không chờ: lúc mạng chậm màn không đứng; bị từ chối nữa thì mục hiện lại ở trung tâm đồng bộ.
      unawaited(ref.read(syncCoordinatorProvider).syncNow());
    },
    copy: (id) async {
      final text = await resolver.copyText(id);
      if (text != null) await Clipboard.setData(ClipboardData(text: text));
    },
  );
});

/// Thay đổi của ghi chú [noteId] bị máy chủ từ chối (vd. quyền bị hạ lúc ngoại tuyến); null khi không có.
final noteRejectedProvider = FutureProvider.autoDispose.family<RejectedChange?, String>((ref, noteId) async {
  ref.watch(syncStatusProvider);
  final ops = await ref.watch(appDatabaseProvider).outbox.byStatus(OutboxStatus.rejected);
  final op = ops.where((o) => o.entity == 'note' && o.entityId == noteId).firstOrNull;
  return op == null ? null : ref.watch(rejectedResolverProvider).load(op.opId);
});
