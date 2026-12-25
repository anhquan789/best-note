import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'db_helper.dart';

/// Review Q181: mã bản ghi là khóa chính TOÀN DB, mã từ máy chủ do thành viên khác ghi. Trùng mã với bản ghi của KHÔNG GIAN KHÁC phải bị từ chối
/// (không chuyển, không ghi đè) bằng `WorkspaceIdCollision` (một `Exception`, để lượt kéo bỏ qua đúng tài liệu đó và con trỏ vẫn đi tiếp).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late sql.Database raw;
  setUp(() => raw = sql.sqlite3.openInMemory());
  tearDown(() => raw.close());
  AppDatabase open(String ws) => AppDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false), workspaceId: ws);

  test('việc trùng mã với việc của không gian khác: ném WorkspaceIdCollision, việc gốc không bị chuyển hay sửa', () async {
    final mine = open('p_u1');
    final shared = open('w1');
    await mine.tasks.upsert(DayTask.dated(id: 'k1', title: 'Cá nhân', dueDate: DateTime.utc(2026, 10, 21)));
    await expectLater(shared.tasks.upsert(DayTask.dated(id: 'k1', title: 'Của nhóm', dueDate: DateTime.utc(2026, 10, 22))), throwsA(isA<WorkspaceIdCollision>()));
    expect((await mine.tasks.byId('k1'))!.title, 'Cá nhân');
    expect(await shared.tasks.byId('k1'), isNull);
    await mine.tasks.upsert(DayTask.dated(id: 'k1', title: 'Cá nhân 2', dueDate: DateTime.utc(2026, 10, 21)));
    expect((await mine.tasks.byId('k1'))!.title, 'Cá nhân 2', reason: 'cùng không gian vẫn ghi đè bình thường');
  });

  test('sự kiện trùng mã với sự kiện của không gian khác: ném WorkspaceIdCollision, sự kiện gốc không bị ghi đè', () async {
    final mine = open('p_u1');
    final shared = open('w1');
    final t = DateTime.utc(2026, 10, 21, 9);
    await mine.events.upsert(CalendarEvent.timed(id: 'e1', title: 'Cá nhân', startUtc: t, endUtc: t.add(const Duration(hours: 1)), tz: 'UTC'));
    await expectLater(shared.events.upsert(CalendarEvent.timed(id: 'e1', title: 'Của nhóm', startUtc: t, endUtc: t.add(const Duration(hours: 1)), tz: 'UTC')), throwsA(isA<WorkspaceIdCollision>()));
    expect((await mine.events.byId('e1'))!.title, 'Cá nhân');
    expect(await shared.events.byId('e1'), isNull);
  });

  test('ghi chú trùng mã: cũng là WorkspaceIdCollision (Exception), không còn StateError', () async {
    final mine = open('p_u1');
    final shared = open('w1');
    await mine.notes.insert(note('n1', title: 'Cá nhân'));
    await expectLater(shared.notes.upsert(note('n1', title: 'Của nhóm')), throwsA(isA<WorkspaceIdCollision>()));
    expect((await mine.notes.byId('n1'))!.doc.title, 'Cá nhân');
    expect(const WorkspaceIdCollision('note', 'n1'), isA<Exception>());
  });

  test('kéo về: tài liệu trùng mã bị bỏ qua đúng một cái, các tài liệu còn lại vẫn áp dụng và con trỏ đi tiếp (không kẹt)', () async {
    final mine = open('p_u1');
    final shared = open('w1');
    await mine.tasks.upsert(DayTask.dated(id: 'k1', title: 'Cá nhân', dueDate: DateTime.utc(2026, 10, 21)));
    final store = InMemoryDocStore(now: () => DateTime.utc(2026, 11));
    Map<String, Object?> task(String title) => {
          'title': title, 'done': false, 'dueDate': '2026-10-22', 'revision': 1, 'lastBumps': 1, 'opIds': ['o'], 'updatedAt': DateTime.utc(2026, 11), 'updatedBy': 'u2', 'purged': false,
        };
    await store.commit([DocWrite.set('workspaces/w1/tasks/k1', task('Trùng mã'), merge: false), DocWrite.set('workspaces/w1/tasks/k2', task('Việc thường'), merge: false)]);
    final r = await PullEngine(db: shared, store: store, uid: 'u1', workspaceIdOverride: 'w1').pull();
    expect(r.skipped, greaterThanOrEqualTo(1));
    expect((await shared.tasks.byId('k2'))!.title, 'Việc thường');
    expect(await shared.tasks.byId('k1'), isNull);
    expect((await mine.tasks.byId('k1'))!.title, 'Cá nhân');
    final again = await PullEngine(db: shared, store: store, uid: 'u1', workspaceIdOverride: 'w1').pull();
    expect(again.applied, 0, reason: 'con trỏ đã đi qua cả hai tài liệu');
  });

  test('mất quyền không gian chung không xóa việc cá nhân trùng mã', () async {
    final mine = open('p_u1');
    final shared = open('w1');
    await mine.tasks.upsert(DayTask.dated(id: 'k1', title: 'Cá nhân', dueDate: DateTime.utc(2026, 10, 21)));
    await shared.tasks.upsert(DayTask.dated(id: 'k9', title: 'Nhóm', dueDate: DateTime.utc(2026, 10, 21)));
    await mine.purgeWorkspace('w1');
    expect((await mine.tasks.byId('k1'))!.title, 'Cá nhân');
    expect(await shared.tasks.byId('k9'), isNull);
  });
}
