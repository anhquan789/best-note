import 'dart:async';

import 'package:drift/drift.dart' show QueryExecutor;
import 'package:drift/native.dart';
import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/misc.dart' show Override;

import '../../core/env/app_env.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/guards.dart' show sessionProvider;
import '../../core/utils/ids.dart';
import '../db/app_database.dart';
import '../db/db_health.dart';
import '../sync/outbox_recorder.dart';
import 'auth_providers.dart' show authRepositoryProvider;
import 'reminder_providers.dart' show releaseModeProvider;
import 'cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'sync_providers.dart';
import 'workspace_admin_providers.dart' show currentWorkspaceIdProvider;
import '../db/open_database.dart';
import '../firebase/firestore_remote_gateway.dart' show isPersonalWorkspaceId, personalWorkspaceId;

/// Bật repository thật cục bộ (Drift + outbox + đồng bộ). Mặc định TẮT (test dùng bản giả); `bootstrap` bật theo [realDataFor].
/// Test ghi đè để chạy nhánh thật trên DB trong bộ nhớ.
final useLocalDataProvider = Provider<bool>((_) => false);

/// DB cục bộ lưu trên đĩa (true) hay trong bộ nhớ (false). Mặc định false; `bootstrap` đặt cùng giá trị với [useLocalDataProvider].
final dbOnDiskProvider = Provider<bool>((_) => false);

/// Dùng dữ liệu thật khi: bản release (luôn), hoặc flavor dev/staging ở debug/profile (chủ dự án thử đồng bộ thật trên iOS Simulator, nơi không chạy được release).
/// Bản giả chỉ khi cờ rõ ràng `--dart-define=FAKE_DATA=true` (dev/staging) hoặc prod ở debug (giữ nguyên hành vi cũ). Release không bao giờ giả.
bool realDataFor(AppEnv env, {bool release = kReleaseMode, bool fakeData = const bool.fromEnvironment('FAKE_DATA')}) => release || (!fakeData && !env.isProd);

/// Ghi đè của `bootstrap` cho chế độ dữ liệu của [env].
List<Override> dataModeOverrides(AppEnv env, {bool release = kReleaseMode, bool fakeData = const bool.fromEnvironment('FAKE_DATA')}) {
  final real = realDataFor(env, release: release, fakeData: fakeData);
  // `releaseModeProvider` true: các cổng chưa có bản thật (hộp thư, bình luận, phiên bản, chia sẻ...) báo "chưa khả dụng" như bản release, không còn dữ liệu mẫu.
  return [useLocalDataProvider.overrideWithValue(real), dbOnDiskProvider.overrideWithValue(real), releaseModeProvider.overrideWithValue(real)];
}

/// Người dùng hiện tại (ghi vào `deletedBy`, tác giả): `uid` của Firebase Auth khi đã đăng nhập, ngược lại 'local' (phiên cục bộ).
/// Dựng lại mỗi khi trạng thái đăng nhập đổi.  DB cục bộ tách theo giá trị này (`appDatabaseProvider`).
final currentUserIdProvider = Provider<String>((ref) {
  ref.watch(sessionProvider.select((s) => s.signedIn));
  final id = ref.watch(authRepositoryProvider).currentUser?.id;
  return id == null || id.isEmpty ? 'local' : id;
});

/// Cách mở DB cho một người dùng (`uid`, hoặc 'local' khi chưa đăng nhập). Release mở tệp SQLite riêng của người đó trong thư mục
/// dữ liệu app; debug/test dùng bộ nhớ. Tách ra để test kiểm việc mở theo người dùng mà không chạm đĩa.
final appDatabaseOpenerProvider = Provider<QueryExecutor Function(String uid)>((ref) {
  final onDisk = ref.watch(useLocalDataProvider) && ref.watch(dbOnDiskProvider);
  return (String uid) => onDisk ? openAppDatabase(uid) : NativeDatabase.memory();
});

/// DB cục bộ dùng chung cho mọi repository thật, **riêng cho từng người dùng** (SYNC-DESIGN lát 0): đổi tài khoản trên cùng máy thì
/// mở DB khác (mọi repository dựng lại theo) và đóng DB cũ, nên người sau không thấy dữ liệu của người trước. Đóng khi provider bị hủy.
///
/// Đây là DB GỐC (không gian cá nhân `p_<uid>`): đồng bộ, chuyển dữ liệu `local`, xóa không gian dùng nó. Màn nội dung dùng [appDatabaseProvider].
final baseDatabaseProvider = Provider<AppDatabase>((ref) {
  final uid = ref.watch(currentUserIdProvider);
  final db = AppDatabase(ref.watch(appDatabaseOpenerProvider)(uid), workspaceId: personalWorkspaceId(uid));
  ref.onDispose(() => unawaited(db.close().catchError((Object _) {}))); // tệp chưa mở được thì đóng cũng ném
  return db;
});

typedef DatabaseState = ({bool checking, DbFailure? failure});

/// Cơ sở dữ liệu trên máy đã mở được chưa (Q325). Chỉ kiểm khi dùng tệp thật; DB trong bộ nhớ coi như luôn được.
class DatabaseStateNotifier extends Notifier<DatabaseState> {
  @override
  DatabaseState build() {
    if (!(ref.watch(useLocalDataProvider) && ref.watch(dbOnDiskProvider))) return (checking: false, failure: null);
    final db = ref.watch(baseDatabaseProvider);
    unawaited(checkDatabase(db).then((failure) {
      // Đổi tài khoản hoặc thử lại trong lúc kiểm: kết quả của tệp cũ bỏ đi.
      if (ref.mounted && identical(ref.read(baseDatabaseProvider), db)) state = (checking: false, failure: failure);
    }));
    return (checking: true, failure: null);
  }

  /// Đóng và mở lại tệp (không xóa, không ghi đè).
  void retry() => ref.invalidate(baseDatabaseProvider);
}

final databaseStateProvider = NotifierProvider<DatabaseStateNotifier, DatabaseState>(DatabaseStateNotifier.new);

/// DB của KHÔNG GIAN ĐANG MỞ cho mọi màn nội dung (ghi chú, thư mục, thẻ, mẫu, lịch, việc, tìm kiếm, thùng rác) và outbox (Q189).
/// Không gian cá nhân (`p_<uid>`, `local-ws`) hoặc chưa chạy quản trị trên máy chủ thì là chính DB gốc; không gian chung `w…` là
/// khung nhìn trên cùng kết nối ([AppDatabase.view]), nên đổi không gian dựng lại repository nhưng không mở thêm tệp.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final base = ref.watch(baseDatabaseProvider);
  final wid = ref.watch(currentWorkspaceIdProvider);
  final personal = ref.watch(cloudAdminUidProvider) == null || isPersonalWorkspaceId(wid) || wid == base.workspaceId;
  return personal ? base : AppDatabase.view(base, wid);
});

/// Tăng mỗi lần có ghi vào DB cục bộ (qua outbox). Danh sách ghi chú đọc lại khi số này đổi, nên ghi chú vừa tạo/sửa/xóa ở màn khác
/// hiện ngay khi quay về danh sách (danh sách nằm sẵn bên dưới màn tạo nên không tự dựng lại).
class LocalWriteTick extends Notifier<int> {
  @override
  int build() => 0;
  void bump() => state++;
}

final localWriteTickProvider = NotifierProvider<LocalWriteTick, int>(LocalWriteTick.new);

/// Xếp thao tác ghi vào outbox (cùng giao dịch với bản ghi) cho các repository Drift ở release; mã thao tác là UUID máy khách.
/// Ghi vào outbox của KHÔNG GIAN ĐANG MỞ; ghi ở không gian chung thì báo bộ điều phối đẩy ngay qua hub (Q189).
final Provider<OutboxRecorder> outboxRecorderProvider = Provider<OutboxRecorder>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return _recorderFor(ref, db, shared: db.workspaceId != ref.watch(baseDatabaseProvider).workspaceId);
});

/// Như [outboxRecorderProvider] nhưng LUÔN ghi vào DB gốc (không gian cá nhân): chuyển dữ liệu `local`, hồ sơ tài khoản (Q189).
final Provider<OutboxRecorder> baseOutboxRecorderProvider = Provider<OutboxRecorder>((ref) => _recorderFor(ref, ref.watch(baseDatabaseProvider), shared: false));

OutboxRecorder _recorderFor(Ref ref, AppDatabase db, {required bool shared}) => OutboxRecorder(db, now: () => DateTime.now().toUtc(), newOpId: newUuid,
    // Chạy ở zone gốc: `onRecorded` được gọi BÊN TRONG giao dịch của Drift; việc của bộ điều phối (truy vấn, hẹn giờ) phải ở ngoài zone giao dịch.
    onRecorded: () => Zone.root.run(() {
      ref.read(localWriteTickProvider.notifier).bump();
      ref.read(syncCoordinatorProvider).onLocalWrite(shared: shared);
    }));

/// Chạy [body] (nhiều lần ghi qua các kho cục bộ) trong MỘT giao dịch: đứt hoặc lỗi ở lần ghi sau thì lần trước không ở lại (Q327).
/// Các provider mà [body] dùng phải đã được dựng và nạp xong trước đó. Bản giả thì chạy thẳng.
Future<T> inLocalTransaction<T>(Ref ref, Future<T> Function() body) => ref.read(useLocalDataProvider) ? ref.read(appDatabaseProvider).transaction(body) : body();
