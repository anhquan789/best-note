import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/meeting/meeting_marks.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/providers/meeting_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart' show CalendarException;
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Q327: tạo hoặc gắn lại ghi chú của sự kiện ghi nhiều bảng; đứt ở lần ghi sau thì lần trước không được ở lại.
/// Chặn cả lệnh xóa ghi chú để việc "bỏ ghi chú vừa tạo" không chạy được, như khi app bị tắt giữa hai lần ghi.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final now = DateTime(2026, 12, 20, 9);
  final start = DateTime.utc(2026, 12, 21, 3);
  late AppDatabase db;
  late ProviderContainer c;

  CalendarEvent event(String id, {String? rrule}) => CalendarEvent.timed(id: id, title: id, startUtc: start, endUtc: start.add(const Duration(hours: 1)), tz: 'UTC', rrule: rrule);

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(db.close);
    await db.events.upsert(event('series', rrule: 'FREQ=WEEKLY'));
    await db.events.upsert(event('single'));
    c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(_Owner.new),
      currentUserIdProvider.overrideWithValue('u1'),
      clockProvider.overrideWithValue(() => now),
      baseDatabaseProvider.overrideWithValue(db),
      appDatabaseProvider.overrideWithValue(db),
    ]);
    addTearDown(c.dispose);
    c.listen(calendarProvider, (_, _) {});
    c.listen(eventNotesProvider, (_, _) {});
    await c.read(calendarProvider.future);
    await c.read(eventNotesProvider.future);
  });

  Future<void> block(String when) => db.customStatement("CREATE TRIGGER t_${when.hashCode.abs()} BEFORE $when BEGIN SELECT RAISE(ABORT, 'x'); END");
  Future<void> unblock() async {
    for (final r in await db.raw("SELECT name FROM sqlite_master WHERE type = 'trigger' AND name LIKE 't\\_%' ESCAPE '\\'")) {
      await db.customStatement('DROP TRIGGER ${r['name']}');
    }
  }

  Future<(int, int, List<String>)> state() async => (
        (await db.raw('SELECT id FROM notes')).length,
        (await db.raw('SELECT seq FROM outbox')).length,
        [for (final r in await db.raw('SELECT event_id, note_id FROM event_notes ORDER BY event_id')) '${r['event_id']}:${r['note_id']}'],
      );

  Future<void> expectUnchanged(Future<void> Function() run, {int notes = 0, List<String> links = const []}) async {
    await expectLater(run(), throwsA(anything));
    final s = await state();
    expect(s.$1, notes, reason: 'số ghi chú');
    expect(s.$2, 0, reason: 'không còn thao tác chờ gửi');
    expect(s.$3, links, reason: 'liên kết');
  }

  test('tạo ghi chú cho một buổi của chuỗi: gắn hỏng thì không còn ghi chú mồ côi, làm lại được', () async {
    await block('INSERT ON event_notes');
    await block('DELETE ON notes');
    Future<void> run() => c.read(createSessionNoteProvider)('series', start);
    await expectUnchanged(run);
    await unblock();
    await run();
    final s = await state();
    expect((s.$1, s.$3.length), (1, 1));
  });

  test('ghi nhanh cuộc họp một lần: sửa sự kiện hỏng thì không còn ghi chú mồ côi, làm lại được', () async {
    await block('UPDATE ON events');
    await block('INSERT ON events');
    await block('DELETE ON notes');
    final e = c.read(calendarProvider).requireValue.eventById('single')!;
    Future<void> run() => c.read(meetingQuickNoteProvider)(MeetingEntry(event: e, day: DateTime(2026, 12, 21), noteId: null, mark: MeetingMark.upcoming), 'chốt giá');
    await expectUnchanged(run);
    await unblock();
    await run();
    expect((await state()).$1, 1);
    expect((await db.events.byId('single'))!.noteId, isNotEmpty);
  });

  Future<void> orphanedLink() async {
    await db.notes.insert(NoteRecord(doc: const NoteDocument(id: 'n', title: 'n', revision: 1, blocks: []), updatedAt: now.toUtc(), authorId: 'u1'));
    await db.eventNotes.upsert(const EventNoteLink(eventId: 'gone', occurrenceStartUtc: null, noteId: 'n'));
    c.invalidate(eventNotesProvider);
    await c.read(eventNotesProvider.future);
  }

  test('gắn sang chuỗi khác hỏng ở bước gắn: liên kết cũ còn nguyên', () async {
    await orphanedLink();
    await block('INSERT ON event_notes');
    Future<void> run() => c.read(attachNoteToEventProvider)('n', 'series');
    await expectUnchanged(run, notes: 1, links: ['gone:n']);
    expect((await c.read(eventNotesProvider.future)).map((l) => l.eventId), ['gone'], reason: 'màn hình khớp dữ liệu');
    await unblock();
    await run();
    expect((await state()).$3, ['series:n']);
  });

  test('gắn sang sự kiện một lần hỏng ở bước sửa sự kiện: liên kết cũ còn nguyên', () async {
    await orphanedLink();
    await block('UPDATE ON events');
    await block('INSERT ON events');
    await expectUnchanged(() => c.read(attachNoteToEventProvider)('n', 'single'), notes: 1, links: ['gone:n']);
  });

  test('hỏng ở bước hoàn tất giao dịch (hết chỗ...): lỗi vẫn là loại mà màn hình bắt được, không để lại gì, làm lại được', () async {
    // Khóa ngoài kiểm lúc COMMIT: mọi lần ghi đều qua, chỉ bước hoàn tất hỏng.
    await db.customStatement('CREATE TABLE t_cha (id INTEGER PRIMARY KEY)');
    await db.customStatement('CREATE TABLE t_con (x INTEGER REFERENCES t_cha(id) DEFERRABLE INITIALLY DEFERRED)');
    await db.customStatement('CREATE TRIGGER t_commit AFTER INSERT ON notes BEGIN INSERT INTO t_con VALUES (1); END');
    final e = c.read(calendarProvider).requireValue.eventById('single')!;
    Future<void> quick() => c.read(meetingQuickNoteProvider)(MeetingEntry(event: e, day: DateTime(2026, 12, 21), noteId: null, mark: MeetingMark.upcoming), 'chốt giá');
    await expectLater(quick(), throwsA(isA<CalendarException>()));
    await expectLater(c.read(createSessionNoteProvider)('series', start), throwsA(isA<CalendarException>()));
    expect(await state(), isA<(int, int, List<String>)>().having((s) => (s.$1, s.$2, s.$3.length), 'ghi chú, hàng đợi, liên kết', (0, 0, 0)));
    expect((await c.read(eventNotesProvider.future)), isEmpty, reason: 'màn hình khớp dữ liệu');
    await Future<void>.delayed(const Duration(milliseconds: 100)); // lịch đọc lại lặng lẽ
    expect(c.read(calendarProvider).requireValue.eventById('single')!.noteId, isEmpty, reason: 'màn hình khớp dữ liệu');
    await db.customStatement('DROP TRIGGER t_commit');
    await quick();
    expect((await state()).$1, 1);
  });
}
