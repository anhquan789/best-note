import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/fake/fake_event_notes_repository.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/features/calendar/meeting_series_page.dart';
import 'package:best_note/features/editor/event_deleted_card.dart';
import 'package:best_note/features/editor/event_previous_page.dart';
import 'package:best_note/features/editor/event_series_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

const vn = 'Asia/Ho_Chi_Minh';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Locks extends NoteLockSettingsNotifier {
  _Locks(this.m);
  final Map<String, NoteLockSettings> m;
  @override
  Map<String, NoteLockSettings> build() => m;
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class _Cal implements CalendarRepository {
  _Cal(this.events);
  final List<CalendarEvent> events;
  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: events, from: DateTime(2026, 1, 1), to: DateTime(2027, 6, 30));
  @override
  Future<CalendarEvent> createEvent(CalendarEvent d) async => d;
  @override
  Future<CalendarEvent> updateEvent(CalendarEvent e) async => e;
  @override
  Future<void> deleteEvent(String id, {required int revision}) async {}
  @override
  Future<List<CalendarEvent>> applyScoped(ScopedChange change) => throw UnimplementedError();
}

class _Notes implements NotesRepository {
  @override
  Future<NotesSnapshot> loadNotes() async => const NotesSnapshot(notes: []);
}

class _Docs implements NoteDocumentsRepository {
  _Docs(this.docs, {this.failFor = const {}});
  final Map<String, NoteDocument> docs;
  final Set<String> failFor;
  final created = <NoteDocument>[];
  final loads = <String>[];
  final saved = <NoteDocument>[];
  @override
  Future<NoteDocument> load(String id) async {
    loads.add(id);
    if (failFor.contains(id)) throw const DocumentException('mất mạng');
    return docs[id] ?? (throw const DocumentException('không có'));
  }

  @override
  Future<NoteDocument> create(NoteDocument d) async {
    created.add(d);
    docs[d.id] = d;
    return d;
  }

  @override
  Future<NoteDocument> save(NoteDocument d) async {
    final out = d.copyWith(revision: d.revision + 1);
    saved.add(out);
    docs[d.id] = out;
    return out;
  }

  @override
  Future<void> discard(String id) async => docs.remove(id);
}

DateTime fri(int n) => DateTime.utc(2026, 10, 2 + 7 * (n - 1), 2);
final weekly = CalendarEvent.timed(id: 'e1', title: 'Họp tuần sản phẩm', startUtc: fri(1), endUtc: fri(1).add(const Duration(hours: 1)), tz: vn, rrule: 'FREQ=WEEKLY;BYDAY=FR', attendees: const ['u2']);
final plain = CalendarEvent.timed(id: 'e9', title: 'Phỏng vấn', startUtc: DateTime.utc(2026, 11, 3, 3), endUtc: DateTime.utc(2026, 11, 3, 4), tz: vn);

NoteDocument d(String id, String title, List<DocBlock> b) => NoteDocument(id: id, title: title, revision: 1, blocks: b);
DocBlock task(String id, String text, {bool done = false}) => DocBlock(id: id, kind: DocBlockKind.task, text: text, done: done);

late GoRouter router;
// ignore: library_private_types_in_public_api
late _Docs docs;
late FakeEventNotesRepository links;
late ProviderContainer container;

Future<void> pump(
  WidgetTester tester, {
  required Widget page,
  List<CalendarEvent>? events,
  Map<String, NoteDocument>? notes,
  List<EventNoteLink> seed = const [],
  WorkspaceRole role = WorkspaceRole.owner,
  bool offline = false,
  Set<String> failFor = const {},
  Map<String, NoteLockSettings> locks = const {},
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  docs = _Docs(notes ?? {}, failFor: failFor);
  links = FakeEventNotesRepository();
  for (final l in seed) {
    await links.link(l);
  }
  router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
    GoRoute(path: '/page', builder: (_, _) => Scaffold(body: page)),
    GoRoute(path: '/notes/edit/:id', builder: (_, s) => Scaffold(body: Text('NOTE ${s.pathParameters['id']}'))),
    GoRoute(path: '/notes/edit/:id/series', builder: (_, s) => Text('SERIES ${s.pathParameters['id']}')),
  ]);
  addTearDown(router.dispose);
  container = ProviderContainer(overrides: [
    calendarRepositoryProvider.overrideWithValue(_Cal(events ?? [weekly, plain])),
    eventNotesRepositoryProvider.overrideWithValue(links),
    noteDocumentsRepositoryProvider.overrideWithValue(docs),
    notesRepositoryProvider.overrideWithValue(_Notes()),
    clockProvider.overrideWithValue(() => DateTime(2026, 10, 20, 10)),
    currentRoleProvider.overrideWith(() => _Role(role)),
    offlineProvider.overrideWith(() => _Offline(offline)),
    noteLockSettingsProvider.overrideWith(() => _Locks(locks)),
  ]);
  addTearDown(container.dispose);
  container.listen(calendarProvider, (_, _) {});
  container.listen(eventNotesProvider, (_, _) {});
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), routerConfig: router),
  ));
  router.push('/page');
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<void> tapKey(WidgetTester tester, String k) async {
  final f = find.byKey(Key(k));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  setUpAll(loadTestFonts);

  final seed = [EventNoteLink(eventId: 'e1', occurrenceStartUtc: fri(3), noteId: 'n3'), EventNoteLink(eventId: 'e1', occurrenceStartUtc: fri(2), noteId: 'n2')];
  final notes = {
    'n2': d('n2', 'Họp tuần · 09/10/2026', [task('a', 'Gửi báo giá'), task('b', 'Đặt phòng', done: true), task('c', 'Chốt ngân sách')]),
    'n3': d('n3', 'Họp tuần · 16/10/2026', [task('x', 'gửi báo giá'), const DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'nội dung')]),
  };

  group('SCR-EVN-SERIES / SCR-MEET-SERIES: các lần họp', () {
    testWidgets('liệt kê các lần: đã họp, sắp tới; mở ghi chú có sẵn; đánh dấu ghi chú đang xem', (tester) async {
      await pump(tester, page: const EventNoteSeriesPage(noteId: 'n3'), seed: seed, notes: notes);
      expect(find.byKey(const Key('series-title')), findsOneWidget);
      expect(find.text('Họp tuần sản phẩm'), findsOneWidget);
      expect(find.textContaining('lần đã họp'), findsOneWidget);
      expect(find.byKey(const Key('series-open-2')), findsOneWidget);
      expect(find.byKey(const Key('series-open-3')), findsOneWidget);
      expect(find.byKey(const Key('series-create-1')), findsOneWidget, reason: 'lần 1 đã họp mà chưa có ghi chú');
      expect(find.descendant(of: find.byKey(const Key('series-row-3')), matching: find.text('Ghi chú này')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('series-row-4')), matching: find.text('Sắp tới')), findsOneWidget);
      await tapKey(tester, 'series-open-2');
      expect(find.text('NOTE n2'), findsOneWidget);
    });

    testWidgets('tạo ghi chú cho một lần chưa có: tạo, gắn đúng lần, mang việc chưa xong của lần trước, rồi mở', (tester) async {
      await pump(tester, page: const EventNoteSeriesPage(noteId: 'n3'), seed: seed, notes: notes);
      await tapKey(tester, 'series-create-4');
      expect(docs.created.length, 1);
      expect(docs.created.single.blocks.any((b) => b.kind == DocBlockKind.heading && b.text == carryHeading), isTrue);
      expect(docs.created.single.blocks.where((b) => b.kind == DocBlockKind.task).map((b) => b.text), contains('gửi báo giá'), reason: 'việc chưa xong của lần 3 (n3) được mang sang lần 4');
      final l = await links.load();
      expect(l.any((x) => x.eventId == 'e1' && x.occurrenceStartUtc == fri(4) && x.noteId == docs.created.single.id), isTrue);
      expect(find.textContaining('NOTE '), findsOneWidget);
    });

    testWidgets('người chỉ xem: không có nút tạo, ghi "Chưa có ghi chú"', (tester) async {
      await pump(tester, page: const EventNoteSeriesPage(noteId: 'n3'), seed: seed, notes: notes, role: WorkspaceRole.viewer);
      expect(find.byKey(const Key('series-create-1')), findsNothing);
      expect(find.byKey(const Key('series-none-1')), findsOneWidget);
      expect(find.byKey(const Key('series-open-3')), findsOneWidget);
    });

    testWidgets('ngoại tuyến: có biển báo; vẫn tạo được ghi chú cho một lần', (tester) async {
      await pump(tester, page: const EventNoteSeriesPage(noteId: 'n3'), seed: seed, notes: notes, offline: true);
      expect(find.textContaining('Ngoại tuyến'), findsOneWidget);
      expect(find.byKey(const Key('series-create-1')), findsOneWidget);
    });

    testWidgets('ghi chú không thuộc sự kiện nào: báo rõ', (tester) async {
      await pump(tester, page: const EventNoteSeriesPage(noteId: 'zzz'), seed: seed, notes: notes);
      expect(find.text('Ghi chú này không thuộc sự kiện nào'), findsOneWidget);
    });

    testWidgets('SCR-MEET-SERIES: theo mã sự kiện, không cần ghi chú đang mở', (tester) async {
      await pump(tester, page: const MeetingSeriesPage(eventId: 'e1'), seed: seed, notes: notes);
      expect(find.text('Các lần họp của chuỗi'), findsOneWidget);
      expect(find.byKey(const Key('series-open-3')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('series-row-3')), matching: find.text('Ghi chú này')), findsNothing);
    });

    testWidgets('sự kiện không còn: báo trống thay vì treo', (tester) async {
      await pump(tester, page: const MeetingSeriesPage(eventId: 'gone'), seed: seed, notes: notes);
      expect(find.text('Chuỗi này chưa có lần họp nào'), findsOneWidget);
    });
  });

  group('SCR-EVN-PREVIOUS: so với lần họp trước', () {
    testWidgets('hai thẻ Lần trước/Lần này; nút mang việc chưa xong sang (đã bỏ việc trùng)', (tester) async {
      await pump(tester, page: const EventNotePreviousPage(noteId: 'n3'), seed: seed, notes: notes);
      expect(find.byKey(const Key('prev-pane')), findsOneWidget);
      expect(find.text('Chốt ngân sách'), findsOneWidget);
      expect(find.text('Mang 1 việc chưa xong sang lần này'), findsOneWidget, reason: '"Gửi báo giá" đã có ở lần này; "Đặt phòng" đã xong');
      await tapKey(tester, 'tab-this');
      expect(find.byKey(const Key('this-pane')), findsOneWidget);
      expect(find.text('nội dung'), findsOneWidget);
    });

    testWidgets('mang sang: lưu vào ghi chú lần này dưới "Từ buổi trước", rồi hết việc để mang', (tester) async {
      await pump(tester, page: const EventNotePreviousPage(noteId: 'n3'), seed: seed, notes: notes);
      await tapKey(tester, 'carry-over');
      await tester.pump(const Duration(seconds: 2));
      expect(docs.saved.isNotEmpty, isTrue);
      final blocks = docs.docs['n3']!.blocks;
      expect(blocks.first.text, carryHeading);
      expect(blocks.map((b) => b.text), contains('Chốt ngân sách'));
      expect(find.text('Không có việc chưa xong để mang sang'), findsOneWidget);
    });

    testWidgets('người chỉ xem: không có nút mang sang', (tester) async {
      await pump(tester, page: const EventNotePreviousPage(noteId: 'n3'), seed: seed, notes: notes, role: WorkspaceRole.viewer);
      expect(find.byKey(const Key('carry-over')), findsNothing);
      expect(find.byKey(const Key('carry-view-only')), findsOneWidget);
    });

    testWidgets('chưa có ghi chú lần trước (lần đầu của chuỗi): trạng thái trống có lối tới các lần họp', (tester) async {
      await pump(tester, page: const EventNotePreviousPage(noteId: 'n2'), seed: [seed[1]], notes: notes);
      expect(find.text('Chưa có ghi chú của lần họp trước'), findsOneWidget);
      expect(find.byKey(const Key('prev-open-series')), findsOneWidget);
    });

    testWidgets('ghi chú lần trước chưa tải về và đang ngoại tuyến: cần mạng, không hiện trống', (tester) async {
      await pump(tester, page: const EventNotePreviousPage(noteId: 'n3'), seed: seed, notes: notes, offline: true, failFor: {'n2'});
      expect(find.byKey(const Key('prev-error')), findsOneWidget);
      expect(find.text('Cần mạng để tải ghi chú lần trước'), findsWidgets);
      expect(find.byKey(const Key('carry-over')), findsNothing);
    });

    testWidgets('ghi chú không thuộc một lần họp: báo rõ', (tester) async {
      await pump(tester, page: const EventNotePreviousPage(noteId: 'zzz'), seed: seed, notes: notes);
      expect(find.textContaining('không thuộc một lần họp cụ thể'), findsOneWidget);
    });
  });

  group('SCR-EVN-DELETED: sự kiện đã xóa, ghi chú còn', () {
    final orphan = [const EventNoteLink(eventId: 'gone', occurrenceStartUtc: null, noteId: 'n7')];
    final n7 = {'n7': d('n7', 'Biên bản workshop', [task('a', 'x')])};

    testWidgets('hiện thẻ báo; giữ làm ghi chú độc lập thì gỡ liên kết và thẻ biến mất, ghi chú còn nguyên', (tester) async {
      await pump(tester, page: const EventDeletedCard(noteId: 'n7'), seed: orphan, notes: n7);
      expect(find.byKey(const Key('event-deleted-card')), findsOneWidget);
      expect(find.text('Sự kiện đã bị xóa — ghi chú vẫn còn'), findsOneWidget);
      await tapKey(tester, 'deleted-keep');
      expect(find.byKey(const Key('event-deleted-card')), findsNothing);
      expect((await links.load()).where((l) => l.noteId == 'n7'), isEmpty);
      expect(docs.docs.containsKey('n7'), isTrue);
    });

    testWidgets('gắn vào sự kiện khác: chỉ liệt kê sự kiện chưa có ghi chú; chọn thì gắn (sự kiện không lặp → tờ đơn)', (tester) async {
      await pump(tester, page: const EventDeletedCard(noteId: 'n7'), seed: [...orphan, EventNoteLink(eventId: 'e1', occurrenceStartUtc: null, noteId: 'series')], notes: n7);
      await tapKey(tester, 'deleted-attach');
      expect(find.byKey(const Key('picker-e9')), findsOneWidget);
      expect(find.byKey(const Key('picker-e1')), findsNothing, reason: 'chuỗi e1 đã có tờ cả chuỗi');
      await tester.tap(find.byKey(const Key('picker-e9')));
      for (var i = 0; i < 3; i++) {
        await tester.pump(const Duration(milliseconds: 400));
      }
      expect(find.byKey(const Key('event-deleted-card')), findsNothing);
      expect(container.read(calendarProvider).value!.eventById('e9')!.noteId, 'n7');
    });

    testWidgets('người chỉ xem: thấy thông báo nhưng không có nút gắn/giữ', (tester) async {
      await pump(tester, page: const EventDeletedCard(noteId: 'n7'), seed: orphan, notes: n7, role: WorkspaceRole.viewer);
      expect(find.byKey(const Key('event-deleted-card')), findsOneWidget);
      expect(find.byKey(const Key('deleted-attach')), findsNothing);
      expect(find.byKey(const Key('deleted-keep')), findsNothing);
      expect(find.byKey(const Key('deleted-view-only')), findsOneWidget);
    });

    testWidgets('ghi chú gắn với sự kiện còn: không có thẻ', (tester) async {
      await pump(tester, page: const EventDeletedCard(noteId: 'n3'), seed: seed, notes: notes);
      expect(find.byKey(const Key('event-deleted-card')), findsNothing);
    });

    testWidgets('ghi chú không gắn gì: không có thẻ', (tester) async {
      await pump(tester, page: const EventDeletedCard(noteId: 'khac'), seed: seed, notes: notes);
      expect(find.byKey(const Key('event-deleted-card')), findsNothing);
    });

    testWidgets('mở ghi chú của sự kiện đã xóa vẫn đọc được nội dung (không phụ thuộc sự kiện)', (tester) async {
      await pump(tester, page: const EventDeletedCard(noteId: 'n7'), seed: orphan, notes: n7);
      expect((await docs.load('n7')).title, 'Biên bản workshop');
      expect(container.read(eventNoteSourceProvider('n7')), isNull);
    });
  });

  group('ghi chú khóa của lần trước không lộ qua chuỗi họp (sau review #146)', () {
    const lockN2 = {'n2': NoteLockSettings(enabled: true, hidePreview: true)};
    const lockN2NoHide = {'n2': NoteLockSettings(enabled: true, hidePreview: false)};

    testWidgets('so với lần trước: lần trước đang khóa → không tải, không hiện nội dung, không cho mang việc sang; có lối mở khóa', (tester) async {
      await pump(tester, page: const EventNotePreviousPage(noteId: 'n3'), seed: seed, notes: notes, locks: lockN2);
      expect(find.byKey(const Key('prev-locked')), findsOneWidget);
      expect(find.text('Chốt ngân sách'), findsNothing);
      expect(find.text('Xin duyệt chi phí quảng cáo'), findsNothing);
      expect(find.byKey(const Key('carry-over')), findsNothing);
      expect(docs.loads, isNot(contains('n2')));
      await tapKey(tester, 'prev-locked-open');
      expect(find.text('NOTE n2'), findsOneWidget, reason: 'mở khóa qua màn của chính ghi chú đó');
    });

    testWidgets('khóa nhưng tắt "Ẩn xem trước": vẫn là khóa (chưa mở thì không hiện nội dung)', (tester) async {
      await pump(tester, page: const EventNotePreviousPage(noteId: 'n3'), seed: seed, notes: notes, locks: lockN2NoHide);
      expect(find.byKey(const Key('prev-locked')), findsOneWidget);
      expect(find.text('Chốt ngân sách'), findsNothing);
    });

    testWidgets('đã mở khóa ghi chú lần trước: hiện nội dung và mang việc sang được như thường', (tester) async {
      await pump(tester, page: const EventNotePreviousPage(noteId: 'n3'), seed: seed, notes: notes, locks: lockN2);
      container.read(noteLockActionsProvider).markUnlocked('n2');
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.byKey(const Key('prev-locked')), findsNothing);
      expect(find.text('Chốt ngân sách'), findsOneWidget);
      expect(find.byKey(const Key('carry-over')), findsOneWidget);
    });

    testWidgets('không khóa: như cũ', (tester) async {
      await pump(tester, page: const EventNotePreviousPage(noteId: 'n3'), seed: seed, notes: notes);
      expect(find.byKey(const Key('prev-locked')), findsNothing);
      expect(find.text('Chốt ngân sách'), findsOneWidget);
    });

    testWidgets('tạo ghi chú cho lần mới: lần trước đang khóa → không sao chép việc sang (ghi chú mới trống khung chuẩn)', (tester) async {
      await pump(tester, page: const EventNoteSeriesPage(noteId: 'n3'), seed: seed, notes: notes, locks: const {'n3': NoteLockSettings(enabled: true, hidePreview: true)});
      container.read(noteLockActionsProvider).markUnlocked('n3'); // vào được trang chuỗi họp (không phải trang nội dung), rồi khóa lại
      container.read(noteLockActionsProvider).lockNow('n3');
      await tester.pump(const Duration(milliseconds: 400));
      await tapKey(tester, 'series-create-4');
      expect(docs.created.length, 1);
      expect(docs.created.single.blocks.any((b) => b.text == carryHeading), isFalse);
      expect(docs.created.single.blocks.where((b) => b.kind == DocBlockKind.task).map((b) => b.text), isNot(contains('gửi báo giá')));
      expect(docs.loads, isNot(contains('n3')), reason: 'không đọc nội dung ghi chú khóa');
    });

    testWidgets('trang các lần họp không tải nội dung ghi chú nào (chỉ giờ, trạng thái, nút mở)', (tester) async {
      await pump(tester, page: const EventNoteSeriesPage(noteId: 'n3'), seed: seed, notes: notes, locks: lockN2);
      expect(docs.loads, isEmpty);
    });

    testWidgets('dòng thời gian chuỗi họp (theo sự kiện) cũng không tải nội dung ghi chú nào', (tester) async {
      await pump(tester, page: const MeetingSeriesPage(eventId: 'e1'), seed: seed, notes: notes, locks: lockN2);
      expect(docs.loads, isEmpty);
    });
  });
}
