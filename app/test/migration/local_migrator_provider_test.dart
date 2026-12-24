import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/local_migration_providers.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:drift/drift.dart' show QueryExecutor, driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Q179: khi nào `localMigratorProvider` dựng bộ chuyển (đăng nhập thật + đồng ý + dữ liệu thật + có DB local) và khi nào null.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<ProviderContainer> make({bool real = true, bool signedIn = true, bool consent = true, bool onDisk = true, bool hasLocal = true, QueryExecutor? exec}) async {
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final gw = FakeFirebaseAuthGateway();
    final repo = FirebaseAuthRepository(gw);
    if (real) await repo.signUpWithEmail('lan@example.com', 'mat-khau-bi-mat');
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      if (real) authRepositoryProvider.overrideWithValue(repo),
      useLocalDataProvider.overrideWithValue(onDisk),
      dbOnDiskProvider.overrideWithValue(onDisk),
      localSourceOpenerProvider.overrideWithValue(() async => hasLocal ? (exec ?? NativeDatabase.memory()) : null),
    ]);
    addTearDown(c.dispose);
    if (signedIn) c.read(sessionProvider.notifier).signIn();
    if (consent) c.read(sessionProvider.notifier).consent();
    return c;
  }

  test('đủ điều kiện: dựng bộ chuyển; ghi chú khóa theo cài đặt khóa của máy', () async {
    final c = await make();
    c.read(noteLockSettingsProvider.notifier).set('n1', const NoteLockSettings(enabled: true));
    final m = await c.read(localMigratorProvider.future);
    expect(m, isNotNull);
    expect(m!.isLocked('n1'), true);
    expect(m.isLocked('n2'), false);
    expect(await m.shouldPrompt(), false, reason: 'local rỗng');
  });

  for (final e in {
    'chưa đăng nhập': () => make(signedIn: false),
    'chưa đồng ý': () => make(consent: false),
    'không phải tài khoản Firebase thật': () => make(real: false),
    'dữ liệu không ở đĩa (giả/bộ nhớ)': () => make(onDisk: false),
    'không có tệp DB local': () => make(hasLocal: false),
  }.entries) {
    test('null (không hỏi) khi ${e.key}', () async {
      final c = await e.value();
      expect(await c.read(localMigratorProvider.future), isNull);
    });
  }

  test('local có dữ liệu: bộ chuyển hỏi', () async {
    final exec = NativeDatabase.memory();
    final src = AppDatabase(exec);
    await src.tasks.upsert(DayTask.dated(id: 'k1', title: 'Việc', dueDate: DateTime.utc(2026, 5, 2), assigneeId: 'local', revision: 1));
    final c = await make(exec: exec);
    expect(await (await c.read(localMigratorProvider.future))!.shouldPrompt(), true);
  });
}
