import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import 'pull_engine_test.dart' show Device;

/// Q275: bỏ một giá trị (lời nhắc, giờ của việc, lặp của sự kiện) phải sang máy khác.
/// Máy chủ ghi kiểu gộp nên payload thiếu khóa thì giá trị cũ còn nguyên: phải gửi `null` tường minh.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late InMemoryDocStore store;
  late Device a, b;
  setUp(() {
    store = InMemoryDocStore();
    a = Device('A', store);
    b = Device('B', store);
  });

  DayTask timed(String id) => DayTask.timed(id: id, title: 'Gọi', dueUtc: DateTime.utc(2026, 12, 22, 8, 30), tz: 'Asia/Ho_Chi_Minh', remindMinutes: 15);

  Future<void> send() async {
    await a.sync();
    await b.pull.pull();
  }

  test('việc: bỏ lời nhắc và bỏ giờ sang máy thứ hai', () async {
    await a.tasks.create(timed('k1'));
    await a.tasks.create(timed('k2'));
    await send();
    await a.tasks.update((await a.db.tasks.byId('k1'))!.copyWith(clearRemind: true));
    await a.tasks.update((await a.db.tasks.byId('k2'))!.withoutTime('Asia/Ho_Chi_Minh'));
    await send();
    expect((await b.db.tasks.byId('k1'))!.remindMinutes, isNull);
    final k2 = (await b.db.tasks.byId('k2'))!;
    expect((k2.hasTime, k2.dueUtc, k2.tz, k2.dueDate), (false, null, null, DateTime.utc(2026, 12, 22)));
  });

  test('việc: đặt rồi bỏ lời nhắc khi chưa kịp gửi (hai thao tác gộp làm một) vẫn là bỏ', () async {
    await a.tasks.create(timed('k1'));
    await a.tasks.update((await a.db.tasks.byId('k1'))!.copyWith(clearRemind: true));
    await send();
    expect((await b.db.tasks.byId('k1'))!.remindMinutes, isNull);
  });

  test('sự kiện: tắt lặp sang máy thứ hai', () async {
    CalendarEvent event({String? rrule, int revision = 0}) => CalendarEvent.timed(
        id: 'e1', title: 'Họp', startUtc: DateTime.utc(2026, 12, 21, 2), endUtc: DateTime.utc(2026, 12, 21, 3), tz: 'Asia/Tokyo', rrule: rrule, revision: revision);
    await a.calendar.createEvent(event(rrule: 'FREQ=WEEKLY'));
    await send();
    expect((await b.db.events.byId('e1'))!.isRecurring, isTrue);
    await a.calendar.updateEvent(event(revision: (await a.db.events.byId('e1'))!.revision));
    await send();
    expect((await b.db.events.byId('e1'))!.rrule, isNull);
  });
}
