import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/state/today.dart';
import 'package:best_note/core/widgets/trash_auto_purge.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/providers/trash_purge_providers.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Q264: ghi chú cá nhân quá 30 ngày trong thùng rác tự xóa hẳn; xóa không hoàn tác nên có nhiều chốt an toàn.
final _now = DateTime.utc(2026, 12, 26, 9);
const _lastKey = 'pref.trashPurge.last';

class _Env {
  _Env(this.db, this.c, this.prefs);
  final AppDatabase db;
  final ProviderContainer c;
  final SharedPreferences prefs;
  DateTime now = _now;

  Future<void> note(String id, {Duration? age, AppDatabase? into}) async {
    final target = into ?? db;
    final at = age == null ? null : _now.subtract(age);
    await target.notes.insert(NoteRecord(doc: NoteDocument(id: id, title: id, revision: 1, blocks: const []), updatedAt: _now, authorId: 'u1', colorIndex: 0, deletedAt: at, deletedBy: at == null ? '' : 'u1'));
    await target.comments.put(id, 'c-$id', {'body': 'b', 'at': _now});
  }

  Future<bool> has(String id, {AppDatabase? into}) async => await (into ?? db).notes.byId(id) != null;
  Future<int> run() => c.read(trashAutoPurgeProvider)();
}

/// [lastSeen] = lần mở trước (mặc định một ngày trước, đồng hồ bình thường); null = chưa có lần nào.
Future<_Env> _boot({Duration? lastSeen = const Duration(days: 1), SyncBlock block = SyncBlock.none}) async {
  SharedPreferences.setMockInitialValues({if (lastSeen != null) _lastKey: _now.subtract(lastSeen).toIso8601String()});
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
  addTearDown(db.close);
  late _Env env;
  var op = 0;
  final c = ProviderContainer(overrides: [
    useLocalDataProvider.overrideWithValue(true),
    sharedPreferencesProvider.overrideWithValue(prefs),
    clockProvider.overrideWithValue(() => env.now),
    syncBlockProvider.overrideWithValue(block),
    baseDatabaseProvider.overrideWithValue(db),
    baseOutboxRecorderProvider.overrideWith((ref) => OutboxRecorder(db, now: () => _now, newOpId: () => 'op-${++op}')),
  ]);
  addTearDown(c.dispose);
  return env = _Env(db, c, prefs);
}

const _d30 = Duration(days: 30);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('đúng mốc 30 ngày thì xóa; còn thiếu một giây thì giữ; ghi chú đang dùng giữ nguyên', () async {
    final e = await _boot();
    await e.note('old', age: const Duration(days: 45));
    await e.note('edge', age: _d30);
    await e.note('young', age: _d30 - const Duration(seconds: 1));
    await e.note('live');
    expect(await e.run(), 2);
    expect([for (final id in ['old', 'edge', 'young', 'live']) await e.has(id)], [false, false, true, true]);
  });

  test('đi qua đường xóa hẳn của thùng rác: gỡ bình luận và xếp thao tác xóa vào outbox', () async {
    final e = await _boot();
    await e.note('old', age: _d30);
    await e.run();
    expect(await e.db.comments.load('old'), isEmpty);
    final ops = await e.db.outbox.byStatus(OutboxStatus.pending);
    expect([for (final o in ops) (o.entity, o.entityId, o.kind)], contains(('note', 'old', OutboxKind.delete)));
  });

  test('đang chờ gửi, xung đột hoặc bị từ chối thì giữ lại', () async {
    final e = await _boot();
    for (final id in ['pending', 'conflict', 'rejected', 'clean']) {
      await e.note(id, age: _d30);
    }
    for (final (i, id) in ['pending', 'conflict', 'rejected'].indexed) {
      await e.db.outbox.enqueue(OutboxOp(opId: 'x$i', entity: 'note', entityId: id, kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: _now));
    }
    await e.db.outbox.markConflict('x1', remotePayload: '{}');
    await e.db.outbox.markRejected('x2', reason: 'denied');
    expect(await e.run(), 1);
    expect([for (final id in ['pending', 'conflict', 'rejected', 'clean']) await e.has(id)], [true, true, true, false]);
  });

  test('không bao giờ đồng bộ (khách, chưa đồng ý, không có máy chủ): thao tác chờ không giữ ghi chú lại mãi; đang tạm tắt thì giữ', () async {
    for (final (block, kept) in [(SyncBlock.notRealAccount, false), (SyncBlock.noConsent, false), (SyncBlock.noServer, false), (SyncBlock.disabled, true)]) {
      final e = await _boot(block: block);
      await e.note('n', age: _d30);
      await e.db.outbox.enqueue(OutboxOp(opId: 'x', entity: 'note', entityId: 'n', kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: _now));
      await e.run();
      expect(await e.has('n'), kept, reason: '$block');
    }
  });

  test('vừa khôi phục thì không xóa', () async {
    final e = await _boot();
    await e.note('n', age: const Duration(days: 40));
    await e.db.notes.restore('n');
    expect(await e.run(), 0);
    expect(await e.has('n'), true);
  });

  test('không gian chung: app không tự xóa', () async {
    final e = await _boot();
    final shared = AppDatabase.view(e.db, 'w1');
    await e.note('s', age: const Duration(days: 60), into: shared);
    expect(await e.run(), 0);
    expect(await e.has('s', into: shared), true);
  });

  test('một ghi chú lỗi không chặn ghi chú khác', () async {
    final e = await _boot();
    await e.note('bad', age: _d30);
    await e.note('good', age: _d30);
    await e.db.customStatement("CREATE TRIGGER t BEFORE DELETE ON notes WHEN old.id = 'bad' BEGIN SELECT RAISE(ABORT, 'x'); END");
    expect(await e.run(), 1);
    expect([await e.has('bad'), await e.has('good')], [true, false]);
  });

  group('đồng hồ máy', () {
    for (final (name, last) in [('chưa có lần mở trước', null), ('nhảy tới hơn 3 ngày', const Duration(days: 400)), ('lùi lại', const Duration(hours: -5))]) {
      test('$name: bỏ qua lần này và trong 24 giờ, sau đó mới xóa', () async {
        final e = await _boot(lastSeen: last);
        await e.note('n', age: const Duration(days: 60));
        expect(await e.run(), 0);
        e.now = _now.add(const Duration(hours: 23));
        expect(await e.run(), 0);
        expect(await e.has('n'), true);
        e.now = _now.add(const Duration(hours: 25));
        expect(await e.run(), 1);
      });
    }

    test('mở thưa (hai tuần một lần) vẫn được dọn ở lần mở sau', () async {
      final e = await _boot(lastSeen: const Duration(days: 14));
      await e.note('n', age: const Duration(days: 60));
      expect(await e.run(), 0);
      e.now = _now.add(const Duration(days: 14));
      expect(await e.run(), 1);
    });

    test('đồng hồ bị chỉnh tới rồi chỉnh lại: không xóa', () async {
      final e = await _boot();
      await e.note('n', age: const Duration(days: 1));
      e.now = _now.add(const Duration(days: 365));
      expect(await e.run(), 0);
      e.now = _now.add(const Duration(minutes: 5));
      expect(await e.run(), 0);
      expect(await e.has('n'), true);
    });
  });

  testWidgets('chạy khi mở app và khi sang ngày mới', (tester) async {
    var runs = 0;
    var now = _now;
    final c = ProviderContainer(overrides: [clockProvider.overrideWithValue(() => now), trashAutoPurgeProvider.overrideWithValue(() async => ++runs)]);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const TrashAutoPurge(child: SizedBox())));
    await tester.pump();
    expect(runs, 1);
    now = _now.add(const Duration(days: 1));
    c.read(dayProvider.notifier).refresh();
    await tester.pump();
    await tester.pump();
    expect(runs, 2);
    await tester.pumpWidget(const SizedBox());
    c.dispose();
  });
}
