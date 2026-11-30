import 'package:best_note/data/db/calendar_window.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:flutter_test/flutter_test.dart';

import 'db_helper.dart';

CalendarEvent timed(String id, DateTime s, DateTime e, {String tz = 'Asia/Ho_Chi_Minh', int revision = 1}) => CalendarEvent.timed(id: id, title: 'Sự kiện $id', startUtc: s, endUtc: e, tz: tz, colorIndex: 2, noteId: 'n-$id', revision: revision);
CalendarEvent allDay(String id, DateTime s, [DateTime? e]) => CalendarEvent.allDay(id: id, title: '休み $id', startDate: s, endDate: e, colorIndex: 4, revision: 3);
CalendarWindow win(DateTime from, DateTime to, String tz) => CalendarWindow.days(from, to, tz);

void main() {
  group('sự kiện', () {
    test('ghi/đọc lại có giờ: thời điểm UTC, múi giờ, màu, ghi chú gắn, revision giữ nguyên', () async {
      final db = memoryDb();
      final e = timed('e1', DateTime.utc(2026, 10, 21, 7, 30), DateTime.utc(2026, 10, 21, 8, 30), tz: 'Asia/Tokyo', revision: 9);
      await db.events.upsert(e);
      final got = (await db.events.byId('e1'))!;
      expect(got.allDay, isFalse);
      expect(got.startUtc, e.startUtc);
      expect(got.endUtc, e.endUtc);
      expect(got.startUtc!.isUtc && got.endUtc!.isUtc, isTrue);
      expect((got.title, got.tz, got.colorIndex, got.noteId, got.revision), ('Sự kiện e1', 'Asia/Tokyo', 2, 'n-e1', 9));
    });

    test('ghi/đọc lại cả ngày: ngày thuần UTC, không múi giờ', () async {
      final db = memoryDb();
      await db.events.upsert(allDay('e1', DateTime.utc(2026, 10, 28), DateTime.utc(2026, 10, 30)));
      final got = (await db.events.byId('e1'))!;
      expect(got.allDay, isTrue);
      expect((got.startDate, got.endDate), (DateTime.utc(2026, 10, 28), DateTime.utc(2026, 10, 30)));
      expect(got.startDate!.isUtc, isTrue);
      expect((got.tz, got.startUtc, got.endUtc), (null, null, null));
      expect((got.title, got.colorIndex, got.revision), ('休み e1', 4, 3));
    });

    test('upsert idempotent: ghi lại cùng id là ghi đè, kể cả đổi từ có giờ sang cả ngày', () async {
      final db = memoryDb();
      await db.events.upsert(timed('e1', DateTime.utc(2026, 10, 21, 1), DateTime.utc(2026, 10, 21, 2)));
      await db.events.upsert(timed('e1', DateTime.utc(2026, 10, 21, 1), DateTime.utc(2026, 10, 21, 2)));
      expect((await db.events.all()).length, 1);
      await db.events.upsert(allDay('e1', DateTime.utc(2026, 10, 22)));
      final got = (await db.events.byId('e1'))!;
      expect((got.allDay, got.tz, got.startUtc), (true, null, null));
      expect((await db.events.all()).length, 1);
    });

    test('xóa trả số bản ghi; xóa id không có trả 0; byId sau xóa là null', () async {
      final db = memoryDb();
      await db.events.upsert(allDay('e1', DateTime.utc(2026, 10, 22)));
      expect(await db.events.delete('e1'), 1);
      expect(await db.events.delete('e1'), 0);
      expect(await db.events.byId('e1'), isNull);
    });

    test('all: theo thời điểm bắt đầu rồi id, trộn cả ngày và có giờ', () async {
      final db = memoryDb();
      await db.events.upsert(timed('b', DateTime.utc(2026, 10, 21, 5), DateTime.utc(2026, 10, 21, 6)));
      await db.events.upsert(timed('a', DateTime.utc(2026, 10, 21, 5), DateTime.utc(2026, 10, 21, 6)));
      await db.events.upsert(allDay('c', DateTime.utc(2026, 10, 21))); // 00:00Z đầu ngày
      await db.events.upsert(timed('d', DateTime.utc(2026, 10, 20, 23), DateTime.utc(2026, 10, 21, 0, 30)));
      expect((await db.events.all()).map((e) => e.id), ['d', 'c', 'a', 'b']);
    });

    test('inWindow có giờ: [from, to) nửa mở; sự kiện bắc cầu qua mép được lấy; kết thúc đúng mép đầu thì không', () async {
      final db = memoryDb();
      // Cửa sổ Hà Nội 21/10/2026 = [20/10 17:00Z, 21/10 17:00Z)
      final w = win(DateTime(2026, 10, 21), DateTime(2026, 10, 21), 'Asia/Ho_Chi_Minh');
      await db.events.upsert(timed('in', DateTime.utc(2026, 10, 21, 3), DateTime.utc(2026, 10, 21, 4)));
      await db.events.upsert(timed('startAtFrom', DateTime.utc(2026, 10, 20, 17), DateTime.utc(2026, 10, 20, 18)));
      await db.events.upsert(timed('endAtFrom', DateTime.utc(2026, 10, 20, 16), DateTime.utc(2026, 10, 20, 17))); // kết thúc đúng 17:00Z: loại trừ
      await db.events.upsert(timed('startAtTo', DateTime.utc(2026, 10, 21, 17), DateTime.utc(2026, 10, 21, 18))); // bắt đầu đúng mép cuối: ngoài
      await db.events.upsert(timed('spanIn', DateTime.utc(2026, 10, 20, 12), DateTime.utc(2026, 10, 20, 20))); // bắc cầu mép đầu
      await db.events.upsert(timed('spanOut', DateTime.utc(2026, 10, 21, 16), DateTime.utc(2026, 10, 21, 20))); // bắc cầu mép cuối
      await db.events.upsert(timed('huge', DateTime.utc(2026, 10, 1), DateTime.utc(2026, 11, 1))); // bao trùm
      await db.events.upsert(timed('zeroAtFrom', DateTime.utc(2026, 10, 20, 17), DateTime.utc(2026, 10, 20, 17))); // độ dài 0 đúng mép đầu: trong
      await db.events.upsert(timed('zeroAtTo', DateTime.utc(2026, 10, 21, 17), DateTime.utc(2026, 10, 21, 17))); // độ dài 0 đúng mép cuối: ngoài
      expect((await db.events.inWindow(w)).map((e) => e.id).toSet(), {'in', 'startAtFrom', 'spanIn', 'spanOut', 'huge', 'zeroAtFrom'});
    });

    test('inWindow cả ngày: so theo ngày thuần, không lệch múi giờ (người xem ở Tokyo)', () async {
      final db = memoryDb();
      // Cửa sổ Tokyo ngày 2/3/2026: instants [1/3 15:00Z, 2/3 15:00Z), ngày [2/3, 2/3].
      final w = win(DateTime(2026, 3, 2), DateTime(2026, 3, 2), 'Asia/Tokyo');
      await db.events.upsert(allDay('sun', DateTime.utc(2026, 3, 1))); // 1/3 cả ngày: KHÔNG thuộc 2/3 dù instants chồng lên
      await db.events.upsert(allDay('mon', DateTime.utc(2026, 3, 2)));
      await db.events.upsert(allDay('tue', DateTime.utc(2026, 3, 3)));
      await db.events.upsert(allDay('multi', DateTime.utc(2026, 2, 27), DateTime.utc(2026, 3, 2))); // kết thúc đúng ngày 2/3 (bao gồm)
      await db.events.upsert(allDay('multiEarly', DateTime.utc(2026, 2, 27), DateTime.utc(2026, 3, 1))); // kết thúc 1/3: ngoài
      expect((await db.events.inWindow(w)).map((e) => e.id).toSet(), {'mon', 'multi'});
    });

    test('inWindow trộn cả hai loại, đúng thứ tự', () async {
      final db = memoryDb();
      final w = win(DateTime(2026, 10, 21), DateTime(2026, 10, 22), 'Asia/Ho_Chi_Minh');
      await db.events.upsert(timed('t', DateTime.utc(2026, 10, 21, 9), DateTime.utc(2026, 10, 21, 10)));
      await db.events.upsert(allDay('d', DateTime.utc(2026, 10, 21)));
      expect((await db.events.inWindow(w)).map((e) => e.id), ['d', 't']);
    });

    test('cửa sổ rỗng kết quả khi không có gì', () async {
      final db = memoryDb();
      expect(await db.events.inWindow(win(DateTime(2026, 1, 1), DateTime(2026, 1, 7), 'UTC')), isEmpty);
    });
  });

  group('việc có hạn', () {
    test('ghi/đọc lại: dạng có giờ (UTC + múi giờ) và dạng chỉ có ngày; done và revision giữ nguyên', () async {
      final db = memoryDb();
      await db.tasks.upsert(DayTask.timed(id: 'k1', title: 'Gửi báo giá', dueUtc: DateTime.utc(2026, 10, 21, 8), tz: 'Asia/Ho_Chi_Minh', done: true, revision: 5));
      await db.tasks.upsert(DayTask.dated(id: 'k2', title: '提出', dueDate: DateTime.utc(2026, 10, 22), revision: 2));
      final k1 = (await db.tasks.byId('k1'))!;
      expect((k1.hasTime, k1.dueUtc, k1.tz, k1.done, k1.revision, k1.title), (true, DateTime.utc(2026, 10, 21, 8), 'Asia/Ho_Chi_Minh', true, 5, 'Gửi báo giá'));
      expect(k1.dueUtc!.isUtc, isTrue);
      final k2 = (await db.tasks.byId('k2'))!;
      expect((k2.hasTime, k2.dueDate, k2.tz, k2.done, k2.revision, k2.title), (false, DateTime.utc(2026, 10, 22), null, false, 2, '提出'));
      expect(k2.dueDate!.isUtc, isTrue);
    });

    test('upsert đổi giữa có giờ và chỉ có ngày không để sót cột cũ; xóa idempotent', () async {
      final db = memoryDb();
      await db.tasks.upsert(DayTask.timed(id: 'k1', title: 'A', dueUtc: DateTime.utc(2026, 10, 21, 8), tz: 'Asia/Tokyo'));
      await db.tasks.upsert(DayTask.dated(id: 'k1', title: 'A', dueDate: DateTime.utc(2026, 10, 21), revision: 2));
      final k = (await db.tasks.byId('k1'))!;
      expect((k.hasTime, k.dueUtc, k.tz), (false, null, null));
      expect(await db.tasks.delete('k1'), 1);
      expect(await db.tasks.delete('k1'), 0);
    });

    test('inWindow: việc có giờ theo [from, to); việc chỉ có ngày theo ngày thuần (Tokyo, ngày 2/3)', () async {
      final db = memoryDb();
      final w = win(DateTime(2026, 3, 2), DateTime(2026, 3, 2), 'Asia/Tokyo'); // [1/3 15:00Z, 2/3 15:00Z)
      await db.tasks.upsert(DayTask.timed(id: 'atFrom', title: 'x', dueUtc: DateTime.utc(2026, 3, 1, 15), tz: 'Asia/Tokyo'));
      await db.tasks.upsert(DayTask.timed(id: 'beforeFrom', title: 'x', dueUtc: DateTime.utc(2026, 3, 1, 14, 59), tz: 'Asia/Tokyo'));
      await db.tasks.upsert(DayTask.timed(id: 'atTo', title: 'x', dueUtc: DateTime.utc(2026, 3, 2, 15), tz: 'Asia/Tokyo'));
      await db.tasks.upsert(DayTask.timed(id: 'mid', title: 'x', dueUtc: DateTime.utc(2026, 3, 2, 1), tz: 'Asia/Tokyo'));
      await db.tasks.upsert(DayTask.dated(id: 'd1', title: 'x', dueDate: DateTime.utc(2026, 3, 1)));
      await db.tasks.upsert(DayTask.dated(id: 'd2', title: 'x', dueDate: DateTime.utc(2026, 3, 2)));
      await db.tasks.upsert(DayTask.dated(id: 'd3', title: 'x', dueDate: DateTime.utc(2026, 3, 3)));
      expect((await db.tasks.inWindow(w)).map((t) => t.id).toSet(), {'atFrom', 'mid', 'd2'});
    });

    test('all: theo hạn rồi id, trộn hai dạng', () async {
      final db = memoryDb();
      await db.tasks.upsert(DayTask.timed(id: 'b', title: 'x', dueUtc: DateTime.utc(2026, 10, 22, 9), tz: 'UTC'));
      await db.tasks.upsert(DayTask.dated(id: 'a', title: 'x', dueDate: DateTime.utc(2026, 10, 22)));
      await db.tasks.upsert(DayTask.timed(id: 'c', title: 'x', dueUtc: DateTime.utc(2026, 10, 21, 9), tz: 'UTC'));
      expect((await db.tasks.all()).map((t) => t.id), ['c', 'a', 'b']);
    });

    test('inWindow sắp theo hạn rồi id', () async {
      final db = memoryDb();
      final w = win(DateTime(2026, 10, 21), DateTime(2026, 10, 23), 'UTC');
      await db.tasks.upsert(DayTask.timed(id: 'b', title: 'x', dueUtc: DateTime.utc(2026, 10, 22, 9), tz: 'UTC'));
      await db.tasks.upsert(DayTask.dated(id: 'a', title: 'x', dueDate: DateTime.utc(2026, 10, 22)));
      await db.tasks.upsert(DayTask.timed(id: 'c', title: 'x', dueUtc: DateTime.utc(2026, 10, 21, 9), tz: 'UTC'));
      expect((await db.tasks.inWindow(w)).map((t) => t.id), ['c', 'a', 'b']);
    });
  });

  group('chỉ mục theo ngày', () {
    test('có đủ chỉ mục và truy vấn khoảng dùng chỉ mục', () async {
      final db = memoryDb();
      final names = (await db.raw("select name from sqlite_master where type='index'")).map((r) => r['name']).toSet();
      expect(names, containsAll(['idx_events_start_utc', 'idx_events_start_date', 'idx_tasks_due_utc', 'idx_tasks_due_date', 'idx_notes_folder', 'idx_notes_deleted_at', 'idx_note_tags_tag']));
      final plan = (await db.raw('explain query plan select id from events where start_utc < 100 and end_utc > 5')).map((r) => r['detail']).join(' ');
      expect(plan, contains('idx_events_start_utc'));
      final planTask = (await db.raw('explain query plan select id from tasks where due_utc >= 5 and due_utc < 100')).map((r) => r['detail']).join(' ');
      expect(planTask, contains('idx_tasks_due_utc'));
    });
  });
}
