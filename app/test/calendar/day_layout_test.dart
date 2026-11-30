import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/features/calendar/day_layout.dart';
import 'package:flutter_test/flutter_test.dart';

const hcm = 'Asia/Ho_Chi_Minh';

CalendarEvent ev(String id, DateTime s, DateTime e, {String tz = hcm}) => CalendarEvent.timed(id: id, title: id, startUtc: utcFromWall(s, hcm), endUtc: utcFromWall(e, hcm), tz: tz);

void main() {
  final day = DateTime(2026, 10, 26);

  test('sự kiện đơn lẻ: một cột, đúng phút', () {
    final s = layoutDay([ev('a', DateTime(2026, 10, 26, 9), DateTime(2026, 10, 26, 10, 30))], day, tz: hcm);
    expect(s, hasLength(1));
    expect((s[0].startMin, s[0].endMin, s[0].column, s[0].columns), (540, 630, 0, 1));
  });

  test('sự kiện chồng nhau chia cột; sự kiện không chồng quay về một cột', () {
    final s = layoutDay([
      ev('a', DateTime(2026, 10, 26, 9), DateTime(2026, 10, 26, 11)),
      ev('b', DateTime(2026, 10, 26, 10), DateTime(2026, 10, 26, 12)),
      ev('c', DateTime(2026, 10, 26, 10, 30), DateTime(2026, 10, 26, 11, 30)),
      ev('d', DateTime(2026, 10, 26, 14), DateTime(2026, 10, 26, 15)),
    ], day, tz: hcm);
    final byId = {for (final x in s) x.event.id: x};
    expect(byId['a']!.columns, 3);
    expect({byId['a']!.column, byId['b']!.column, byId['c']!.column}, {0, 1, 2});
    expect((byId['d']!.column, byId['d']!.columns), (0, 1));
  });

  test('nối tiếp đúng giờ (kết thúc = bắt đầu) không tính là chồng', () {
    final s = layoutDay([ev('a', DateTime(2026, 10, 26, 9), DateTime(2026, 10, 26, 10)), ev('b', DateTime(2026, 10, 26, 10), DateTime(2026, 10, 26, 11))], day, tz: hcm);
    expect(s.every((x) => x.columns == 1 && x.column == 0), isTrue);
  });

  test('sự kiện rất ngắn được kéo dài tối thiểu 30 phút; sát cuối ngày không tràn quá 24:00', () {
    final s = layoutDay([ev('a', DateTime(2026, 10, 26, 9), DateTime(2026, 10, 26, 9, 5)), ev('z', DateTime(2026, 10, 26, 23, 50), DateTime(2026, 10, 26, 23, 55))], day, tz: hcm);
    final byId = {for (final x in s) x.event.id: x};
    expect(byId['a']!.endMin - byId['a']!.startMin, 30);
    expect(byId['z']!.endMin, 1440);
    expect(byId['z']!.endMin - byId['z']!.startMin, 30);
  });

  test('qua nửa đêm: mỗi ngày chỉ lấy phần của ngày đó', () {
    final e = ev('n', DateTime(2026, 10, 26, 23), DateTime(2026, 10, 27, 1));
    final d1 = layoutDay([e], day, tz: hcm).single, d2 = layoutDay([e], DateTime(2026, 10, 27), tz: hcm).single;
    expect((d1.startMin, d1.endMin), (1380, 1440));
    expect((d2.startMin, d2.endMin), (0, 60));
  });

  test('theo múi giờ người xem: 09:00 giờ Việt Nam là 21:00 hôm trước ở Bogotá', () {
    final e = ev('a', DateTime(2026, 10, 26, 9), DateTime(2026, 10, 26, 10));
    final s = layoutDay([e], DateTime(2026, 10, 25), tz: 'America/Bogota').single;
    expect(s.startMin, 21 * 60);
  });

  test('sự kiện cả ngày bị bỏ qua', () {
    expect(layoutDay([CalendarEvent.allDay(id: 'x', title: 'x', startDate: DateTime(2026, 10, 26))], day, tz: hcm), isEmpty);
  });

  // Lưới luôn 24 hàng theo GIỜ TƯỜNG (như Apple Calendar): ngày chuyển giờ mùa hè (23 hoặc 25 giờ) vẫn vẽ 24 hàng.
  // Giới hạn đã biết: khối bắc qua khoảng nhảy/lặp giờ dài hơn hoặc ngắn hơn độ dài thật (8/3: 01:30–03:30 chỉ 1 giờ thật nhưng vẽ 2 giờ).
  group('ngày chuyển giờ mùa hè (New York)', () {
    const ny = 'America/New_York';
    CalendarEvent at(String id, DateTime wallStart, DateTime wallEnd) => CalendarEvent.timed(id: id, title: id, startUtc: utcFromWall(wallStart, ny), endUtc: utcFromWall(wallEnd, ny), tz: ny);

    test('8/3/2026 (23 giờ): sự kiện sau khoảng nhảy đặt đúng theo giờ tường', () {
      final day = DateTime(2026, 3, 8);
      final s = layoutDay([at('a', DateTime(2026, 3, 8, 3, 30), DateTime(2026, 3, 8, 4, 30)), at('b', DateTime(2026, 3, 8, 1, 0), DateTime(2026, 3, 8, 1, 45))], day, tz: ny);
      final by = {for (final x in s) x.event.id: x};
      expect((by['a']!.startMin, by['a']!.endMin), (210, 270));
      expect((by['b']!.startMin, by['b']!.endMin), (60, 105));
      expect(by.values.every((x) => x.columns == 1), isTrue);
    });

    test('8/3/2026: sự kiện bắc qua khoảng nhảy 01:30–03:30 vẽ theo giờ tường (2 giờ) dù thật chỉ 1 giờ', () {
      final e = at('gap', DateTime(2026, 3, 8, 1, 30), DateTime(2026, 3, 8, 3, 30));
      expect(e.endUtc!.difference(e.startUtc!), const Duration(hours: 1));
      final s = layoutDay([e], DateTime(2026, 3, 8), tz: ny).single;
      expect((s.startMin, s.endMin), (90, 210));
    });

    test('8/3/2026: giờ nằm trong khoảng nhảy (02:30 không tồn tại) được đẩy tới sau khoảng nhảy', () {
      final s = layoutDay([at('x', DateTime(2026, 3, 8, 2, 30), DateTime(2026, 3, 8, 3, 30))], DateTime(2026, 3, 8), tz: ny).single;
      expect(s.startMin, greaterThanOrEqualTo(180));
    });

    test('1/11/2026 (25 giờ): hai sự kiện 01:30 giờ EDT và 01:30 giờ EST cùng vị trí, chia hai cột', () {
      final edt = CalendarEvent.timed(id: 'edt', title: 'edt', startUtc: DateTime.utc(2026, 11, 1, 5, 30), endUtc: DateTime.utc(2026, 11, 1, 6, 0), tz: ny);
      final est = CalendarEvent.timed(id: 'est', title: 'est', startUtc: DateTime.utc(2026, 11, 1, 6, 30), endUtc: DateTime.utc(2026, 11, 1, 7, 0), tz: ny);
      final s = layoutDay([edt, est], DateTime(2026, 11, 1), tz: ny);
      expect(s.map((x) => x.startMin).toSet(), {90});
      expect(s.every((x) => x.columns == 2), isTrue);
      expect({s[0].column, s[1].column}, {0, 1});
    });

    test('1/11/2026: sự kiện sau giờ lặp đặt đúng giờ tường; ngày hôm sau không bị lệch', () {
      final s = layoutDay([at('a', DateTime(2026, 11, 1, 3, 0), DateTime(2026, 11, 1, 4, 0))], DateTime(2026, 11, 1), tz: ny).single;
      expect((s.startMin, s.endMin), (180, 240));
      final next = layoutDay([at('b', DateTime(2026, 11, 2, 0, 0), DateTime(2026, 11, 2, 1, 0))], DateTime(2026, 11, 2), tz: ny).single;
      expect((next.startMin, next.endMin), (0, 60));
    });

    test('sự kiện qua nửa đêm trong ngày 25 giờ chỉ lấy phần thuộc ngày đang xem', () {
      final e = at('n', DateTime(2026, 10, 31, 23, 0), DateTime(2026, 11, 1, 1, 0));
      final d1 = layoutDay([e], DateTime(2026, 10, 31), tz: ny).single, d2 = layoutDay([e], DateTime(2026, 11, 1), tz: ny).single;
      expect((d1.startMin, d1.endMin), (1380, 1440));
      expect((d2.startMin, d2.endMin), (0, 60));
    });
  });
}
