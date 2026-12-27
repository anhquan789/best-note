import 'dart:convert';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart' show FirestoreRemoteGateway;
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/folder.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:best_note/core/state/prefs.dart';

/// Q351: một thư viện gần chạm mọi giới hạn của bộ nhập, xuất bằng đúng đường app dùng rồi nhập vào máy trống, so từng loại.
/// Số đo dung lượng và thời gian ghi ở docs/qa/BACKUP-ROUNDTRIP-LARGE.md.
const _notes = 9900, _trashed = 200, _events = 19900, _tasks = 19900, _templates = 490, _folders = 40, _tags = 60;
final _at = DateTime.utc(2026, 12, 1);

/// Dung lượng một ghi chú như bộ nhập đo.
int _bytes(String title, List<DocBlock> blocks) => utf8.encode(jsonEncode(documentPayload(NoteDocument(id: '', title: title, blocks: blocks)))).length;

/// Một khối dài sao cho cả ghi chú đúng bằng mức lớn nhất bộ nhập còn nhận.
List<DocBlock> _nearLimit(String title) {
  List<DocBlock> blocks(int n) => [DocBlock(id: 'big', kind: DocBlockKind.paragraph, text: 'a' * n)];
  return blocks(FirestoreRemoteGateway.noteMaxBytes - _bytes(title, blocks(0)));
}

List<DocBlock> _blocks(int i) => [
      DocBlock(id: 'h$i', kind: DocBlockKind.heading, text: 'Mục $i'),
      DocBlock(id: 'p$i', kind: DocBlockKind.paragraph, text: 'Nội dung $i 会議の議事録 "trích" \\ và 😀', highlight: i % 3),
      DocBlock(id: 'k$i', kind: DocBlockKind.task, text: 'Việc $i', done: i.isEven),
      if (i % 100 == 0) DocBlock(id: 't$i', kind: DocBlockKind.table, cells: [['a', 'b'], ['$i', '|']]),
    ];

Future<void> _seed(AppDatabase db) => db.transaction(() async {
      for (var i = 0; i < _folders; i++) {
        await db.folders.insert(Folder(id: 'f$i', name: 'Thư mục $i', count: 0, colorIndex: i % 8));
      }
      for (var i = 0; i < _tags; i++) {
        await db.tags.insert(Tag(id: 'g$i', name: 'thẻ$i', count: 0, colorIndex: i % 8));
      }
      for (var i = 0; i < _notes + _trashed; i++) {
        final title = 'Ghi chú $i';
        await db.notes.insert(NoteRecord(
          doc: NoteDocument(id: 'n$i', title: title, folderId: i % 7 == 0 ? '' : 'f${i % _folders}', blocks: i == 0 ? _nearLimit(title) : _blocks(i)),
          updatedAt: _at.subtract(Duration(minutes: i)),
          pinned: i > 0 && i <= 5,
          colorIndex: i % 8,
          tagIds: [if (i % 5 != 0) 'g${i % _tags}', if (i % 11 == 0) 'g${(i + 1) % _tags}'],
          deletedAt: i >= _notes ? _at : null,
        ));
      }
      for (var i = 0; i < _events; i++) {
        final noteId = i < _notes && i % 3 == 0 ? 'n$i' : '';
        await db.events.upsert(i % 4 == 0
            ? CalendarEvent.allDay(id: 'e$i', title: 'Sự kiện $i', startDate: DateTime.utc(2026, 1 + i % 12, 1 + i % 28), colorIndex: i % 8, noteId: noteId, rrule: i % 40 == 0 ? 'FREQ=WEEKLY' : null, location: 'Phòng ${i % 9}', reminders: i % 8 == 0 ? [10] : const [])
            : CalendarEvent.timed(id: 'e$i', title: 'Họp $i', startUtc: DateTime.utc(2026, 1 + i % 12, 1 + i % 28, i % 20), endUtc: DateTime.utc(2026, 1 + i % 12, 1 + i % 28, i % 20, 30), tz: 'Asia/Tokyo', colorIndex: i % 8, noteId: noteId, location: i.isEven ? 'https://example.test/$i' : ''));
        if (noteId.isNotEmpty) await db.eventNotes.upsert(EventNoteLink(eventId: 'e$i', occurrenceStartUtc: null, noteId: noteId));
      }
      for (var i = 0; i < _tasks; i++) {
        final linked = i < _notes && i % 2 == 0;
        await db.tasks.upsert(i % 5 == 0
            ? DayTask.timed(id: 'v$i', title: 'Hẹn $i', dueUtc: DateTime.utc(2026, 11, 1 + i % 28, i % 24), tz: 'Asia/Ho_Chi_Minh', done: i % 3 == 0, noteId: linked ? 'n$i' : '', blockId: linked && i > 0 ? 'k$i' : '', remindMinutes: 5)
            : DayTask.dated(id: 'v$i', title: 'Việc $i', dueDate: DateTime.utc(2026, 11, 1 + i % 28), done: i % 3 == 0, noteId: linked ? 'n$i' : '', blockId: linked && i > 0 ? 'k$i' : ''));
      }
      for (var i = 0; i < _templates; i++) {
        await db.templates.insert(NoteTemplate(id: 'm$i', name: 'Mẫu $i', description: 'Mô tả $i', icon: i.isEven ? 'calendar' : 'flag', colorIndex: i % 8, custom: true, blocks: const [TemplateBlock(TemplateBlockKind.heading, 'Đầu mục'), TemplateBlock(TemplateBlockKind.task, 'Việc mẫu')]));
      }
      // Thư mục và thẻ không có ghi chú nào cũng phải về đủ (Q353).
      await db.folders.insert(Folder(id: 'f-trong', name: 'Thư mục trống', count: 0, colorIndex: 4));
      await db.tags.insert(Tag(id: 'g-trong', name: 'chưadùng', count: 0, colorIndex: 2));
    });

/// Từng loại đưa về danh sách chuỗi đã sắp: bỏ mã (lúc nhập cấp mã mới), liên kết đổi thành TÊN thứ được trỏ tới.
Future<Map<String, List<String>>> _snapshot(AppDatabase db) async {
  final folders = {for (final f in await db.folders.all()) f.id: '${f.name}/${f.colorIndex}'};
  final tags = {for (final t in await db.tags.all()) t.id: '${t.name}/${t.colorIndex}'};
  final notes = await db.notes.listActive();
  final noteName = {for (final n in notes) n.id: n.doc.title};
  final blockName = {for (final n in notes) for (final b in n.doc.blocks) '${n.id}/${b.id}': b.text};
  Map<String, Object?> noIds(Map<String, Object?> m) => {...m}..removeWhere((k, _) => k == 'id' || k == 'folderId' || k == 'revision');
  return {
    'ghi chú': [
      for (final n in notes)
        jsonEncode([noIds(documentPayload(n.doc))..['blocks'] = [for (final b in documentPayload(n.doc)['blocks']! as List) noIds((b as Map).cast())], folders[n.doc.folderId], ([for (final t in n.tagIds) tags[t]!]..sort()), n.colorIndex, n.pinned, n.updatedAt.toIso8601String()])
    ]..sort(),
    'thư mục': folders.values.toList()..sort(),
    'thẻ': tags.values.toList()..sort(),
    'sự kiện': [for (final e in await db.events.all()) jsonEncode([noIds(eventPayload(e))..remove('noteId'), noteName[e.noteId]])]..sort(),
    'việc': [for (final t in await db.tasks.all()) jsonEncode([noIds(taskPayload(t))..remove('noteId')..remove('blockId'), noteName[t.noteId], blockName['${t.noteId}/${t.blockId}']])]..sort(),
    'mẫu': [for (final t in await db.templates.all()) jsonEncode([t.name, t.description, t.icon, t.colorIndex, templatePayload(t)['blocks']])]..sort(),
    'liên kết sự kiện-ghi chú': await () async {
      final events = {for (final e in await db.events.all()) e.id: e.title};
      return [for (final l in await db.eventNotes.all()) '${events[l.eventId]} → ${noteName[l.noteId]}']..sort();
    }(),
  };
}

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues({});
  final c = ProviderContainer(overrides: [useLocalDataProvider.overrideWithValue(true), sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance())]);
  addTearDown(c.dispose);
  return c;
}

Future<void> _expectEmpty(AppDatabase db) async {
  final s = await _snapshot(db);
  for (final e in s.entries) {
    expect(e.value, isEmpty, reason: 'còn ${e.key} sau lượt nhập hỏng');
  }
  expect((await db.outbox.counts()).pending, 0, reason: 'không còn thao tác chờ gửi');
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();

  test('xuất thư viện lớn rồi nhập vào máy trống: từng loại khớp; hỏng giữa chừng thì không ghi dở', () async {
    final clock = Stopwatch()..start();
    int lap() {
      final ms = clock.elapsedMilliseconds;
      clock.reset();
      return ms;
    }

    final source = await _container();
    final from = source.read(appDatabaseProvider);
    await _seed(from);
    final seedMs = lap();

    final file = await source.read(workspaceArchiveRunnerProvider)(const ExportInclude(), ExportFormat.both);
    final exportMs = lap();
    final preview = await readNoteImport(file.fileName, file.bytes);
    final readMs = lap();
    expect((preview.notes.length, preview.trashed, preview.events.length, preview.tasks.length, preview.templates.length), (_notes, _trashed, _events, _tasks, _templates));
    expect((preview.tooLarge, preview.badItems, preview.badBlocks, preview.locked), (0, 0, 0, 0));

    final target = await _container();
    final to = target.read(appDatabaseProvider);
    // Hỏng ở gần cuối (mẫu thứ 400, sau khi đã ghi mọi ghi chú, sự kiện, việc): giao dịch phải hoàn lại hết.
    await to.customStatement("CREATE TRIGGER t_hong BEFORE INSERT ON templates WHEN NEW.name = 'Mẫu 400' BEGIN SELECT RAISE(ABORT, 'hỏng giữa chừng'); END");
    await expectLater(target.read(noteImporterProvider).run(preview), throwsA(anything));
    await _expectEmpty(to);
    final failMs = lap();
    await to.customStatement('DROP TRIGGER t_hong');

    await target.read(noteImporterProvider).run(preview);
    final importMs = lap();

    final want = await _snapshot(from), got = await _snapshot(to);
    for (final kind in want.keys) {
      expect(got[kind]!.length, want[kind]!.length, reason: 'số $kind');
      expect(got[kind], want[kind], reason: kind);
    }
    expect(got['ghi chú'], hasLength(_notes), reason: 'thùng rác không nhập');
    // ignore: avoid_print
    print('PERF backup-round-trip: tệp ${file.size} byte | tạo dữ liệu $seedMs ms | xuất $exportMs ms | đọc tệp $readMs ms | nhập hỏng rồi hoàn lại $failMs ms | nhập $importMs ms');
  }, timeout: const Timeout(Duration(minutes: 15)));
}
