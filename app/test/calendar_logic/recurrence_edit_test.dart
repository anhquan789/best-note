import 'package:best_note/core/utils/rrule.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';

CalendarEvent series(String rule, {String id = 's', String title = 'Họp tuần', String tz = vn, DateTime? start, int revision = 4, List<DateTime> ex = const [], Duration len = const Duration(hours: 1)}) {
  final s = start ?? DateTime.utc(2026, 11, 2, 2); // thứ Hai 02/11/2026 09:00 giờ Việt Nam
  return CalendarEvent.timed(id: id, title: title, startUtc: s, endUtc: s.add(len), tz: tz, rrule: rule, exdates: ex, revision: revision);
}

/// Mọi lần xảy ra (UTC bắt đầu) của một sự kiện trong 1 năm, dùng bộ tính RRULE thật.
List<DateTime> occ(CalendarEvent e) {
  if (!e.isRecurring) return [e.startUtc!];
  return expandTimed(RRule.parse(e.rrule!), startUtc: e.startUtc!, tz: e.tz!, fromUtc: DateTime.utc(2026, 1, 1), toUtc: DateTime.utc(2027, 12, 31), exdates: e.exdates);
}

String ids() => 'n';

void main() {
  var n = 0;
  setUp(() => n = 0);
  String newId() => 'new-${n++}';
  final nov16 = DateTime.utc(2026, 11, 16, 2); // lần thứ 3 của chuỗi hằng tuần

  CalendarEvent edited(CalendarEvent s, {String? title, DateTime? start, Duration? len, String? rrule, int? color}) => CalendarEvent.timed(
        id: s.id,
        title: title ?? s.title,
        startUtc: start ?? nov16,
        endUtc: (start ?? nov16).add(len ?? const Duration(hours: 1)),
        tz: s.tz!,
        colorIndex: color ?? s.colorIndex,
        rrule: rrule ?? s.rrule,
        exdates: s.exdates,
        revision: s.revision,
      );

  group('sửa "chỉ lần này"', () {
    test('chuỗi bị loại đúng lần đó (EXDATE) và có thêm MỘT sự kiện đơn lẻ mới (id mới) mang chỗ sửa', () {
      final s = series('FREQ=WEEKLY');
      final c = applyScopedEdit(s, nov16, edited(s, title: 'Họp dời', start: DateTime.utc(2026, 11, 16, 4)), EditScope.thisOnly, newId: newId);
      expect(c.upserts.length, 2);
      final root = c.upserts.firstWhere((e) => e.id == 's');
      final one = c.upserts.firstWhere((e) => e.id == 'new-0');
      expect(root.exdates.map((d) => d.toUtc()), contains(nov16));
      expect(root.rrule, 'FREQ=WEEKLY');
      expect((one.title, one.isRecurring, one.startUtc), ('Họp dời', false, DateTime.utc(2026, 11, 16, 4)));
      expect(occ(root).any((d) => d.isAtSameMomentAs(nov16)), isFalse, reason: 'lần cũ không còn trong chuỗi');
      expect(occ(root).length, occ(s).length - 1);
    });

    test('báo revision của chuỗi người dùng đã thấy (để lưu so sánh-và-đặt); sự kiện đơn lẻ mới bắt đầu từ revision 0', () {
      final s = series('FREQ=WEEKLY', revision: 4);
      final c = applyScopedEdit(s, nov16, edited(s, title: 'x'), EditScope.thisOnly, newId: newId);
      expect(c.seriesId, 's');
      expect(c.seriesBaseRevision, 4);
      expect(c.upserts.firstWhere((e) => e.id == 'new-0').revision, 0);
    });

    test('sự kiện KHÔNG lặp: sửa thẳng sự kiện (không tạo ngoại lệ, giữ id)', () {
      final one = CalendarEvent.timed(id: 'x', title: 'Họp', startUtc: nov16, endUtc: nov16.add(const Duration(hours: 1)), tz: vn, revision: 2);
      final c = applyScopedEdit(one, nov16, edited(one, title: 'Mới'), EditScope.thisOnly, newId: newId);
      expect(c.upserts.map((e) => (e.id, e.title)), [('x', 'Mới')]);
      expect(c.deletes, isEmpty);
    });

    test('sửa chỉ lần này hai lần liên tiếp ở hai lần khác nhau: hai ngoại lệ độc lập, chuỗi loại cả hai', () {
      final s = series('FREQ=WEEKLY');
      final first = applyScopedEdit(s, nov16, edited(s, title: 'A'), EditScope.thisOnly, newId: newId);
      final root1 = first.upserts.firstWhere((e) => e.id == 's');
      final nov23 = DateTime.utc(2026, 11, 23, 2);
      final second = applyScopedEdit(root1, nov23, edited(root1, title: 'B', start: nov23), EditScope.thisOnly, newId: newId);
      final root2 = second.upserts.firstWhere((e) => e.id == 's');
      expect(root2.exdates.length, 2);
      expect(second.upserts.firstWhere((e) => e.id != 's').id, 'new-1');
    });
  });

  group('sửa "từ lần này trở đi"', () {
    test('chuỗi cũ bị cắt (UNTIL = trước lần này), chuỗi mới (id mới) bắt đầu từ lần này mang chỗ sửa; hợp hai chuỗi khớp chuỗi gốc về ngày', () {
      final s = series('FREQ=WEEKLY;COUNT=8');
      final c = applyScopedEdit(s, nov16, edited(s, title: 'Họp mới', start: DateTime.utc(2026, 11, 16, 3)), EditScope.thisAndFollowing, newId: newId);
      final old = c.upserts.firstWhere((e) => e.id == 's'), fresh = c.upserts.firstWhere((e) => e.id == 'new-0');
      expect(old.title, 'Họp tuần');
      expect(fresh.title, 'Họp mới');
      final oldDays = occ(old), freshDays = occ(fresh);
      expect(oldDays.every((d) => d.isBefore(nov16)), isTrue);
      expect(freshDays.first, DateTime.utc(2026, 11, 16, 3));
      expect(oldDays.length + freshDays.length, 8, reason: 'tổng số lần không đổi');
      expect(oldDays.length, 2);
    });

    test('COUNT được chia: chuỗi cũ giữ số lần trước điểm cắt, chuỗi mới nhận phần còn lại', () {
      final s = series('FREQ=DAILY;COUNT=10', start: DateTime.utc(2026, 11, 2, 2));
      final cut = DateTime.utc(2026, 11, 6, 2); // lần thứ 5
      final c = applyScopedEdit(s, cut, edited(s, start: cut, title: 'Mới'), EditScope.thisAndFollowing, newId: newId);
      final old = c.upserts.firstWhere((e) => e.id == 's'), fresh = c.upserts.firstWhere((e) => e.id == 'new-0');
      expect(occ(old).length, 4);
      expect(occ(fresh).length, 6);
    });

    test('UNTIL gốc được giữ cho chuỗi mới; chuỗi cũ kết thúc ngay trước điểm cắt', () {
      final s = series('FREQ=WEEKLY;UNTIL=20261231T235959Z');
      final c = applyScopedEdit(s, nov16, edited(s, title: 'Mới'), EditScope.thisAndFollowing, newId: newId);
      final fresh = c.upserts.firstWhere((e) => e.id == 'new-0');
      expect(occ(fresh).last.isBefore(DateTime.utc(2027, 1, 1)), isTrue);
      expect(occ(fresh).length, greaterThan(5));
      expect(occ(c.upserts.firstWhere((e) => e.id == 's')).last.isBefore(nov16), isTrue);
    });

    test('EXDATE được chia theo điểm cắt: loại trước điểm cắt ở lại chuỗi cũ, loại từ điểm cắt trở đi chuyển sang chuỗi mới', () {
      final before = DateTime.utc(2026, 11, 9, 2), after = DateTime.utc(2026, 11, 30, 2);
      final s = series('FREQ=WEEKLY;COUNT=8', ex: [before, after]);
      final c = applyScopedEdit(s, nov16, edited(s, title: 'Mới'), EditScope.thisAndFollowing, newId: newId);
      final old = c.upserts.firstWhere((e) => e.id == 's'), fresh = c.upserts.firstWhere((e) => e.id == 'new-0');
      expect(old.exdates.map((d) => d.toUtc()), [before]);
      expect(fresh.exdates.map((d) => d.toUtc()), [after]);
    });

    test('điểm cắt là LẦN ĐẦU của chuỗi: tương đương sửa tất cả (sửa chuỗi tại chỗ, giữ id, không tạo chuỗi mới)', () {
      final s = series('FREQ=WEEKLY');
      final first = s.startUtc!;
      final c = applyScopedEdit(s, first, edited(s, title: 'Đổi tên', start: first), EditScope.thisAndFollowing, newId: newId);
      expect(c.upserts.map((e) => (e.id, e.title)), [('s', 'Đổi tên')]);
    });

    test('từ lần này trở đi mà đặt KHÔNG lặp: chuỗi cũ bị cắt, từ điểm cắt là một sự kiện đơn (không luật, không EXDATE)', () {
      final s = series('FREQ=WEEKLY;COUNT=8', ex: [DateTime.utc(2026, 11, 30, 2)]);
      final e = CalendarEvent.timed(id: s.id, title: 'Chỉ một lần', startUtc: nov16, endUtc: nov16.add(const Duration(hours: 1)), tz: s.tz!, revision: s.revision);
      final c = applyScopedEdit(s, nov16, e, EditScope.thisAndFollowing, newId: newId);
      final fresh = c.upserts.firstWhere((x) => x.id == 'new-0');
      expect(fresh.rrule, isNull);
      expect(fresh.exdates, isEmpty);
      expect(occ(c.upserts.firstWhere((x) => x.id == 's')).every((d) => d.isBefore(nov16)), isTrue);
    });

    test('đổi luật lặp ở chuỗi mới (ví dụ sang hằng ngày) mà chuỗi cũ giữ luật cũ', () {
      final s = series('FREQ=WEEKLY');
      final c = applyScopedEdit(s, nov16, edited(s, rrule: 'FREQ=DAILY;COUNT=3'), EditScope.thisAndFollowing, newId: newId);
      expect(c.upserts.firstWhere((e) => e.id == 'new-0').rrule, 'FREQ=DAILY;COUNT=3');
      expect(c.upserts.firstWhere((e) => e.id == 's').rrule, contains('FREQ=WEEKLY'));
    });

    test('giờ mùa hè: chuỗi New York cắt giữa hai phía 1/11/2026 giữ giờ tường 09:00 ở cả hai chuỗi', () {
      final s = series('FREQ=WEEKLY;BYDAY=FR', tz: 'America/New_York', start: DateTime.utc(2026, 10, 23, 13)); // 09:00 EDT
      final cut = DateTime.utc(2026, 11, 6, 14); // 09:00 EST
      final c = applyScopedEdit(s, cut, edited(s, start: cut, title: 'Mới'), EditScope.thisAndFollowing, newId: newId);
      expect(occ(c.upserts.firstWhere((e) => e.id == 's')).last, DateTime.utc(2026, 10, 30, 13));
      expect(occ(c.upserts.firstWhere((e) => e.id == 'new-0')).first, DateTime.utc(2026, 11, 6, 14));
    });
  });

  group('sửa "tất cả"', () {
    test('đổi tên/màu áp dụng cho chuỗi gốc, giữ id và ngày bắt đầu gốc', () {
      final s = series('FREQ=WEEKLY');
      final c = applyScopedEdit(s, nov16, edited(s, title: 'Tên mới', color: 5), EditScope.all, newId: newId);
      final r = c.upserts.single;
      expect((r.id, r.title, r.colorIndex, r.startUtc), ('s', 'Tên mới', 5, s.startUtc));
      expect(c.seriesBaseRevision, 4);
    });

    test('đổi GIỜ từ một lần: cả chuỗi đổi giờ tường (giữ ngày bắt đầu gốc) và độ dài; EXDATE được dời theo giờ mới để vẫn khớp', () {
      final skip = DateTime.utc(2026, 11, 9, 2);
      final s = series('FREQ=WEEKLY', ex: [skip]);
      final c = applyScopedEdit(s, nov16, edited(s, start: DateTime.utc(2026, 11, 16, 4), len: const Duration(minutes: 90)), EditScope.all, newId: newId);
      final r = c.upserts.single;
      expect(r.startUtc, DateTime.utc(2026, 11, 2, 4), reason: '09:00 → 11:00 giờ Việt Nam, vẫn ngày 02/11');
      expect(r.endUtc!.difference(r.startUtc!), const Duration(minutes: 90));
      expect(r.exdates.map((d) => d.toUtc()), [DateTime.utc(2026, 11, 9, 4)]);
      expect(occ(r).any((d) => d.isAtSameMomentAs(DateTime.utc(2026, 11, 9, 4))), isFalse);
    });

    test('đặt về KHÔNG lặp (edited.rrule null): chuỗi gốc thành sự kiện đơn, bỏ luật và các lần bị loại', () {
      final s = series('FREQ=WEEKLY', ex: [DateTime.utc(2026, 11, 9, 2)]);
      final e = CalendarEvent.timed(id: s.id, title: s.title, startUtc: nov16, endUtc: nov16.add(const Duration(hours: 1)), tz: s.tz!, revision: s.revision);
      final r = applyScopedEdit(s, nov16, e, EditScope.all, newId: newId).upserts.single;
      expect(r.rrule, isNull);
      expect(r.exdates, isEmpty);
      expect(r.id, 's');
    });

    test('đổi luật lặp được áp dụng cho chuỗi gốc', () {
      final s = series('FREQ=WEEKLY');
      final c = applyScopedEdit(s, nov16, edited(s, rrule: 'FREQ=WEEKLY;BYDAY=MO,WE'), EditScope.all, newId: newId);
      expect(c.upserts.single.rrule, 'FREQ=WEEKLY;BYDAY=MO,WE');
    });
  });

  group('xóa theo phạm vi', () {
    test('chỉ lần này: thêm EXDATE vào chuỗi, không xóa gì', () {
      final s = series('FREQ=WEEKLY');
      final c = applyScopedDelete(s, nov16, EditScope.thisOnly);
      expect(c.deletes, isEmpty);
      expect(c.upserts.single.exdates.map((d) => d.toUtc()), contains(nov16));
      expect(c.seriesBaseRevision, 4);
    });

    test('từ lần này trở đi: cắt chuỗi (không còn lần nào từ điểm cắt); là lần đầu thì xóa cả chuỗi', () {
      final s = series('FREQ=WEEKLY');
      final c = applyScopedDelete(s, nov16, EditScope.thisAndFollowing);
      expect(c.deletes, isEmpty);
      expect(occ(c.upserts.single).every((d) => d.isBefore(nov16)), isTrue);
      final first = applyScopedDelete(s, s.startUtc!, EditScope.thisAndFollowing);
      expect(first.deletes, ['s']);
      expect(first.upserts, isEmpty);
    });

    test('COUNT khi cắt: chuỗi giữ đúng số lần trước điểm cắt', () {
      final s = series('FREQ=DAILY;COUNT=10');
      final c = applyScopedDelete(s, DateTime.utc(2026, 11, 6, 2), EditScope.thisAndFollowing);
      expect(occ(c.upserts.single).length, 4);
    });

    test('tất cả: xóa chuỗi; sự kiện không lặp: xóa thẳng với mọi phạm vi', () {
      final s = series('FREQ=WEEKLY');
      expect(applyScopedDelete(s, nov16, EditScope.all).deletes, ['s']);
      final one = CalendarEvent.timed(id: 'x', title: 'Họp', startUtc: nov16, endUtc: nov16.add(const Duration(hours: 1)), tz: vn);
      for (final scope in EditScope.values) {
        expect(applyScopedDelete(one, nov16, scope).deletes, ['x'], reason: scope.name);
      }
    });
  });

  group('sự kiện cả ngày', () {
    CalendarEvent allDay(String rule) => CalendarEvent.allDay(id: 'a', title: 'Sinh nhật', startDate: DateTime.utc(2026, 11, 2), rrule: rule, revision: 1);
    List<DateTime> days(CalendarEvent e) => expandDates(RRule.parse(e.rrule!), startDate: e.startDate!, fromDay: DateTime.utc(2026, 1, 1), toDay: DateTime.utc(2027, 12, 31), exdates: e.exdates);

    test('từ lần này trở đi: chuỗi cũ kết thúc trước ngày cắt, chuỗi mới bắt đầu từ ngày cắt', () {
      final s = allDay('FREQ=DAILY;COUNT=10');
      final cut = DateTime.utc(2026, 11, 6);
      final edit = CalendarEvent.allDay(id: 'a', title: 'Mới', startDate: cut, rrule: 'FREQ=DAILY;COUNT=10', revision: 1);
      final c = applyScopedEdit(s, cut, edit, EditScope.thisAndFollowing, newId: newId);
      expect(days(c.upserts.firstWhere((e) => e.id == 'a')).length, 4);
      expect(days(c.upserts.firstWhere((e) => e.id == 'new-0')).length, 6);
    });

    test('tất cả: đổi tên/độ dài chuỗi cả ngày tại chỗ; đặt không lặp bỏ luật và EXDATE', () {
      final s = CalendarEvent.allDay(id: 'a', title: 'Sinh nhật', startDate: DateTime.utc(2026, 11, 2), rrule: 'FREQ=DAILY;COUNT=10', exdates: [DateTime.utc(2026, 11, 4)], revision: 1);
      final e = CalendarEvent.allDay(id: 'a', title: 'Mới', startDate: DateTime.utc(2026, 11, 6), endDate: DateTime.utc(2026, 11, 7), rrule: 'FREQ=DAILY;COUNT=10', revision: 1);
      final r = applyScopedEdit(s, DateTime.utc(2026, 11, 6), e, EditScope.all, newId: newId).upserts.single;
      expect((r.title, r.startDate, r.endDate), ('Mới', DateTime.utc(2026, 11, 2), DateTime.utc(2026, 11, 3)));
      expect(r.exdates.length, 1);
      final none = CalendarEvent.allDay(id: 'a', title: 'Mới', startDate: DateTime.utc(2026, 11, 6), revision: 1);
      final c = applyScopedEdit(s, DateTime.utc(2026, 11, 6), none, EditScope.all, newId: newId).upserts.single;
      expect(c.rrule, isNull);
      expect(c.exdates, isEmpty);
    });

    test('chỉ lần này: EXDATE kiểu ngày và sự kiện đơn lẻ cả ngày', () {
      final s = allDay('FREQ=DAILY;COUNT=10');
      final cut = DateTime.utc(2026, 11, 6);
      final edit = CalendarEvent.allDay(id: 'a', title: 'Lần này', startDate: DateTime.utc(2026, 11, 7), rrule: 'FREQ=DAILY;COUNT=10', revision: 1);
      final c = applyScopedEdit(s, cut, edit, EditScope.thisOnly, newId: newId);
      final one = c.upserts.firstWhere((e) => e.id == 'new-0');
      expect((one.allDay, one.startDate, one.isRecurring), (true, DateTime.utc(2026, 11, 7), false));
      expect(c.upserts.firstWhere((e) => e.id == 'a').exdates.map((d) => d.toUtc()), contains(cut));
    });
  });

  test('không sửa đối tượng đầu vào (bất biến)', () {
    final s = series('FREQ=WEEKLY;COUNT=8', ex: [DateTime.utc(2026, 11, 30, 2)]);
    applyScopedEdit(s, nov16, edited(s, title: 'x'), EditScope.thisAndFollowing, newId: newId);
    applyScopedDelete(s, nov16, EditScope.thisOnly);
    expect((s.rrule, s.exdates.length, s.title), ('FREQ=WEEKLY;COUNT=8', 1, 'Họp tuần'));
  });
}
