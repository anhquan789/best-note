import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_event_notes_repository.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/features/calendar/calendar_event_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

const vn = 'Asia/Ho_Chi_Minh';
final o0 = DateTime.utc(2026, 10, 26, 7);
final o1 = DateTime.utc(2026, 11, 2, 7);

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class TrackingNotes extends FakeNoteDocumentsRepository {
  final created = <String>[];
  @override
  Future<NoteDocument> create(NoteDocument draft) async {
    final d = await super.create(draft);
    created.add(d.id);
    return d;
  }
}

class _FailLink extends FakeEventNotesRepository {
  @override
  Future<void> link(EventNoteLink link) async => throw StateError('mất mạng');
}

class H {
  H(this.router, this.container, this.notes, this.links);
  final GoRouter router;
  final ProviderContainer container;
  final TrackingNotes notes;
  final FakeEventNotesRepository links;
  String get location => router.routerDelegate.currentConfiguration.last.matchedLocation;
}

NoteDocument doc(String id, String title, [List<DocBlock> blocks = const []]) => NoteDocument(id: id, title: title, revision: 1, blocks: blocks);

Future<H> open(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, List<EventNoteLink> seed = const [], List<NoteDocument> docs = const [], bool failLink = false, DateTime? at}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final calendar = FakeCalendarRepository();
  final notes = TrackingNotes();
  final links = failLink ? _FailLink() : FakeEventNotesRepository();
  await tester.runAsync(() async {
    await calendar.createEvent(CalendarEvent.timed(id: 'ev', title: 'Họp kế hoạch', startUtc: o0, endUtc: o0.add(const Duration(hours: 1)), tz: vn, rrule: 'FREQ=WEEKLY;COUNT=5'));
    for (final d in docs) {
      await notes.create(d.copyWith(revision: 0));
    }
    for (final s in seed) {
      await links.link(s);
    }
  });
  final occ = at ?? o1;
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('Trang lịch'))),
    GoRoute(path: '/calendar/event/:id', builder: (_, s) => CalendarEventPage(eventId: s.pathParameters['id']!, occurrenceStart: occ)),
    GoRoute(path: '/notes/edit/:id', builder: (_, s) => Scaffold(body: Text('EDITOR ${s.pathParameters['id']}'))),
  ]);
  addTearDown(router.dispose);
  late ProviderContainer container;
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      calendarRepositoryProvider.overrideWithValue(calendar),
      noteDocumentsRepositoryProvider.overrideWithValue(notes),
      eventNotesRepositoryProvider.overrideWithValue(links),
      clockProvider.overrideWithValue(() => DateTime(2026, 11, 2, 10)),
      currentRoleProvider.overrideWith(() => _Role(role)),
    ],
    child: Builder(builder: (context) {
      container = ProviderScope.containerOf(context);
      return MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), routerConfig: router, builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(disableAnimations: true), child: w!));
    }),
  ));
  await tester.pump();
  container.listen(calendarProvider, (_, _) {});
  container.listen(eventNotesProvider, (_, _) {});
  await tester.pump(const Duration(milliseconds: 400));
  router.push('/calendar/event/ev');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return H(router, container, notes, links);
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

EventNoteLink lk(String n, [DateTime? o]) => EventNoteLink(eventId: 'ev', occurrenceStartUtc: o, noteId: n);

void main() {
  setUpAll(loadTestFonts);

  testWidgets('mở một lần xảy ra, chưa có gì: có nút tạo ghi chú của buổi này và của cả chuỗi; không có "buổi trước"', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('event-note-create-occ')), findsOneWidget);
    expect(find.byKey(const Key('event-note-create-series')), findsOneWidget);
    expect(find.byKey(const Key('event-note-open-prev')), findsNothing);
  });

  testWidgets('tạo ghi chú của buổi này: tên theo ngày của buổi, gắn vào đúng lần xảy ra (không đụng chuỗi), mở trình soạn thảo', (tester) async {
    final h = await open(tester);
    await tester.tap(find.byKey(const Key('event-note-create-occ')));
    await settle(tester);
    final links = h.container.read(eventNotesProvider).value!;
    expect(links, hasLength(1));
    expect(links.single.occurrenceStartUtc, o1);
    expect(h.location, '/notes/edit/${links.single.noteId}');
    final d = await tester.runAsync(() => h.notes.load(links.single.noteId));
    expect(d!.title, 'Họp kế hoạch · 02/11/2026');
    expect(h.container.read(calendarProvider).value!.eventById('ev')!.noteId, isEmpty);
    expect(await tester.runAsync(() => h.links.load()), hasLength(1), reason: 'đã ghi vào kho');
  });

  testWidgets('buổi này đã có ghi chú: chỉ có nút mở, đúng ghi chú; buổi khác không bị ảnh hưởng', (tester) async {
    final h = await open(tester, seed: [lk('n1', o1), lk('n0', o0)], docs: [doc('n1', 'B1'), doc('n0', 'B0')]);
    expect(find.byKey(const Key('event-note-create-occ')), findsNothing);
    await tester.tap(find.byKey(const Key('event-note-open-occ')));
    await settle(tester);
    expect(h.location, '/notes/edit/n1');
  });

  testWidgets('có ghi chú buổi trước: nút "Mở ghi chú buổi trước" mở đúng; tạo mới mang việc chưa xong sang', (tester) async {
    final h = await open(tester, seed: [lk('n0', o0)], docs: [
      doc('n0', 'B0', [const DocBlock(id: 'a', kind: DocBlockKind.task, text: 'Gửi báo giá'), const DocBlock(id: 'b', kind: DocBlockKind.task, text: 'Đã xong', done: true)])
    ]);
    expect(find.byKey(const Key('event-note-open-prev')), findsOneWidget);
    await tester.tap(find.byKey(const Key('event-note-create-occ')));
    await settle(tester);
    final id = h.container.read(eventNotesProvider).value!.firstWhere((k) => k.occurrenceStartUtc == o1).noteId;
    final d = (await tester.runAsync(() => h.notes.load(id)))!;
    final texts = [for (final b in d.blocks) b.text];
    expect(texts, contains('Từ buổi trước'));
    expect(texts, contains('Gửi báo giá'));
    expect(texts, isNot(contains('Đã xong')));
  });

  testWidgets('mở ghi chú buổi trước đi đúng ghi chú', (tester) async {
    final h = await open(tester, seed: [lk('n0', o0)], docs: [doc('n0', 'B0')]);
    await tester.tap(find.byKey(const Key('event-note-open-prev')));
    await settle(tester);
    expect(h.location, '/notes/edit/n0');
  });

  testWidgets('ghi chú cả chuỗi: có liên kết chuỗi thì mở được', (tester) async {
    final h = await open(tester, seed: [lk('ser')], docs: [doc('ser', 'S')]);
    expect(find.byKey(const Key('event-note-create-series')), findsNothing);
    await tester.tap(find.byKey(const Key('event-note-open-series')));
    await settle(tester);
    expect(h.location, '/notes/edit/ser');
  });

  testWidgets('người chỉ xem: mở được ghi chú đã có, không có nút tạo', (tester) async {
    final h = await open(tester, role: WorkspaceRole.viewer, seed: [lk('n1', o1)], docs: [doc('n1', 'B1')]);
    expect(find.byKey(const Key('event-note-create-series')), findsNothing);
    await tester.tap(find.byKey(const Key('event-note-open-occ')));
    await settle(tester);
    expect(h.location, '/notes/edit/n1');
  });

  testWidgets('gắn liên kết lỗi: báo lỗi, ở lại trang, không có liên kết', (tester) async {
    final h = await open(tester, failLink: true);
    await tester.tap(find.byKey(const Key('event-note-create-occ')));
    await settle(tester);
    expect(h.location, '/calendar/event/ev');
    expect(find.byType(SnackBar), findsOneWidget);
    expect(h.container.read(eventNotesProvider).value, isEmpty);
  });

  testWidgets('gắn liên kết lỗi: ghi chú vừa tạo bị hoàn tác (không mồ côi); bấm lại không để lại hai ghi chú', (tester) async {
    final h = await open(tester, failLink: true);
    await tester.tap(find.byKey(const Key('event-note-create-occ')));
    await settle(tester);
    expect(h.notes.created, hasLength(1));
    expect(h.notes.peek(h.notes.created.single), isNull, reason: 'ghi chú mồ côi phải bị bỏ');
    await tester.tap(find.byKey(const Key('event-note-create-occ')));
    await settle(tester);
    expect([for (final id in h.notes.created) h.notes.peek(id)].whereType<NoteDocument>(), isEmpty);
  });

  testWidgets('bấm hai lần chỉ tạo một ghi chú; nút đủ 44dp', (tester) async {
    final h = await open(tester);
    expect(tester.getSize(find.byKey(const Key('event-note-create-occ'))).height, greaterThanOrEqualTo(44));
    await tester.tap(find.byKey(const Key('event-note-create-occ')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('event-note-create-occ')), warnIfMissed: false);
    await settle(tester);
    expect(h.container.read(eventNotesProvider).value, hasLength(1));
  });
}
