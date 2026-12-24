import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

import 'db_helper.dart';

/// Q175: mọi DAO chỉ thấy và chỉ ghi vào không gian đang chọn (`AppDatabase.workspaceId`); hai không gian trên cùng một tệp DB không lẫn nhau.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late sql.Database raw;
  setUp(() => raw = sql.sqlite3.openInMemory());
  tearDown(() => raw.dispose());

  AppDatabase open(String ws) => AppDatabase(NativeDatabase.opened(raw, closeUnderlyingOnClose: false), workspaceId: ws);

  Future<void> fill(AppDatabase db, String p) async {
    await db.folders.insert(folder('${p}f', name: 'Thư mục $p'));
    await db.tags.insert(tag('${p}t', 'thẻ'));
    await db.notes.insert(note('${p}n', title: 'Ghi chú $p', folderId: '${p}f', tagIds: ['${p}t']));
    await db.templates.insert(NoteTemplate(id: '${p}tp', name: 'Mẫu $p', description: '', icon: '', colorIndex: 0, createdBy: '', custom: true, blocks: const []));
    await db.events.upsert(CalendarEvent.timed(id: '${p}e', title: 'Sự kiện $p', startUtc: t0, endUtc: t0.add(const Duration(hours: 1)), tz: 'UTC'));
    await db.tasks.upsert(DayTask.dated(id: '${p}k', title: 'Việc $p', dueDate: DateTime.utc(2026, 10, 21)));
    await db.outbox.enqueue(OutboxOp(opId: '${p}op', entity: 'note', entityId: '${p}n', kind: OutboxKind.create, payload: '{}', baseRevision: 0, createdAt: t0));
    await db.syncCursors.set('notes', DocCursor(t0, '${p}n'));
    await db.syncDeferred.add('notes', '${p}x');
  }

  test('DB mặc định dùng p_local', () {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    expect(db.workspaceId, 'p_local');
  });

  test('hai không gian trên một tệp: mỗi bên chỉ thấy dữ liệu của mình ở mọi DAO', () async {
    final a = open('p_a');
    await fill(a, 'a');
    await a.close();
    final b = open('w_b');
    await fill(b, 'b');
    addTearDown(b.close);

    expect((await b.notes.listActive()).map((n) => n.doc.id), ['bn']);
    expect(await b.notes.byId('an'), isNull);
    expect((await b.folders.all()).map((f) => f.id), ['bf']);
    expect((await b.tags.all()).map((t) => t.id), ['bt']);
    expect((await b.templates.all()).map((t) => t.id), ['btp']);
    expect((await b.events.all()).map((e) => e.id), ['be']);
    expect(await b.events.byId('ae'), isNull);
    expect((await b.tasks.all()).map((t) => t.id), ['bk']);
    expect(await b.tasks.byId('ak'), isNull);
    expect((await b.outbox.byStatus(OutboxStatus.pending)).map((o) => o.opId), ['bop']);
    expect((await b.outbox.ready(t0.add(const Duration(days: 1)))).map((o) => o.opId), ['bop']);
    expect((await b.outbox.counts()).pending, 1);
    expect(await b.outbox.hasOps('note', 'an'), isFalse);
    expect((await b.syncCursors.get('notes'))!.docId, 'bn');
    expect(await b.syncDeferred.all('notes'), ['bx']);
    expect((await b.folders.all()).single.count, 1, reason: 'đếm ghi chú theo thư mục chỉ trong không gian này');
    expect((await b.tags.all()).single.count, 1);
  });

  test('ghi/xóa/sửa theo id không chạm vào không gian khác', () async {
    final a = open('p_a');
    await fill(a, 'a');
    await a.close();
    final b = open('w_b');
    addTearDown(b.close);
    await b.notes.setPinned('an', true);
    await b.notes.softDelete('an', by: 'u', at: t0);
    expect(await b.notes.purge('an'), 0);
    expect(await b.folders.delete('af'), 0);
    expect(await b.tags.delete('at'), 0);
    expect(await b.templates.delete('atp'), 0);
    expect(await b.events.delete('ae'), 0);
    expect(await b.tasks.delete('ak'), 0);
    await b.outbox.removeForEntity('note', 'an');
    await b.syncCursors.clear();
    await b.syncDeferred.clear();
    final a2 = open('p_a');
    addTearDown(a2.close);
    final n = (await a2.notes.byId('an'))!;
    expect(n.pinned, isFalse);
    expect(n.deletedAt, isNull);
    expect(await a2.folders.all(), hasLength(1));
    expect(await a2.tags.all(), hasLength(1));
    expect(await a2.templates.all(), hasLength(1));
    expect(await a2.events.all(), hasLength(1));
    expect(await a2.tasks.all(), hasLength(1));
    expect((await a2.outbox.counts()).pending, 1);
    expect(await a2.syncCursors.get('notes'), isNotNull);
    expect(await a2.syncDeferred.all('notes'), ['ax']);
  });

  test('mọi hàng ghi ra mang workspace_id của không gian đang chọn', () async {
    final db = open('w_z');
    addTearDown(db.close);
    await fill(db, 'z');
    for (final t in ['folders', 'tags', 'notes', 'templates', 'events', 'tasks', 'outbox', 'sync_cursors', 'sync_deferred']) {
      final rows = await db.raw('SELECT workspace_id AS w FROM $t');
      expect(rows, isNotEmpty, reason: t);
      expect(rows.every((r) => r['w'] == 'w_z'), isTrue, reason: t);
    }
  });

  test('thẻ trùng tên ở hai không gian khác nhau được phép, trong cùng không gian thì không', () async {
    final a = open('p_a');
    await a.tags.insert(tag('t1', 'gấp'));
    await a.close();
    final b = open('w_b');
    addTearDown(b.close);
    await b.tags.insert(tag('t2', 'gấp'));
    expect(() => b.tags.insert(tag('t3', 'gấp')), throwsA(anything));
  });

  test('upsert ghi chú không "chuyển" ghi chú sang không gian khác và upsert cùng id ở không gian lạ không ghi đè', () async {
    final a = open('p_a');
    await a.notes.insert(note('n1', title: 'Của A'));
    await a.close();
    final b = open('w_b');
    addTearDown(b.close);
    expect(() => b.notes.upsert(note('n1', title: 'Của B')), throwsA(anything), reason: 'id là khóa chính toàn DB; không âm thầm ghi đè dữ liệu không gian khác');
    final a2 = open('p_a');
    addTearDown(a2.close);
    expect((await a2.notes.byId('n1'))!.doc.title, 'Của A');
  });
}
