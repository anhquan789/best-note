import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_app_lock_service.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/trash_purge_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/security/app_lock.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:best_note/data/sync/sync_policy.dart';
import 'package:best_note/data/workspace/cloud_workspace_repositories.dart' show SharedWorkspaceCreator;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/wait_until.dart';
import '../data/db/db_helper.dart';
import '../data/sync/sync_coordinator_test.dart' show FakeScheduler;

/// Q321: đồng hồ máy sai vài giờ tới vài năm rồi được chỉnh lại: không kẹt, không bỏ sót, không xóa hẳn ghi chú còn hạn.
final _t = DateTime.utc(2026, 12, 27, 8);
const _year = Duration(days: 365), _day = Duration(days: 1);

/// Kho "máy chủ": máy chủ tự kiểm hạn hoàn tác theo giờ của nó.
class _ServerRepo extends FakeWorkspaceAdminRepository implements SharedWorkspaceCreator {
  _ServerRepo() : super(now: () => _t);
  @override
  Future<String> create(String name) => throw UnimplementedError();
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('hẹn gửi lại đặt lúc giờ máy sai: chỉnh giờ xong thì gửi được ngay; hẹn bình thường vẫn chờ', () async {
    for (final wrong in [_day, _year]) {
      final db = memoryDb();
      addTearDown(db.close);
      await db.outbox.enqueue(OutboxOp(opId: 'x', entity: 'note', entityId: 'n', kind: OutboxKind.update, payload: '{}', baseRevision: 0, createdAt: _t));
      await db.outbox.markFailed('x', error: 'e', retryAt: _t.add(wrong));
      expect([for (final o in await db.outbox.ready(_t)) o.opId], ['x'], reason: '$wrong');
      await db.outbox.markFailed('x', error: 'e', retryAt: _t.add(const Duration(minutes: 10)));
      expect(await db.outbox.ready(_t), isEmpty);
    }
  });

  test('tạm dừng một giờ đặt lúc giờ máy chạy nhanh không thành dừng cả ngày hay cả năm', () {
    for (final wrong in [const Duration(hours: 3), _day, _year]) {
      expect(SyncSettings(pausedUntil: _t.add(wrong)).isPaused(_t), isFalse, reason: '$wrong');
    }
    expect(SyncSettings(pausedUntil: _t.add(const Duration(hours: 1))).isPaused(_t), isTrue);
  });

  test('giờ máy bị chỉnh lùi trong lúc app đang mở: vẫn kéo thay đổi của người khác', () async {
    for (final back in [_day, _year]) {
      final db = memoryDb();
      addTearDown(db.close);
      var now = _t, pulls = 0;
      final sched = FakeScheduler();
      final coord = SyncCoordinator(engine: SyncEngine(db: db, gateway: FakeRemoteGateway(), now: () => now, jitter: () => 1), db: db, now: () => now, scheduler: sched, online: true, pull: () async => pulls++);
      addTearDown(coord.dispose);
      await coord.syncNow();
      expect(pulls, 1);
      now = _t.subtract(back);
      coord.onLocalWrite();
      await sched.fire();
      await settleFor(const Duration(milliseconds: 20));
      await waitUntil(() => pulls >= 2);
      expect(pulls, 2, reason: '$back');
    }
  });

  test('khóa app: thời gian chờ sau nhiều lần sai không thành một năm khi giờ bị chỉnh lùi', () async {
    var now = _t;
    final svc = FakeAppLockService()..results = List.filled(5, AuthOutcome.failed, growable: true);
    final c = AppLockController(service: svc, now: () => now, enabled: true, timeout: LockTimeout.immediately);
    for (var i = 0; i < 5; i++) {
      await c.unlock();
    }
    now = _t.subtract(_year);
    expect(await c.unlock(), UnlockResult.tooManyAttempts);
    now = now.add(const Duration(minutes: 16));
    expect(await c.unlock(), UnlockResult.success);
  });

  test('khóa ghi chú: như khóa app', () async {
    var now = _t;
    const s = NoteLockSettings(enabled: true);
    final svc = FakeAppLockService()..results = List.filled(3, AuthOutcome.failed, growable: true);
    final c = NoteLockSession(service: svc, now: () => now);
    for (var i = 0; i < 3; i++) {
      await c.unlock('n', s);
    }
    now = _t.subtract(_year);
    expect(await c.unlock('n', s), UnlockResult.tooManyAttempts);
    now = now.add(const Duration(seconds: 31));
    expect(await c.unlock('n', s), UnlockResult.success);
  });

  group('tự xóa thùng rác', () {
    late DateTime now;
    late AppDatabase db;
    late ProviderContainer c;

    setUp(() async {
      now = _t;
      SharedPreferences.setMockInitialValues({'pref.trashPurge.last': _t.subtract(_day).toIso8601String()});
      final prefs = await SharedPreferences.getInstance();
      db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
      c = ProviderContainer(overrides: [
        useLocalDataProvider.overrideWithValue(true),
        sharedPreferencesProvider.overrideWithValue(prefs),
        clockProvider.overrideWithValue(() => now),
        syncBlockProvider.overrideWithValue(SyncBlock.disabled),
        baseDatabaseProvider.overrideWithValue(db),
        baseOutboxRecorderProvider.overrideWith((ref) => OutboxRecorder(db, now: () => now, newOpId: () => 'op')),
      ]);
    });
    tearDown(() async {
      c.dispose();
      await db.close();
    });

    Future<void> trashed(DateTime at) => db.notes.insert(NoteRecord(doc: const NoteDocument(id: 'n', title: 'n', revision: 1, blocks: []), updatedAt: at, authorId: 'u1', colorIndex: 0, deletedAt: at, deletedBy: 'u1'));
    Future<void> openAt(DateTime at) async {
      now = at;
      await c.read(trashAutoPurgeProvider)();
    }

    Future<bool> kept() async => await db.notes.byId('n') != null;

    test('giờ nhảy tới một năm và ở đó nhiều ngày: ghi chú vừa bỏ vào thùng rác vẫn còn; chỉnh lại cũng còn', () async {
      await trashed(_t.subtract(_day));
      await openAt(_t);
      for (final after in [Duration.zero, const Duration(hours: 25), const Duration(hours: 50)]) {
        await openAt(_t.add(_year + after));
        expect(await kept(), isTrue, reason: '$after');
      }
      await openAt(_t.add(_day));
      expect(await kept(), isTrue);
    });

    test('ghi chú đã nằm trong thùng rác 10 ngày (còn hạn 20 ngày): giờ nhảy tới một năm và ở đó vài ngày cũng chưa bị xóa hẳn', () async {
      await trashed(_t);
      for (var d = 0; d <= 10; d++) {
        await openAt(_t.add(_day * d));
      }
      for (final after in [Duration.zero, const Duration(hours: 25), const Duration(hours: 50)]) {
        await openAt(_t.add(_day * 10 + _year + after));
        expect(await kept(), isTrue, reason: '$after');
      }
    });

    test('mở mỗi ngày thì vẫn xóa đúng hạn 30 ngày', () async {
      await trashed(_t);
      for (var d = 0; d < 30; d++) {
        await openAt(_t.add(_day * d));
      }
      expect(await kept(), isTrue);
      await openAt(_t.add(_day * 30));
      expect(await kept(), isFalse);
    });

    test('mở mỗi tuần: quá hạn vẫn được dọn, chỉ muộn hơn', () async {
      await trashed(_t);
      for (var w = 0; w <= 10; w++) {
        await openAt(_t.add(_day * (7 * w)));
      }
      expect(await kept(), isFalse);
    });

    test('bỏ lại vào thùng rác sau khi khôi phục thì tính lại từ đầu', () async {
      await trashed(_t);
      for (var d = 0; d < 8; d++) {
        await openAt(_t.add(_day * d));
      }
      await db.notes.restore('n');
      await db.notes.softDelete('n', by: 'u1', at: _t.add(_day * 8));
      await openAt(_t.add(_day * 8));
      await openAt(_t.add(_year));
      await openAt(_t.add(_year + const Duration(hours: 25)));
      expect(await kept(), isTrue);
    });
  });

  test('giờ máy chạy nhanh không tự từ chối hoàn tác xóa không gian khi máy chủ còn cho', () async {
    final repo = _ServerRepo();
    var now = _t;
    final c = ProviderContainer(overrides: [
      currentRoleProvider.overrideWith(_Owner.new),
      releaseModeProvider.overrideWithValue(false),
      clockProvider.overrideWithValue(() => now),
      meIdProvider.overrideWithValue(FakeMembersRepository.meId),
      membersRepositoryProvider.overrideWithValue(FakeMembersRepository(FakeMembersScenario.normal)),
      workspaceAdminRepositoryProvider.overrideWithValue(repo),
    ]);
    addTearDown(c.dispose);
    c.listen(workspacesProvider, (_, _) {});
    await c.read(workspacesProvider.future);
    final n = c.read(workspacesProvider.notifier);
    await n.switchTo('w1');
    await n.requestDelete('Studio Hoa Mai');
    now = _t.add(_year);
    await n.undoDelete();
    expect(c.read(workspacesProvider).requireValue.firstWhere((w) => w.id == 'w1').pendingDeletion, isFalse);
  });
}
