import 'package:drift/drift.dart' show QueryExecutor;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/guards.dart' show sessionProvider;
import '../../core/state/prefs.dart';
import '../db/app_database.dart';
import '../db/open_database.dart';
import '../firebase/firebase_auth_repository.dart';
import '../migration/local_data_migrator.dart';
import '../migration/local_migration_store.dart';
import 'auth_providers.dart' show authRepositoryProvider;
import 'database_providers.dart';
import 'note_lock_providers.dart';
import 'sync_providers.dart' show syncEligibleProvider;

/// Cách mở DB `local` để đọc dữ liệu cũ; null khi không có tệp. Test ghi đè bằng DB trong bộ nhớ.
final localSourceOpenerProvider = Provider<Future<QueryExecutor?> Function()>((ref) => openExistingLocalDatabase);

/// Bộ chuyển dữ liệu DB `local` → DB tài khoản (MIGRATION-DESIGN lát M2). Null (không hỏi) khi: chưa đăng nhập THẬT bằng Firebase Auth, chưa đồng ý,
/// chạy dữ liệu giả/trong bộ nhớ, không có tệp `local`, hoặc chưa có kho cài đặt. Ghi chú đang khóa chỉ được sao dạng "chỉ ở máy này".
final localMigratorProvider = FutureProvider<LocalDataMigrator?>((ref) async {
  final session = ref.watch(sessionProvider);
  final real = ref.watch(authRepositoryProvider) is FirebaseAuthRepository;
  final uid = ref.watch(currentUserIdProvider);
  final prefs = ref.watch(sharedPreferencesProvider);
  if (!real || !session.signedIn || !session.consented || uid == 'local' || prefs == null) return null;
  if (!(ref.watch(useLocalDataProvider) && ref.watch(dbOnDiskProvider))) return null;
  final exec = await ref.read(localSourceOpenerProvider)();
  if (exec == null) return null;
  final source = AppDatabase(exec);
  ref.onDispose(source.close);
  return ref.read(localMigratorBuilderProvider)(source: source, uid: uid, store: PrefsLocalMigrationStore(prefs));
});

/// Dựng bộ chuyển dữ liệu: luôn đích là DB GỐC và outbox GỐC (không gian cá nhân), dù đang mở không gian chung (Q189); thay được trong test.
final localMigratorBuilderProvider = Provider<LocalDataMigrator Function({required AppDatabase source, required String uid, required LocalMigrationStore store})>((ref) {
  return ({required source, required uid, required store}) => LocalDataMigrator(
        source: source,
        target: ref.read(baseDatabaseProvider),
        uid: uid,
        outbox: ref.read(baseOutboxRecorderProvider),
        isLocked: (id) => ref.read(noteLockSettingsProvider).containsKey(id),
        store: store,
        pauseWhen: () => outboxBacklogFull(ref.read(baseDatabaseProvider), syncing: ref.read(syncEligibleProvider)),
      );
});
