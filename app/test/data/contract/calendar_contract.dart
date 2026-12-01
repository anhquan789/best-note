import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:flutter_test/flutter_test.dart';

final _around = DateTime(2026, 11, 20);

Future<List<CalendarEvent>> _events(CalendarRepository r) async => (await r.load(_around)).events;

CalendarEvent _timed(String id, {String title = 'Họp', int revision = 0, String? rrule, List<DateTime> exdates = const [], DateTime? start}) {
  final s = start ?? DateTime.utc(2026, 11, 20, 2);
  return CalendarEvent.timed(id: id, title: title, startUtc: s, endUtc: s.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', revision: revision, rrule: rrule, exdates: exdates);
}

/// Hợp đồng chung của CalendarRepository. [factory] trả về repository RỖNG, mới tinh cho mỗi test.
void calendarContract(String label, CalendarRepository Function() factory) {
  group('CalendarRepository hợp đồng ($label)', () {
    late CalendarRepository repo;
    setUp(() => repo = factory());

    test('ban đầu rỗng', () async {
      expect(await _events(repo), isEmpty);
    });

    test('tạo: revision tăng so với đầu vào và sự kiện xuất hiện khi load', () async {
      final saved = await repo.createEvent(_timed('a'));
      expect(saved.revision, greaterThan(0));
      final e = (await _events(repo)).single;
      expect(e.id, 'a');
      expect(e.title, 'Họp');
      expect(e.allDay, isFalse);
    });

    test('tạo cùng id hai lần (gửi lại) không tạo trùng, không ghi đè và trả về đúng bản đang lưu', () async {
      final first = await repo.createEvent(_timed('a', title: 'Cũ'));
      final second = await repo.createEvent(_timed('a', title: 'Mới'));
      final items = await _events(repo);
      expect(items, hasLength(1));
      expect(items.single.title, 'Cũ');
      expect(second.title, 'Cũ');
      expect(second.revision, first.revision);
    });

    test('gửi lại createEvent sau khi đã sửa lên revision 2: vẫn là bản revision 2, không mất thay đổi', () async {
      final a = _timed('a', title: 'Gốc');
      final v1 = await repo.createEvent(a);
      final v2 = await repo.updateEvent(v1.copyWith(title: 'Đã sửa'));
      expect(v2.revision, v1.revision + 1);
      final replay = await repo.createEvent(a); // hàng đợi phát lại lệnh tạo ban đầu
      expect(replay.title, 'Đã sửa');
      expect(replay.revision, v2.revision);
      final stored = (await _events(repo)).single;
      expect(stored.title, 'Đã sửa');
      expect(stored.revision, v2.revision);
      final v3 = await repo.updateEvent(stored.copyWith(title: 'Lần 3'));
      expect(v3.revision, v2.revision + 1);
    });

    test('sự kiện cả ngày nhiều ngày giữ nguyên ngày bắt đầu/kết thúc', () async {
      await repo.createEvent(CalendarEvent.allDay(id: 'd', title: 'Hội thảo', startDate: DateTime.utc(2026, 11, 20), endDate: DateTime.utc(2026, 11, 22)));
      final e = (await _events(repo)).single;
      expect(e.allDay, isTrue);
      expect(e.startDate, DateTime.utc(2026, 11, 20));
      expect(e.endDate, DateTime.utc(2026, 11, 22));
    });

    test('sự kiện có giờ giữ nguyên thời điểm UTC, độ dài, múi giờ, màu và ghi chú gắn', () async {
      final s = DateTime.utc(2026, 11, 20, 9, 30);
      await repo.createEvent(CalendarEvent.timed(id: 't', title: 'x', startUtc: s, endUtc: s.add(const Duration(minutes: 45)), tz: 'Asia/Tokyo', colorIndex: 5, noteId: 'n1'));
      final e = (await _events(repo)).single;
      expect(e.startUtc, s);
      expect(e.endUtc, s.add(const Duration(minutes: 45)));
      expect(e.tz, 'Asia/Tokyo');
      expect(e.colorIndex, 5);
      expect(e.noteId, 'n1');
    });

    test('sự kiện lặp giữ nguyên luật lặp và các lần bị loại', () async {
      final ex = [DateTime.utc(2026, 11, 27, 2)];
      await repo.createEvent(_timed('r', rrule: 'FREQ=WEEKLY;BYDAY=FR', exdates: ex));
      final e = (await _events(repo)).single;
      expect(e.rrule, 'FREQ=WEEKLY;BYDAY=FR');
      expect(e.exdates, ex);
    });

    test('chuỗi lặp bắt đầu từ lâu vẫn được tải khi còn chạm vào khoảng đang xem', () async {
      await repo.createEvent(_timed('r', rrule: 'FREQ=WEEKLY', start: DateTime.utc(2026, 1, 2, 2)));
      expect((await _events(repo)).map((e) => e.id), ['r']);
    });

    test('sửa với revision hiện tại thành công, revision tăng đơn điệu', () async {
      var cur = await repo.createEvent(_timed('a'));
      final revs = [cur.revision];
      for (var i = 0; i < 3; i++) {
        cur = await repo.updateEvent(cur.copyWith(title: 'Lần $i'));
        revs.add(cur.revision);
      }
      expect([for (var i = 1; i < revs.length; i++) revs[i] > revs[i - 1]], everyElement(isTrue));
      expect((await _events(repo)).single.title, 'Lần 2');
    });

    test('sửa với revision cũ ném xung đột kèm bản mới nhất và không ghi đè', () async {
      final v1 = await repo.createEvent(_timed('a', title: 'V1'));
      final v2 = await repo.updateEvent(v1.copyWith(title: 'V2'));
      try {
        await repo.updateEvent(v1.copyWith(title: 'Ghi đè'));
        fail('phải ném CalendarException.conflict');
      } on CalendarException catch (e) {
        expect(e.isConflict, isTrue);
        expect(e.remote!.title, 'V2');
        expect(e.remote!.revision, v2.revision);
      }
      expect((await _events(repo)).single.title, 'V2');
    });

    test('sửa sự kiện không tồn tại ném lỗi thường (không phải xung đột)', () async {
      try {
        await repo.updateEvent(_timed('khong-co', revision: 1));
        fail('phải ném CalendarException');
      } on CalendarException catch (e) {
        expect(e.isConflict, isFalse);
      }
    });

    test('xóa với revision khớp thì xóa; xóa sự kiện không tồn tại không phải lỗi', () async {
      final a = await repo.createEvent(_timed('a'));
      await repo.createEvent(_timed('b'));
      await repo.deleteEvent(a.id, revision: a.revision);
      await repo.deleteEvent('khong-co', revision: 1);
      expect((await _events(repo)).map((e) => e.id), ['b']);
    });

    test('xóa với revision cũ ném xung đột và không xóa nhầm bản đã đổi', () async {
      final v1 = await repo.createEvent(_timed('a'));
      await repo.updateEvent(v1.copyWith(title: 'Đã đổi'));
      try {
        await repo.deleteEvent(v1.id, revision: v1.revision);
        fail('phải ném xung đột');
      } on CalendarException catch (e) {
        expect(e.isConflict, isTrue);
      }
      expect((await _events(repo)).single.title, 'Đã đổi');
    });
  });
}
