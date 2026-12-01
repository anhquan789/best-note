import 'dart:convert';

import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/folder.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';

final exportedAt = DateTime.utc(2026, 11, 20, 8);

DocBlock b(String id, String text, {DocBlockKind kind = DocBlockKind.paragraph, bool done = false}) => DocBlock(id: id, kind: kind, text: text, done: done);

WorkspaceExport sample() => WorkspaceExport(
      workspaceName: 'Studio Hoa Mai 🌸',
      exportedAt: exportedAt,
      folders: const [Folder(id: 'f1', name: 'Họp hằng tuần', count: 0, colorIndex: 2)],
      tags: const [Tag(id: 't1', name: 'kế-hoạch', colorIndex: 3, count: 0), Tag(id: 't2', name: '設計', colorIndex: 1, count: 0)],
      notes: [
        NoteRecord(
          doc: NoteDocument(id: 'n1', title: 'Họp kế hoạch quý 4', folderId: 'f1', revision: 7, blocks: [b('a', 'Mục tiêu', kind: DocBlockKind.heading), b('b', '田中さん\nxuống dòng'), b('c', 'Chốt phạm vi', kind: DocBlockKind.task, done: true)]),
          updatedAt: DateTime.utc(2026, 11, 19, 3, 30),
          pinned: true,
          colorIndex: 4,
          authorId: 'u1',
          tagIds: ['t1', 't2'],
        ),
        NoteRecord(doc: NoteDocument(id: 'n2', title: 'Đã xóa', revision: 2, blocks: [b('a', 'x')]), updatedAt: DateTime.utc(2026, 11, 1), authorId: 'u2', deletedAt: DateTime.utc(2026, 11, 10), deletedBy: 'u3'),
      ],
      events: [
        CalendarEvent.timed(id: 'e1', title: 'Họp; có, dấu', startUtc: DateTime.utc(2026, 11, 21, 2), endUtc: DateTime.utc(2026, 11, 21, 3), tz: 'Asia/Tokyo', colorIndex: 5, noteId: 'n1', revision: 3, rrule: 'FREQ=WEEKLY;BYDAY=SA', exdates: [DateTime.utc(2026, 11, 28, 2)]),
        CalendarEvent.allDay(id: 'e2', title: 'Hội thảo', startDate: DateTime.utc(2026, 11, 30), endDate: DateTime.utc(2026, 12, 2), colorIndex: 1, revision: 1),
      ],
      tasks: [
        DayTask.dated(id: 'k1', title: 'Gửi báo giá', dueDate: DateTime.utc(2026, 11, 22), revision: 2),
        DayTask.timed(id: 'k2', title: '議事録', dueUtc: DateTime.utc(2026, 11, 21, 9), tz: 'Asia/Ho_Chi_Minh', done: true, revision: 5),
      ],
      templates: [
        NoteTemplate(id: 'm1', name: 'Họp 1-1', description: 'Mẫu của team.', icon: 'star', colorIndex: 3, custom: true, createdBy: 'Quân', blocks: const [TemplateBlock(TemplateBlockKind.heading, 'Mục tiêu'), TemplateBlock(TemplateBlockKind.task, 'Chốt')]),
      ],
    );

void expectSame(WorkspaceExport a, WorkspaceExport z) {
  expect((z.workspaceName, z.exportedAt), (a.workspaceName, a.exportedAt));
  expect([for (final f in z.folders) (f.id, f.name, f.colorIndex)], [for (final f in a.folders) (f.id, f.name, f.colorIndex)]);
  expect([for (final t in z.tags) (t.id, t.name, t.colorIndex)], [for (final t in a.tags) (t.id, t.name, t.colorIndex)]);
  expect(z.notes.length, a.notes.length);
  for (var i = 0; i < a.notes.length; i++) {
    final x = a.notes[i], y = z.notes[i];
    expect((y.doc.id, y.doc.title, y.doc.folderId, y.doc.revision), (x.doc.id, x.doc.title, x.doc.folderId, x.doc.revision));
    expect([for (final k in y.doc.blocks) (k.id, k.kind, k.text, k.done)], [for (final k in x.doc.blocks) (k.id, k.kind, k.text, k.done)]);
    expect((y.updatedAt, y.pinned, y.colorIndex, y.authorId, y.deletedAt, y.deletedBy), (x.updatedAt, x.pinned, x.colorIndex, x.authorId, x.deletedAt, x.deletedBy));
    expect(y.tagIds, x.tagIds);
  }
  expect(z.events.length, a.events.length);
  for (var i = 0; i < a.events.length; i++) {
    final x = a.events[i], y = z.events[i];
    expect((y.id, y.title, y.allDay, y.colorIndex, y.noteId, y.revision, y.rrule), (x.id, x.title, x.allDay, x.colorIndex, x.noteId, x.revision, x.rrule));
    expect((y.startUtc, y.endUtc, y.tz, y.startDate, y.endDate), (x.startUtc, x.endUtc, x.tz, x.startDate, x.endDate));
    expect(y.exdates, x.exdates);
  }
  expect(z.tasks.length, a.tasks.length);
  for (var i = 0; i < a.tasks.length; i++) {
    final x = a.tasks[i], y = z.tasks[i];
    expect((y.id, y.title, y.done, y.revision, y.dueDate, y.dueUtc, y.tz), (x.id, x.title, x.done, x.revision, x.dueDate, x.dueUtc, x.tz));
  }
  expect([for (final t in z.templates) (t.id, t.name, t.description, t.icon, t.colorIndex, t.createdBy, [for (final k in t.blocks) (k.kind, k.text)].toString())], [for (final t in a.templates) (t.id, t.name, t.description, t.icon, t.colorIndex, t.createdBy, [for (final k in t.blocks) (k.kind, k.text)].toString())]);
}

void main() {
  group('khứ hồi', () {
    test('toàn bộ dữ liệu: ghi chú (khối, thẻ, ghim, màu, thùng rác), thư mục, thẻ, sự kiện (lặp, ngoại lệ, cả ngày), việc (có giờ/chỉ ngày), mẫu', () {
      final a = sample();
      expectSame(a, importJson(exportJson(a)));
    });

    test('không gian rỗng khứ hồi đúng', () {
      final a = WorkspaceExport(workspaceName: '', exportedAt: exportedAt);
      final z = importJson(exportJson(a));
      for (final l in [z.notes, z.events, z.tasks, z.folders, z.tags, z.templates]) {
        expect(l, isEmpty);
      }
    });

    test('xuất hai lần cho cùng một chuỗi (ổn định, dùng được để so sánh/sao lưu tăng dần)', () {
      expect(exportJson(sample()), exportJson(sample()));
    });
  });

  group('định dạng', () {
    test('có "format", "version" = 1, thời điểm xuất và tên không gian; là JSON hợp lệ UTF-8 giữ nguyên tiếng Việt/Nhật (không thoát \\u)', () {
      final s = exportJson(sample());
      final m = jsonDecode(s) as Map<String, dynamic>;
      expect((m['format'], m['version'], m['exportedAt']), ('best-note-export', 1, '2026-11-20T08:00:00.000Z'));
      expect((m['workspace'] as Map)['name'], 'Studio Hoa Mai 🌸');
      expect(s, contains('設計'));
      expect(s, isNot(contains(r'\u')));
    });

    test('KHÔNG chứa thông tin thành viên (email, vai trò, tên người) — chỉ dữ liệu nội dung', () {
      final s = exportJson(sample());
      expect(s, isNot(contains('email')));
      expect(jsonDecode(s) as Map<String, dynamic>, isNot(contains('members')));
    });

    test('số đếm (count) của thư mục/thẻ không được xuất (là dữ liệu suy ra)', () {
      final folders = (jsonDecode(exportJson(sample())) as Map<String, dynamic>)['folders'] as List;
      expect((folders.single as Map), isNot(contains('count')));
    });

    test('tệp mẫu đóng băng v1: định dạng không đổi âm thầm (đọc được đúng nội dung)', () {
      const frozen = '''
{"format":"best-note-export","version":1,"exportedAt":"2026-11-20T08:00:00.000Z","workspace":{"name":"W"},
 "folders":[{"id":"f1","name":"Họp","colorIndex":2}],
 "tags":[{"id":"t1","name":"kế-hoạch","colorIndex":3}],
 "notes":[{"id":"n1","title":"Ghi chú","folderId":"f1","revision":4,"blocks":[{"id":"a","kind":"task","text":"việc","done":true}],"updatedAt":"2026-11-19T03:30:00.000Z","pinned":true,"colorIndex":1,"authorId":"u1","tagIds":["t1"],"deletedAt":null,"deletedBy":""}],
 "events":[{"id":"e1","title":"Họp","colorIndex":0,"noteId":"","revision":1,"allDay":false,"startUtc":"2026-11-21T02:00:00.000Z","endUtc":"2026-11-21T03:00:00.000Z","tz":"Asia/Tokyo","rrule":"FREQ=DAILY","exdates":[]}],
 "tasks":[{"id":"k1","title":"Việc","done":false,"revision":2,"dueDate":"2026-11-22"}],
 "templates":[]}''';
      final z = importJson(frozen);
      expect((z.workspaceName, z.folders.single.name, z.tags.single.name), ('W', 'Họp', 'kế-hoạch'));
      final n = z.notes.single;
      expect((n.doc.title, n.doc.revision, n.pinned, n.tagIds.single, n.doc.blocks.single.done), ('Ghi chú', 4, true, 't1', true));
      expect((z.events.single.tz, z.events.single.rrule), ('Asia/Tokyo', 'FREQ=DAILY'));
      expect(z.tasks.single.dueDate, DateTime.utc(2026, 11, 22));
    });
  });

  group('lỗi và tương thích', () {
    test('không phải JSON, không phải đối tượng, sai "format": ném ExportFormatException có thông báo dễ hiểu', () {
      for (final bad in ['không phải json', '[1,2]', '{"format":"khac","version":1}', '{}']) {
        expect(() => importJson(bad), throwsA(isA<ExportFormatException>()), reason: bad);
      }
    });

    test('phiên bản mới hơn app: từ chối và nói rõ (không đoán)', () {
      expect(() => importJson('{"format":"best-note-export","version":2,"exportedAt":"2026-11-20T08:00:00.000Z","workspace":{"name":"W"}}'), throwsA(isA<ExportFormatException>().having((e) => e.message, 'message', contains('mới hơn'))));
    });

    test('thiếu hoặc sai kiểu trường bắt buộc của một bản ghi: ném lỗi chỉ rõ bản ghi nào, không sập kiểu khó hiểu', () {
      const head = '{"format":"best-note-export","version":1,"exportedAt":"2026-11-20T08:00:00.000Z","workspace":{"name":"W"},';
      expect(() => importJson('$head"notes":[{"title":"thiếu id","blocks":[]}]}'), throwsA(isA<ExportFormatException>().having((e) => e.message, 'message', contains('notes'))));
      expect(() => importJson('$head"events":[{"id":"e","title":"x","allDay":false,"startUtc":"không-phải-ngày"}]}'), throwsA(isA<ExportFormatException>().having((e) => e.message, 'message', contains('events'))));
      expect(() => importJson('$head"tasks":[{"id":5}]}'), throwsA(isA<ExportFormatException>().having((e) => e.message, 'message', contains('tasks'))));
    });

    test('kiểu sai ở số nguyên, phần tử không phải đối tượng, và mảng chứa kiểu sai: đều thành ExportFormatException (có toString dễ đọc)', () {
      const head = '{"format":"best-note-export","version":1,"exportedAt":"2026-11-20T08:00:00.000Z","workspace":{"name":"W"},';
      expect(() => importJson('$head"folders":[{"id":"f","name":"x","colorIndex":"hai"}]}'), throwsA(isA<ExportFormatException>().having((e) => e.message, 'message', contains('colorIndex'))));
      expect(() => importJson('$head"notes":[5]}'), throwsA(isA<ExportFormatException>().having((e) => e.toString(), 'toString', contains('không phải một đối tượng'))));
      expect(() => importJson('$head"notes":[{"id":"n","title":"t","updatedAt":"2026-11-19T00:00:00.000Z","blocks":[],"tagIds":[1,2]}]}'), throwsA(isA<ExportFormatException>().having((e) => e.message, 'message', contains('notes'))));
      expect(() => importJson('$head"notes":{"a":1}}'), throwsA(isA<ExportFormatException>().having((e) => e.message, 'message', contains('danh sách'))));
    });

    test('trường lạ được bỏ qua (đọc được tệp từ phiên bản 1.x có thêm trường)', () {
      final m = jsonDecode(exportJson(sample())) as Map<String, dynamic>;
      m['truongMoi'] = {'x': 1};
      ((m['notes'] as List).first as Map)['truongLa'] = 'abc';
      expectSame(sample(), importJson(jsonEncode(m)));
    });

    test('thiếu các bộ sưu tập tùy chọn (folders, tags, templates...) coi như rỗng', () {
      final z = importJson('{"format":"best-note-export","version":1,"exportedAt":"2026-11-20T08:00:00.000Z","workspace":{"name":"W"}}');
      expect((z.folders.length, z.notes.length, z.templates.length), (0, 0, 0));
    });
  });

  test('hiệu năng: 5000 ghi chú × 5 khối khứ hồi dưới 3 giây', () {
    final notes = [for (var i = 0; i < 5000; i++) NoteRecord(doc: NoteDocument(id: 'n$i', title: 'Ghi chú $i', blocks: [for (var k = 0; k < 5; k++) b('b$k', 'Nội dung $i-$k')]), updatedAt: DateTime.utc(2026, 11, 1))];
    final a = WorkspaceExport(workspaceName: 'Lớn', exportedAt: exportedAt, notes: notes);
    final sw = Stopwatch()..start();
    final z = importJson(exportJson(a));
    expect(z.notes.length, 5000);
    expect(sw.elapsedMilliseconds, lessThan(3000));
  });

  group('đọc từ cơ sở dữ liệu thật (Drift)', () {
    test('exportWorkspace lấy đủ ghi chú còn hoạt động và trong thùng rác, thư mục, thẻ, sự kiện, việc, mẫu; khứ hồi qua JSON giữ nguyên', () async {
      final db = memoryDb();
      await db.folders.insert(folder('f1', name: 'Họp'));
      await db.tags.insert(tag('t1', 'kế-hoạch'));
      await db.notes.insert(note('n1', title: 'Còn', folderId: 'f1', tagIds: ['t1'], pinned: true));
      await db.notes.insert(note('n2', title: 'Rác'));
      await db.notes.softDelete('n2', by: 'u1', at: t0);
      await db.events.upsert(CalendarEvent.timed(id: 'e1', title: 'H', startUtc: t0, endUtc: t0.add(const Duration(hours: 1)), tz: 'Asia/Tokyo', revision: 2, rrule: 'FREQ=DAILY', exdates: [t0.add(const Duration(days: 1))]));
      await db.tasks.upsert(DayTask.dated(id: 'k1', title: 'V', dueDate: DateTime.utc(2026, 11, 22), revision: 3));
      await db.templates.insert(NoteTemplate(id: 'm1', name: 'M', description: 'd', icon: 'star', colorIndex: 1, custom: true, createdBy: 'Q', blocks: const [TemplateBlock(TemplateBlockKind.task, 'x')]));
      final ex = await exportWorkspace(db, workspaceName: 'W', now: exportedAt);
      expect(ex.notes.map((n) => n.doc.id).toSet(), {'n1', 'n2'});
      expect(ex.notes.firstWhere((n) => n.doc.id == 'n2').deletedAt, isNotNull);
      expect((ex.folders.length, ex.tags.length, ex.events.length, ex.tasks.length, ex.templates.length), (1, 1, 1, 1, 1));
      expect(ex.events.single.rrule, 'FREQ=DAILY');
      expectSame(ex, importJson(exportJson(ex)));
    });

    test('cơ sở dữ liệu rỗng: xuất được, không sập', () async {
      final ex = await exportWorkspace(memoryDb(), workspaceName: '', now: exportedAt);
      expect(ex.notes, isEmpty);
      expect(importJson(exportJson(ex)).notes, isEmpty);
    });
  });
}
