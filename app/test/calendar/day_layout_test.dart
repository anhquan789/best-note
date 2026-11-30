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
}
