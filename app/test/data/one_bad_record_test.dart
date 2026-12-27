import 'dart:convert';

import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/core/utils/inline_spans.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/export/ics.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/import/calendar_import.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/reminders/reminder_coordinator.dart';
import 'package:best_note/data/sync/note_merge.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q328: một bản ghi khác thường trong máy không được làm cả lịch / cả danh sách không mở được.
const hanoi = 'Asia/Ho_Chi_Minh', unknown = 'Mars/Olympus';
final _now = DateTime.utc(2026, 11, 1);

CalendarEvent _event(int i) => CalendarEvent.timed(id: 'e$i', title: 'Thường $i', startUtc: DateTime.utc(2026, 11, 2, i % 20), endUtc: DateTime.utc(2026, 11, 2, i % 20, 30), tz: hanoi, reminders: const [10]);

void main() {
  late AppDatabase db;
  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<void> seedEvents() async {
    for (var i = 0; i < 20; i++) {
      await db.events.upsert(_event(i));
    }
  }

  /// Ghi thẳng vào SQLite một dòng như bản app khác (hoặc dữ liệu hỏng) để lại.
  Future<void> corrupt(String table, String id, Map<String, Object?> set) => db.customStatement(
      'UPDATE $table SET ${set.keys.map((k) => '$k = ?').join(', ')} WHERE id = ?', [...set.values, id]);

  Future<List<CalendarEvent>> calendar() async => (await DriftCalendarRepository(db, timeZone: () => hanoi).load(DateTime(2026, 11, 2))).events;

  group('sự kiện', () {
    final cases = <String, Map<String, Object?>>{
      'múi giờ máy này chưa có': {'tz': unknown},
      'người dự không phải JSON': {'attendees': '{hỏng'},
      'người dự sai kiểu': {'attendees': '{"a":1}'},
      'lời nhắc hỏng': {'reminders': '["x", 5]'},
      'ngày loại trừ hỏng': {'exdates': 'hôm qua,2026-11-09T00:00:00Z'},
      'quy tắc lặp lạ': {'rrule': 'FREQ=HOURLY;BYHOUR=3'},
      'thiếu giờ bắt đầu': {'start_utc': null},
      'thiếu múi giờ': {'tz': null},
    };
    for (final c in cases.entries) {
      test('${c.key}: 20 sự kiện thường vẫn hiện, nhắc và xuất được', () async {
        await seedEvents();
        await db.events.upsert(_event(20).copyWith(title: 'Lạ'));
        await corrupt('events', 'e20', c.value);
        final events = await calendar();
        expect(events.where((e) => e.title.startsWith('Thường')), hasLength(20));
        final index = EventIndex.build((await DriftCalendarRepository(db, timeZone: () => hanoi).load(DateTime(2026, 11, 2))), hanoi);
        expect(index, isNotNull);
        final reminders = planAllReminders(events, const [], now: _now, viewerTz: hanoi, limit: 100);
        expect(reminders.where((r) => r.title.startsWith('Thường')), hasLength(20));
        final all = await db.events.all();
        expect(eventsToIcs(all, now: _now), contains('SUMMARY:Thường 19'));
        expect(exportJson(WorkspaceExport(workspaceName: 'w', exportedAt: _now, events: all)), contains('Thường 19'));
      });
    }

    test('múi giờ lạ: giữ nguyên tên khi đọc và lưu lại, xuất .ics theo UTC chứ không gắn TZID bịa giờ', () async {
      await db.events.upsert(_event(1));
      await corrupt('events', 'e1', {'tz': unknown});
      final e = (await db.events.byId('e1'))!;
      expect(e.tz, unknown);
      expect(wallTime(e.startUtc!, unknown), DateTime(2026, 11, 2, 1));
      final ics = eventsToIcs([e], now: _now);
      expect(ics, contains('DTSTART:20261102T010000Z'));
      expect(ics, isNot(contains('TZID=$unknown')));
      expect(cleanEvent(e, colors: 6)!.tz, 'UTC', reason: 'nhập tệp vẫn không nhận múi giờ lạ');
    });

    test('quy tắc lặp lạ: sửa hay xóa "lần này và về sau" không ném', () async {
      final e = CalendarEvent.timed(id: 'r', title: 'Lặp', startUtc: DateTime.utc(2026, 11, 2, 1), endUtc: DateTime.utc(2026, 11, 2, 2), tz: hanoi, rrule: 'FREQ=HOURLY');
      final at = DateTime.utc(2026, 11, 9, 1);
      expect(applyScopedEdit(e, at, e.copyWith(title: 'Mới'), EditScope.thisAndFollowing, newId: () => 'n').upserts.single.title, 'Mới');
      expect(applyScopedDelete(e, at, EditScope.thisAndFollowing).deletes, ['r']);
    });

    test('bản kéo về có trường sai kiểu không làm đổ việc kéo', () {
      final e = eventFromPayload({'id': 'x', 'title': 't', 'startUtc': '2026-11-02T01:00:00Z', 'endUtc': '2026-11-02T02:00:00Z', 'tz': hanoi, 'exdates': 'x', 'attendees': 5, 'reminders': {'a': 1}, 'rrule': 7}, revision: 1);
      expect(e.exdates, isEmpty);
      expect(e.attendees, isEmpty);
      expect(e.reminders, isEmpty);
      expect(e.rrule, isNull);
    });
  });

  test('việc thiếu múi giờ hoặc thiếu hạn: 20 việc kia vẫn hiện', () async {
    final repo = DriftTasksRepository(db, timeZone: () => hanoi);
    for (var i = 0; i < 22; i++) {
      await db.tasks.upsert(DayTask.timed(id: 't$i', title: 'Việc $i', dueUtc: DateTime.utc(2026, 11, 2, i % 20), tz: hanoi));
    }
    await corrupt('tasks', 't20', {'tz': null});
    await corrupt('tasks', 't21', {'due_utc': null, 'due_date': null});
    expect((await db.tasks.all()).length, greaterThanOrEqualTo(21));
    final data = await repo.load(today: DateTime(2026, 11, 2), from: DateTime(2026, 11, 1), to: DateTime(2026, 11, 30));
    expect(data.tasks.length, greaterThanOrEqualTo(20));
  });

  group('khối do bản app mới hơn ghi', () {
    const raw = {'id': 'moi', 'kind': 'drawing', 'text': 'Sơ đồ', 'strokes': [1, 2, 3]};
    final payload = <String, Object?>{'id': 'n', 'title': 'Ghi chú', 'folderId': '', 'blocks': [{'id': 'a', 'kind': 'paragraph', 'text': 'thường', 'done': false}, raw]};

    DriftNoteDocumentsRepository repo() {
      var i = 0;
      return DriftNoteDocumentsRepository(db, now: () => _now, actorId: () => 'me', newId: () => 'id${i++}');
    }

    test('kéo về, lưu vào máy, mở, sửa khối khác rồi lưu: khối lạ còn nguyên mọi trường', () async {
      final r = repo();
      final created = await r.create(documentFromPayload(payload, revision: 0));
      final opened = await r.load(created.id);
      expect(opened.blocks.last.text, 'Sơ đồ');
      final saved = await r.save(opened.copyWith(blocks: [opened.blocks.first.copyWith(text: 'đã sửa'), opened.blocks.last]));
      final again = await r.load(saved.id);
      final sent = (documentPayload(again)['blocks']! as List).last as Map;
      expect(jsonDecode(jsonEncode(sent)), raw);
    });

    test('cập nhật app xong đã biết kiểu khối: khối lưu từ trước thành khối thường, sửa được', () async {
      final r = repo();
      final created = await r.create(const NoteDocument(id: 'n', title: 't', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'x')]));
      // Bản app cũ chưa biết kiểu này đã cất nguyên JSON.
      await db.customStatement('UPDATE note_blocks SET kind = -1, body = ? WHERE block_id = ?', ['{"id":"a","kind":"table","cells":[["1","2"]],"header":false}', 'a']);
      final b = (await r.load(created.id)).blocks.single;
      expect((b.isForeign, b.kind, b.headerRow), (false, DocBlockKind.table, false));
      expect(b.cells, [['1', '2']]);
    });

    test('dòng chỉ số kiểu lạ giữ cả màu tô và định dạng khi lưu', () async {
      final r = repo();
      final created = await r.create(const NoteDocument(id: 'n', title: 't', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'nội dung', highlight: 2, spans: [StyleSpan(0, 3, styleBold)])]));
      await db.customStatement('UPDATE note_blocks SET kind = 42 WHERE block_id = ?', ['a']);
      Future<List<Object?>> row() async => (await db.customSelect('SELECT kind, body, highlight, spans FROM note_blocks').getSingle()).data.values.toList();
      final before = await row();
      await r.save((await r.load(created.id)).copyWith(title: 'mới'));
      expect(await row(), before);
    });

    test('dòng trong máy mang chỉ số kiểu lạ: mở rồi lưu không đổi chỉ số và chữ', () async {
      final r = repo();
      final created = await r.create(const NoteDocument(id: 'n', title: 't', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'nội dung')]));
      await db.customStatement('UPDATE note_blocks SET kind = 42 WHERE block_id = ?', ['a']);
      final opened = await r.load(created.id);
      await r.save(opened.copyWith(title: 'mới'));
      final row = (await db.customSelect('SELECT kind, body FROM note_blocks').get()).single;
      expect((row.read<int>('kind'), row.read<String>('body')), (42, 'nội dung'));
    });
  });

  test('mẫu, thành viên và bình luận lưu tạm có một dòng hỏng: các dòng kia vẫn đọc được', () async {
    await db.customStatement("INSERT INTO templates (workspace_id, id, name, blocks_json, position) VALUES (?, 'tot', 'Tốt', ?, 0)", [db.workspaceId, '[{"k":1,"t":"chữ"}]']);
    await db.customStatement("INSERT INTO templates (workspace_id, id, name, blocks_json, position) VALUES (?, 'la', 'Lạ', ?, 1)", [db.workspaceId, '[{"k":99,"t":"khối mới"}]']);
    await db.customStatement("INSERT INTO templates (workspace_id, id, name, blocks_json, position) VALUES (?, 'hong', 'Hỏng', '{', 2)", [db.workspaceId]);
    final templates = await db.templates.all();
    expect([for (final t in templates) t.name], containsAll(['Tốt', 'Lạ']));
    expect(templates.firstWhere((t) => t.id == 'la').blocks.single.text, 'khối mới');
    await db.comments.replace('n', {'c1': {'body': 'hay'}});
    await db.customStatement("INSERT INTO comment_cache (workspace_id, note_id, comment_id, data) VALUES (?, 'n', 'c2', '{hỏng')", [db.workspaceId]);
    expect((await db.comments.load('n')).keys, ['c1']);
  });
}
