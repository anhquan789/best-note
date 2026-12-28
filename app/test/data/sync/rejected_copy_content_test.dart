import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_calendar_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

/// Q396: "Sao chép" là lối duy nhất giữ lại nội dung sự kiện, việc, mẫu bị từ chối trước khi bấm "Bỏ", nên phải lấy đủ những gì người dùng nhập.
void main() {
  late AppDatabase db;
  late RejectedResolver resolver;
  late OutboxRecorder rec;
  var seq = 0;

  setUp(() {
    db = memoryDb();
    rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op${seq++}');
    resolver = RejectedResolver(db, recorder: rec, now: () => t0, newId: () => 'n');
  });

  Future<String> rejectAll() async {
    final ops = await db.outbox.byStatus(OutboxStatus.pending);
    for (final op in ops) {
      await db.outbox.markRejected(op.opId, reason: 'permission_denied');
    }
    return ops.first.opId;
  }

  final day = DateTime.utc(2026, 3, 1);

  test('sự kiện: tiêu đề, ngày, địa điểm đều được chép, kể cả lần sửa xếp sau', () async {
    final events = DriftCalendarRepository(db, outbox: rec, timeZone: () => 'UTC');
    await events.createEvent(CalendarEvent.allDay(id: 'e', title: 'Họp', startDate: day, location: 'Phòng 1'));
    final first = await rejectAll();
    await events.updateEvent((await db.events.byId('e'))!.copyWith(location: 'Phòng 2'));

    final text = (await resolver.copyText(first))!;

    expect(text, contains('Họp'));
    expect(text, contains('2026-03-01'));
    expect(text, contains('Phòng 2'));
    expect((await resolver.load(first))!.lines, contains('Phòng 2'));
  });

  test('việc: ngày hạn được chép', () async {
    await DriftTasksRepository(db, outbox: rec, timeZone: () => 'UTC').create(DayTask.dated(id: 'k', title: 'Gửi báo giá', dueDate: day));

    final text = (await resolver.copyText(await rejectAll()))!;

    expect(text, 'Gửi báo giá\n2026-03-01');
  });

  test('mẫu: nội dung các khối được chép', () async {
    await DriftTemplatesRepository(db, newId: () => 'm', outbox: rec).create('Biên bản', const [TemplateBlock(TemplateBlockKind.paragraph, 'Người dự'), TemplateBlock(TemplateBlockKind.paragraph, 'Việc cần làm')]);

    final text = (await resolver.copyText(await rejectAll()))!;

    expect(text, startsWith('Biên bản\n'));
    expect(text, endsWith('Người dự\nViệc cần làm'));
  });
}
