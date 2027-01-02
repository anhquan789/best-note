@Tags(['emulator'])
library;

import 'package:best_note/data/drift/drift_event_notes_repository.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/drift/drift_tags_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device;

/// Q164 trên Firestore Emulator: máy A tạo/sửa/xóa cả năm loại, máy B kéo về giống hệt (trang nhỏ để buộc phân trang theo con trỏ).
void main() {
  final skip = emulatorSkipReason;
  var n = 0;
  String uid() => 'ent${DateTime.now().microsecondsSinceEpoch}_${n++}';

  // Chạy hai lần: bỏ qua Rules (hành vi cổng) và với Rules THẬT (thẻ đăng nhập của người dùng; bắt lỗi quyền ở lượt đầu, thứ mà "Bearer owner" che đi).
  for (final rules in [false, true]) {
  test('hai máy: thẻ, mẫu, sự kiện (có giờ + cả ngày), việc, liên kết: tạo, sửa, xóa đều hội tụ${rules ? ' (Rules thật)' : ''}', () async {
    final u = uid();
    final store = EmulatorDocStore(asUid: rules ? u : null);
    if (rules) await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u, pageSize: 2), b = Device('B', store, uid: u, pageSize: 2);
    final tags = DriftTagsRepository(a.db, newId: () => 'g1', outbox: a.rec);
    final templates = DriftTemplatesRepository(a.db, newId: () => 'm1', outbox: a.rec, actorName: () => 'Lan');
    final links = DriftEventNotesRepository(a.db, outbox: a.rec);
    await tags.create('khan', 1);
    await templates.create('Họp', const [TemplateBlock(TemplateBlockKind.heading, 'Mục tiêu')]);
    final note = await a.create('Biên bản');
    await a.actions.setTags(note.id, ['g1']);
    await a.calendar.createEvent(CalendarEvent.timed(id: 'e1', title: 'Họp', startUtc: DateTime.utc(2026, 12, 20, 2), endUtc: DateTime.utc(2026, 12, 20, 3), tz: 'Asia/Ho_Chi_Minh'));
    await a.calendar.createEvent(CalendarEvent.allDay(id: 'e2', title: 'Lễ', startDate: DateTime.utc(2026, 12, 25), endDate: DateTime.utc(2026, 12, 25)));
    for (var i = 0; i < 3; i++) {
      await a.tasks.create(DayTask.dated(id: 'k$i', title: 'Việc $i', dueDate: DateTime.utc(2026, 12, 21 + i)));
    }
    await links.link(EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: note.id));
    await a.sync();
    await b.pull.pull();
    expect((await b.db.tags.all()).single.name, 'khan');
    expect((await b.db.templates.all()).single.blocks.single.text, 'Mục tiêu');
    expect((await b.db.notes.byId(note.id))!.tagIds, ['g1']);
    expect((await b.db.events.byId('e2'))!.startDate, DateTime.utc(2026, 12, 25));
    expect((await b.db.events.byId('e1'))!.tz, 'Asia/Ho_Chi_Minh');
    expect((await b.db.tasks.all()).map((t) => t.dueDate).toList(), [DateTime.utc(2026, 12, 21), DateTime.utc(2026, 12, 22), DateTime.utc(2026, 12, 23)]);
    expect((await b.db.eventNotes.all()).single.noteId, note.id);

    await a.calendar.updateEvent((await a.db.events.byId('e1'))!.copyWith(title: 'Họp (dời)'));
    await a.tasks.update((await a.db.tasks.byId('k0'))!.copyWith(done: true));
    await tags.update('g1', name: 'gap', colorIndex: 2);
    await templates.rename('m1', 'Họp tuần');
    await a.sync();
    await b.pull.pull();
    expect((await b.db.events.byId('e1'))!.title, 'Họp (dời)');
    expect((await b.db.tasks.byId('k0'))!.done, true);
    expect((await b.db.tags.all()).single.name, 'gap');
    expect((await b.db.templates.all()).single.name, 'Họp tuần');

    await links.unlinkEvent('e1');
    await a.calendar.deleteEvent('e1', revision: (await a.db.events.byId('e1'))!.revision);
    await tags.delete('g1');
    await templates.delete('m1');
    await a.sync();
    await b.pull.pull();
    expect(await b.db.events.byId('e1'), isNull);
    expect(await b.db.eventNotes.all(), isEmpty);
    expect(await b.db.tags.all(), isEmpty);
    expect(await b.db.templates.all(), isEmpty);
    expect(await b.db.events.byId('e2'), isNotNull);
  }, skip: skip);  }
}
