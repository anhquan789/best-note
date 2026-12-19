import 'package:best_note/data/meeting/meeting_marks.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';

CalendarEvent timed(String id, DateTime startUtc, {int minutes = 60, String? rrule, List<DateTime> exdates = const [], String noteId = '', String tz = vn, String title = 'Họp'}) =>
    CalendarEvent.timed(id: id, title: title, startUtc: startUtc, endUtc: startUtc.add(Duration(minutes: minutes)), tz: tz, rrule: rrule, exdates: exdates, noteId: noteId);

CalendarData data(List<CalendarEvent> e) => CalendarData(events: e, from: DateTime(2026, 9, 1), to: DateTime(2027, 1, 31));

// "Bây giờ" = thứ Sáu 04/12/2026 10:00 giờ Việt Nam = 03:00 UTC.
final now = DateTime.utc(2026, 12, 4, 3);
final from = DateTime(2026, 11, 20), to = DateTime(2026, 12, 18);

List<MeetingEntry> run(List<CalendarEvent> events, {List<EventNoteLink> links = const [], DateTime? nowUtc, DateTime? fromDay, DateTime? toDay, Map<String, int> open = const {}, Map<String, String> preview = const {}}) =>
    meetingEntries(data: data(events), tz: vn, links: links, nowUtc: nowUtc ?? now, fromDay: fromDay ?? from, toDay: toDay ?? to, openTasksByNote: open, previewByNote: preview);

void main() {
  group('meetingEntries — sự kiện không lặp', () {
    test('chỉ lấy sự kiện có giờ; bỏ sự kiện cả ngày', () {
      final r = run([timed('a', DateTime.utc(2026, 12, 3, 2)), CalendarEvent.allDay(id: 'b', title: 'Nghỉ lễ', startDate: DateTime.utc(2026, 12, 3))]);
      expect(r.map((e) => e.event.id), ['a']);
    });

    test('đã họp xong mà chưa có ghi chú: missed; chưa họp: upcoming; đang họp: upcoming', () {
      final r = run([
        timed('past', DateTime.utc(2026, 12, 3, 2)),
        timed('now', DateTime.utc(2026, 12, 4, 2, 30)), // 09:30–10:30 VN, đang diễn ra
        timed('future', DateTime.utc(2026, 12, 5, 2)),
      ]);
      expect({for (final e in r) e.event.id: e.mark}, {'past': MeetingMark.missed, 'now': MeetingMark.upcoming, 'future': MeetingMark.upcoming});
    });

    test('đúng giờ kết thúc = đã họp xong', () {
      final r = run([timed('a', DateTime.utc(2026, 12, 4, 2))]); // kết thúc 03:00 UTC = now
      expect(r.single.mark, MeetingMark.missed);
    });

    test('có noteId: hasNote, kể cả họp sắp tới', () {
      final r = run([timed('a', DateTime.utc(2026, 12, 3, 2), noteId: 'n1'), timed('b', DateTime.utc(2026, 12, 9, 2), noteId: 'n2')]);
      expect(r.map((e) => e.mark), [MeetingMark.hasNote, MeetingMark.hasNote]);
      expect(r.map((e) => e.noteId), ['n1', 'n2']);
    });

    test('liên kết theo lần (occurrence) không ảnh hưởng sự kiện không lặp', () {
      final r = run([timed('a', DateTime.utc(2026, 12, 3, 2))], links: [EventNoteLink(eventId: 'a', occurrenceStartUtc: DateTime.utc(2026, 12, 3, 2), noteId: 'x')]);
      expect(r.single.mark, MeetingMark.missed);
    });
  });

  group('meetingEntries — sự kiện lặp', () {
    final weekly = timed('w', DateTime.utc(2026, 11, 2, 2), rrule: 'FREQ=WEEKLY;BYDAY=MO'); // thứ Hai 09:00 VN từ 02/11

    test('mỗi lần xảy ra trong khoảng là một cuộc họp', () {
      final r = run([weekly]);
      expect(r.map((e) => e.day), [DateTime(2026, 11, 23), DateTime(2026, 11, 30), DateTime(2026, 12, 7), DateTime(2026, 12, 14)]);
      expect(r.every((e) => e.event.isOccurrence), isTrue);
    });

    test('ghi chú theo đúng lần: chỉ lần đó hasNote, các lần khác theo giờ', () {
      final r = run([weekly], links: [EventNoteLink(eventId: 'w', occurrenceStartUtc: DateTime.utc(2026, 11, 30, 2), noteId: 'n30')]);
      expect({for (final e in r) e.day.day: e.mark}, {23: MeetingMark.missed, 30: MeetingMark.hasNote, 7: MeetingMark.upcoming, 14: MeetingMark.upcoming});
      expect(r.firstWhere((e) => e.day.day == 30).noteId, 'n30');
    });

    test('ghi chú CẢ CHUỖI (occurrence null) không đánh dấu từng lần', () {
      final r = run([weekly], links: [const EventNoteLink(eventId: 'w', occurrenceStartUtc: null, noteId: 'series')]);
      expect(r.every((e) => e.noteId == null), isTrue);
      expect(r.first.mark, MeetingMark.missed);
    });

    test('liên kết của sự kiện khác cùng giờ không lẫn sang', () {
      final r = run([weekly], links: [EventNoteLink(eventId: 'khac', occurrenceStartUtc: DateTime.utc(2026, 11, 30, 2), noteId: 'x')]);
      expect(r.every((e) => e.noteId == null), isTrue);
    });

    test('lần bị loại (EXDATE) không xuất hiện', () {
      final r = run([timed('w', DateTime.utc(2026, 11, 2, 2), rrule: 'FREQ=WEEKLY;BYDAY=MO', exdates: [DateTime.utc(2026, 11, 30, 2)])]);
      expect(r.map((e) => e.day.day), [23, 7, 14]);
    });

    test('luật có COUNT/UNTIL kết thúc đúng chỗ', () {
      final r = run([timed('w', DateTime.utc(2026, 11, 2, 2), rrule: 'FREQ=WEEKLY;BYDAY=MO;COUNT=4')]); // 02/11, 09/11, 16/11, 23/11
      expect(r.map((e) => e.day.day), [23]);
    });

    test('luật hỏng không làm sập: coi như sự kiện đơn nếu trong khoảng', () {
      final r = run([timed('w', DateTime.utc(2026, 12, 3, 2), rrule: 'KHONG-HOP-LE')]);
      expect(r.length, lessThanOrEqualTo(1));
    });
  });

  group('meetingEntries — phạm vi ngày và múi giờ', () {
    test('ngày đầu và ngày cuối đều bao gồm; ngoài khoảng bị bỏ', () {
      final r = run([
        timed('truoc', DateTime.utc(2026, 11, 19, 2)),
        timed('dau', DateTime.utc(2026, 11, 20, 2)),
        timed('cuoi', DateTime.utc(2026, 12, 18, 2)),
        timed('sau', DateTime.utc(2026, 12, 19, 2)),
      ]);
      expect(r.map((e) => e.event.id), ['dau', 'cuoi']);
    });

    test('ngày tính theo lịch của người xem: 23:30 UTC (06:30 hôm sau ở Việt Nam) thuộc ngày hôm sau', () {
      final e = timed('a', DateTime.utc(2026, 12, 3, 23, 30));
      expect(run([e], fromDay: DateTime(2026, 12, 4), toDay: DateTime(2026, 12, 4)).length, 1);
      expect(run([e], fromDay: DateTime(2026, 12, 3), toDay: DateTime(2026, 12, 3)), isEmpty);
    });

    test('một khoảng một ngày chứa đúng các cuộc họp ngày đó', () {
      final r = run([timed('a', DateTime.utc(2026, 12, 4, 1)), timed('b', DateTime.utc(2026, 12, 4, 8)), timed('c', DateTime.utc(2026, 12, 5, 1))], fromDay: DateTime(2026, 12, 4), toDay: DateTime(2026, 12, 4));
      expect(r.map((e) => e.event.id), ['a', 'b']);
    });

    test('khoảng đảo ngược (từ sau đến): rỗng', () {
      expect(run([timed('a', DateTime.utc(2026, 12, 4, 1))], fromDay: DateTime(2026, 12, 10), toDay: DateTime(2026, 12, 1)), isEmpty);
    });

    test('sự kiện kéo qua nửa đêm tính ở ngày bắt đầu', () {
      final r = run([timed('a', DateTime.utc(2026, 12, 4, 16), minutes: 240)], fromDay: DateTime(2026, 12, 4), toDay: DateTime(2026, 12, 4)); // 23:00 VN → 03:00 hôm sau
      expect(r.length, 1);
      expect(r.single.day, DateTime(2026, 12, 4));
    });
  });

  group('meetingEntries — thứ tự và dữ liệu đi kèm', () {
    test('theo thời gian bắt đầu rồi theo mã; trộn sự kiện lặp và đơn', () {
      final r = run([
        timed('z', DateTime.utc(2026, 12, 4, 1)),
        timed('a', DateTime.utc(2026, 12, 4, 1)),
        timed('m', DateTime.utc(2026, 12, 3, 5)),
        timed('w', DateTime.utc(2026, 11, 2, 2), rrule: 'FREQ=WEEKLY;BYDAY=MO'),
      ]);
      final starts = [for (final e in r) e.event.startUtc!];
      expect([...starts]..sort(), starts);
      final same = r.where((e) => e.event.startUtc == DateTime.utc(2026, 12, 4, 1)).map((e) => e.event.id);
      expect(same, ['a', 'z']);
    });

    test('số việc mở và trích đoạn ghi chú lấy theo mã ghi chú; không có ghi chú thì 0 và rỗng', () {
      final r = run(
        [timed('a', DateTime.utc(2026, 12, 3, 2), noteId: 'n1'), timed('b', DateTime.utc(2026, 12, 2, 2))],
        open: {'n1': 3, 'n9': 5},
        preview: {'n1': 'Chốt phạm vi beta', 'n9': 'khác'},
      );
      final a = r.firstWhere((e) => e.event.id == 'a'), b = r.firstWhere((e) => e.event.id == 'b');
      expect((a.openTasks, a.preview), (3, 'Chốt phạm vi beta'));
      expect((b.openTasks, b.preview), (0, ''));
    });

    test('danh sách rỗng', () => expect(run(const []), isEmpty));
  });

  group('applyMeetingFilter / meetingCounts', () {
    late List<MeetingEntry> all;
    setUp(() {
      all = run([
        timed('has1', DateTime.utc(2026, 12, 1, 2), noteId: 'n1'),
        timed('has2', DateTime.utc(2026, 12, 9, 2), noteId: 'n2'), // sắp tới nhưng đã có ghi chú
        timed('miss1', DateTime.utc(2026, 12, 2, 2)),
        timed('miss2', DateTime.utc(2026, 12, 3, 2)),
        timed('fut', DateTime.utc(2026, 12, 8, 2)),
      ]);
    });

    test('Tất cả: mọi cuộc họp', () => expect(applyMeetingFilter(all, MeetingFilter.all).length, 5));

    test('Có ghi chú: kể cả họp sắp tới đã có ghi chú', () {
      expect(applyMeetingFilter(all, MeetingFilter.withNote).map((e) => e.event.id), ['has1', 'has2']);
    });

    test('Chưa có ghi chú: chỉ cuộc họp ĐÃ diễn ra mà chưa ghi (không tính họp sắp tới)', () {
      expect(applyMeetingFilter(all, MeetingFilter.withoutNote).map((e) => e.event.id), ['miss1', 'miss2']);
    });

    test('đếm khớp từng bộ lọc', () {
      final c = meetingCounts(all);
      expect((c.all, c.withNote, c.withoutNote), (5, 2, 2));
      for (final f in MeetingFilter.values) {
        final n = switch (f) { MeetingFilter.all => c.all, MeetingFilter.withNote => c.withNote, MeetingFilter.withoutNote => c.withoutNote };
        expect(applyMeetingFilter(all, f).length, n, reason: f.name);
      }
    });

    test('lọc giữ thứ tự và không sửa danh sách gốc; danh sách rỗng đếm 0', () {
      final before = all.map((e) => e.event.id).toList();
      applyMeetingFilter(all, MeetingFilter.withNote);
      expect(all.map((e) => e.event.id), before);
      final c = meetingCounts(const []);
      expect((c.all, c.withNote, c.withoutNote), (0, 0, 0));
    });
  });
}
