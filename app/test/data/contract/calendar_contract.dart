import 'package:best_note/data/calendar/recurrence_edit.dart';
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

    group('địa điểm và người tham gia', () {
      CalendarEvent withFields(String id, {String location = 'Phòng Sen · 3F', List<String> attendees = const ['u1', 'u2']}) => CalendarEvent.timed(id: id, title: 'Họp', startUtc: DateTime.utc(2026, 11, 20, 2), endUtc: DateTime.utc(2026, 11, 20, 3), tz: 'Asia/Ho_Chi_Minh', location: location, attendees: attendees);

      test('tạo rồi tải: giữ nguyên địa điểm và thứ tự người tham gia', () async {
        await repo.createEvent(withFields('a'));
        final e = (await _events(repo)).single;
        expect(e.location, 'Phòng Sen · 3F');
        expect(e.attendees, ['u1', 'u2']);
      });
      test('sửa đổi và xóa sạch địa điểm/người tham gia', () async {
        final v1 = await repo.createEvent(withFields('a'));
        final v2 = await repo.updateEvent(v1.copyWith(location: 'https://meet.example.com/x', attendees: const ['u3']));
        expect(v2.location, 'https://meet.example.com/x');
        expect(v2.attendees, ['u3']);
        final v3 = await repo.updateEvent(v2.copyWith(location: '', attendees: const []));
        final e = (await _events(repo)).single;
        expect(e.location, '');
        expect(e.attendees, isEmpty);
        expect(v3.revision, v2.revision + 1);
      });
      test('sự kiện cả ngày cũng lưu địa điểm và người tham gia', () async {
        await repo.createEvent(CalendarEvent.allDay(id: 'd', title: 'Hội thảo', startDate: DateTime.utc(2026, 11, 20), location: 'Đà Lạt', attendees: const ['u5']));
        final e = (await _events(repo)).single;
        expect(e.location, 'Đà Lạt');
        expect(e.attendees, ['u5']);
      });
      test('tạo lại cùng id (phát lại) không ghi đè địa điểm/người tham gia đã lưu', () async {
        await repo.createEvent(withFields('a'));
        await repo.createEvent(withFields('a', location: 'Khác', attendees: const ['u9']));
        final e = (await _events(repo)).single;
        expect(e.location, 'Phòng Sen · 3F');
        expect(e.attendees, ['u1', 'u2']);
      });
    });

    group('lời nhắc', () {
      CalendarEvent withReminders(String id, List<int> r) => CalendarEvent.timed(id: id, title: 'Họp', startUtc: DateTime.utc(2026, 11, 20, 2), endUtc: DateTime.utc(2026, 11, 20, 3), tz: 'Asia/Ho_Chi_Minh', reminders: r);

      test('tạo rồi tải: giữ nguyên danh sách và thứ tự lời nhắc', () async {
        await repo.createEvent(withReminders('a', [10, 60, 1440]));
        expect((await _events(repo)).single.reminders, [10, 60, 1440]);
      });
      test('sửa và xóa sạch lời nhắc', () async {
        final v1 = await repo.createEvent(withReminders('a', [10]));
        final v2 = await repo.updateEvent(v1.copyWith(reminders: const [0, 30]));
        expect(v2.reminders, [0, 30]);
        await repo.updateEvent(v2.copyWith(reminders: const []));
        expect((await _events(repo)).single.reminders, isEmpty);
      });
      test('sự kiện cả ngày và tạo lại cùng id không ghi đè', () async {
        await repo.createEvent(CalendarEvent.allDay(id: 'd', title: 'x', startDate: DateTime.utc(2026, 11, 20), reminders: const [0]));
        expect((await _events(repo)).single.reminders, [0]);
        await repo.createEvent(withReminders('a', [10]));
        await repo.createEvent(withReminders('a', [999]));
        expect((await _events(repo)).firstWhere((e) => e.id == 'a').reminders, [10]);
      });
    });

    group('applyScoped (sửa/xóa theo phạm vi, nguyên tử)', () {
      final nov16 = DateTime.utc(2026, 11, 16, 2);
      var n = 0;
      String newId() => 'new-${n++}';
      setUp(() => n = 0);

      Future<CalendarEvent> seedSeries({String rule = 'FREQ=WEEKLY;COUNT=8'}) => repo.createEvent(_timed('s', title: 'Họp tuần', rrule: rule, start: DateTime.utc(2026, 11, 2, 2)));
      CalendarEvent editedOf(CalendarEvent s, {String title = 'Đã đổi'}) => CalendarEvent.timed(id: s.id, title: title, startUtc: nov16, endUtc: nov16.add(const Duration(hours: 1)), tz: s.tz!, rrule: s.rrule, exdates: s.exdates, revision: s.revision);
      Future<Map<String, CalendarEvent>> byId() async => {for (final e in await _events(repo)) e.id: e};

      test('chỉ lần này: chuỗi thêm EXDATE (revision +1) và sự kiện đơn lẻ mới được tạo, trong một lệnh', () async {
        final s = await seedSeries();
        final change = applyScopedEdit(s, nov16, editedOf(s), EditScope.thisOnly, newId: newId);
        final saved = await repo.applyScoped(change);
        expect(saved.map((e) => e.id).toSet(), {'s', 'new-0'});
        final all = await byId();
        expect(all['s']!.revision, s.revision + 1);
        expect(all['s']!.exdates.map((d) => d.toUtc()), [nov16]);
        expect(all['new-0']!.title, 'Đã đổi');
        expect(all['new-0']!.isRecurring, isFalse);
        expect(all['new-0']!.revision, greaterThan(0));
      });

      test('từ lần này trở đi: chuỗi cũ bị cắt (COUNT), chuỗi mới được tạo', () async {
        final s = await seedSeries();
        await repo.applyScoped(applyScopedEdit(s, nov16, editedOf(s), EditScope.thisAndFollowing, newId: newId));
        final all = await byId();
        expect(all['s']!.rrule, 'FREQ=WEEKLY;COUNT=2');
        expect(all['new-0']!.rrule, 'FREQ=WEEKLY;COUNT=6');
        expect(all['new-0']!.startUtc, nov16);
      });

      test('tất cả: sửa tại chỗ, revision +1', () async {
        final s = await seedSeries();
        await repo.applyScoped(applyScopedEdit(s, nov16, editedOf(s, title: 'Tên mới'), EditScope.all, newId: newId));
        final all = await byId();
        expect(all.keys, ['s']);
        expect((all['s']!.title, all['s']!.revision), ('Tên mới', s.revision + 1));
      });

      test('xóa: chỉ lần này thêm EXDATE; từ đây trở đi cắt; tất cả xóa chuỗi', () async {
        var s = await seedSeries();
        final r1 = await repo.applyScoped(applyScopedDelete(s, nov16, EditScope.thisOnly));
        s = r1.single;
        expect(s.exdates, hasLength(1));
        final r2 = await repo.applyScoped(applyScopedDelete(s, DateTime.utc(2026, 11, 23, 2), EditScope.thisAndFollowing));
        s = r2.single;
        expect(s.rrule, 'FREQ=WEEKLY;COUNT=3');
        await repo.applyScoped(applyScopedDelete(s, nov16, EditScope.all));
        expect(await _events(repo), isEmpty);
      });

      test('xung đột: revision chuỗi đã cũ → ném conflict, KHÔNG ghi gì (không tạo sự kiện mới, chuỗi giữ nguyên)', () async {
        final s = await seedSeries();
        await repo.updateEvent(s.copyWith(title: 'Người khác sửa')); // s.revision cũ
        final change = applyScopedEdit(s, nov16, editedOf(s), EditScope.thisAndFollowing, newId: newId);
        try {
          await repo.applyScoped(change);
          fail('phải ném xung đột');
        } on CalendarException catch (e) {
          expect(e.isConflict, isTrue);
          expect(e.remote!.title, 'Người khác sửa');
        }
        final all = await byId();
        expect(all.keys, ['s']);
        expect(all['s']!.title, 'Người khác sửa');
        expect(all['s']!.rrule, 'FREQ=WEEKLY;COUNT=8');
      });

      test('xóa theo phạm vi với revision cũ cũng là xung đột và không xóa', () async {
        final s = await seedSeries();
        await repo.updateEvent(s.copyWith(title: 'Đã đổi'));
        await expectLater(repo.applyScoped(applyScopedDelete(s, nov16, EditScope.all)), throwsA(isA<CalendarException>().having((e) => e.isConflict, 'isConflict', true)));
        expect(await _events(repo), hasLength(1));
      });

      test('phát lại cùng lệnh sau khi đã thành công: xung đột (chuỗi đã đổi) và không tạo trùng sự kiện mới', () async {
        final s = await seedSeries();
        final change = applyScopedEdit(s, nov16, editedOf(s), EditScope.thisOnly, newId: newId);
        await repo.applyScoped(change);
        await expectLater(repo.applyScoped(change), throwsA(isA<CalendarException>().having((e) => e.isConflict, 'isConflict', true)));
        expect((await _events(repo)).where((e) => e.id == 'new-0'), hasLength(1));
      });

      test('sự kiện mới có id đã tồn tại (tạo lại do phát lại) không bị ghi đè; chuỗi vẫn được cập nhật', () async {
        final s = await seedSeries();
        await repo.createEvent(_timed('new-0', title: 'Bản đã lưu trước đó'));
        await repo.applyScoped(applyScopedEdit(s, nov16, editedOf(s), EditScope.thisOnly, newId: newId));
        final all = await byId();
        expect(all['new-0']!.title, 'Bản đã lưu trước đó');
        expect(all['s']!.exdates, hasLength(1));
      });

      test('xóa chuỗi không còn tồn tại là idempotent; sửa chuỗi không còn tồn tại là lỗi (không phải conflict)', () async {
        final s = _timed('ghost', rrule: 'FREQ=WEEKLY', revision: 3);
        await repo.applyScoped(applyScopedDelete(s, nov16, EditScope.all));
        await expectLater(repo.applyScoped(applyScopedEdit(s, nov16, editedOf(s), EditScope.all, newId: newId)), throwsA(isA<CalendarException>().having((e) => e.isConflict, 'isConflict', false)));
        expect(await _events(repo), isEmpty);
      });
    });
  });
}
