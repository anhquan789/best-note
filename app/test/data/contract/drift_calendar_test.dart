import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'calendar_contract.dart';

CalendarEvent _at(String id, DateTime start, {String? rrule}) => CalendarEvent.timed(id: id, title: id, startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', rrule: rrule);

void main() {
  calendarContract('Drift', () => DriftCalendarRepository(memoryDb(), timeZone: () => 'Asia/Ho_Chi_Minh'));

  group('Drift Calendar: cửa sổ tải', () {
    final around = DateTime(2026, 11, 20); // cửa sổ: 1/9/2026 .. 28/2/2027 (như bản giả)
    late DriftCalendarRepository repo;
    setUp(() => repo = DriftCalendarRepository(memoryDb(), timeZone: () => 'Asia/Ho_Chi_Minh'));

    test('sự kiện không lặp ngoài cửa sổ không được tải, trong cửa sổ thì có', () async {
      await repo.createEvent(_at('trong', DateTime.utc(2026, 12, 5, 3)));
      await repo.createEvent(_at('truoc', DateTime.utc(2026, 6, 5, 3)));
      await repo.createEvent(_at('sau', DateTime.utc(2027, 6, 5, 3)));
      final data = await repo.load(around);
      expect(data.events.map((e) => e.id), ['trong']);
      expect(data.from, DateTime(2026, 9, 1));
      expect(data.to, DateTime(2027, 2, 28));
    });

    test('chuỗi lặp bắt đầu trước cửa sổ vẫn được tải; chuỗi lặp bắt đầu sau cửa sổ thì không', () async {
      await repo.createEvent(_at('cu', DateTime.utc(2025, 1, 6, 3), rrule: 'FREQ=WEEKLY'));
      await repo.createEvent(_at('xa', DateTime.utc(2027, 6, 7, 3), rrule: 'FREQ=WEEKLY'));
      expect((await repo.load(around)).events.map((e) => e.id), ['cu']);
    });

    test('lần lặp trải ra trong khoảng đang xem qua CalendarData.on', () async {
      await repo.createEvent(_at('cu', DateTime.utc(2026, 11, 2, 3), rrule: 'FREQ=WEEKLY'));
      final data = await repo.load(around);
      expect(data.on(DateTime(2026, 11, 23), viewerTz: 'Asia/Ho_Chi_Minh').map((e) => e.id), ['cu']);
    });
  });
}
