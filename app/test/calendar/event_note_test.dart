import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/features/calendar/calendar_event_page.dart';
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

CalendarEvent ev({String id = 'ev', String noteId = '', String? rrule}) => CalendarEvent.timed(id: id, title: 'Họp kế hoạch', startUtc: DateTime.utc(2026, 10, 26, 7), endUtc: DateTime.utc(2026, 10, 26, 8), tz: vn, noteId: noteId, rrule: rrule);

/// Kho ghi chú giả mà việc tạo luôn lỗi (kịch bản `error` của bản giả chỉ làm lỗi khi ĐỌC).
class _FailingNotes extends FakeNoteDocumentsRepository {
  @override
  Future<NoteDocument> create(NoteDocument draft) async => throw const DocumentException('Không tạo được ghi chú.');
}

class H {
  H(this.router, this.container, this.notes, this.calendar);
  final GoRouter router;
  final ProviderContainer container;
  final FakeNoteDocumentsRepository notes;
  final FakeCalendarRepository calendar;
  String get location => router.routerDelegate.currentConfiguration.last.matchedLocation;
  CalendarEvent get event => container.read(calendarProvider).value!.eventById('ev')!;
}

Future<H> open(WidgetTester tester, {CalendarEvent? event, WorkspaceRole role = WorkspaceRole.owner, bool failNoteCreate = false, bool failSave = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final calendar = FakeCalendarRepository();
  await tester.runAsync(() => calendar.createEvent(event ?? ev()));
  calendar.failSave = failSave;
  final notes = failNoteCreate ? _FailingNotes() : FakeNoteDocumentsRepository();
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('Trang lịch'))),
    GoRoute(path: '/calendar/event/:id', builder: (_, s) => CalendarEventPage(eventId: s.pathParameters['id']!)),
    GoRoute(path: '/notes/edit/:id', builder: (_, s) => Scaffold(body: Text('EDITOR ${s.pathParameters['id']}'))),
  ]);
  addTearDown(router.dispose);
  late ProviderContainer container;
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      calendarRepositoryProvider.overrideWithValue(calendar),
      noteDocumentsRepositoryProvider.overrideWithValue(notes),
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10)),
      currentRoleProvider.overrideWith(() => _Role(role)),
    ],
    child: Builder(builder: (context) {
      container = ProviderScope.containerOf(context);
      return MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), routerConfig: router, builder: (c, w) => MediaQuery(data: MediaQuery.of(c).copyWith(disableAnimations: true), child: w!));
    }),
  ));
  await tester.pump();
  container.listen(calendarProvider, (_, _) {});
  await tester.pump(const Duration(milliseconds: 400));
  router.push('/calendar/event/ev');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return H(router, container, notes, calendar);
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('sự kiện chưa có ghi chú, người sửa được: có nút "Tạo ghi chú họp"; tạo xong gắn vào sự kiện và mở trình soạn thảo', (tester) async {
    final h = await open(tester);
    expect(find.byKey(const Key('event-note-create')), findsOneWidget);
    await tester.tap(find.byKey(const Key('event-note-create')));
    await settle(tester);
    final id = h.event.noteId;
    expect(id, isNotEmpty);
    expect(h.location, '/notes/edit/$id');
    final doc = await tester.runAsync(() => h.notes.load(id));
    expect(doc!.title, 'Họp kế hoạch · 26/10/2026');
    expect([for (final b in doc.blocks) if (b.kind == DocBlockKind.heading) b.text], ['Chương trình', 'Ghi chú', 'Việc cần làm']);
    expect(doc.revision, 1, reason: 'bản đầu tiên lưu phải là revision 1 (không phải 2)');
  });

  testWidgets('sự kiện lặp: ghi chú của cả chuỗi (tên có "(cả chuỗi)"), gắn vào chuỗi gốc chứ không phải bản sao một lần xảy ra', (tester) async {
    final h = await open(tester, event: ev(rrule: 'FREQ=WEEKLY;COUNT=5'));
    await tester.tap(find.byKey(const Key('event-note-create')));
    await settle(tester);
    final doc = await tester.runAsync(() => h.notes.load(h.event.noteId));
    expect(doc!.title, 'Họp kế hoạch (cả chuỗi)');
    expect(h.event.rrule, 'FREQ=WEEKLY;COUNT=5');
    expect(h.event.startUtc, DateTime.utc(2026, 10, 26, 7), reason: 'giờ gốc của chuỗi giữ nguyên');
  });

  testWidgets('sự kiện đã có ghi chú: nút "Mở ghi chú sự kiện" mở đúng ghi chú; không có nút tạo', (tester) async {
    final h = await open(tester, event: ev(noteId: 'n1'));
    expect(find.byKey(const Key('event-note-create')), findsNothing);
    await tester.tap(find.byKey(const Key('event-note-open')));
    await settle(tester);
    expect(h.location, '/notes/edit/n1');
  });

  testWidgets('người chỉ xem: không có nút tạo (chỉ thấy lời "chưa có ghi chú"); có ghi chú thì vẫn mở được', (tester) async {
    await open(tester, role: WorkspaceRole.viewer);
    expect(find.byKey(const Key('event-note-create')), findsNothing);
    expect(find.text('Sự kiện này chưa có ghi chú.'), findsOneWidget);
    final h = await open(tester, event: ev(noteId: 'n1'), role: WorkspaceRole.viewer);
    await tester.tap(find.byKey(const Key('event-note-open')));
    await settle(tester);
    expect(h.location, '/notes/edit/n1');
  });

  testWidgets('bấm hai lần liên tiếp chỉ tạo một ghi chú', (tester) async {
    final h = await open(tester);
    await tester.tap(find.byKey(const Key('event-note-create')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('event-note-create')), warnIfMissed: false);
    await settle(tester);
    final ids = (await tester.runAsync(() => h.notes.load(h.event.noteId)))!.id;
    expect(ids, h.event.noteId);
    expect(h.location, '/notes/edit/${h.event.noteId}');
  });

  testWidgets('tạo ghi chú lỗi: báo lỗi, sự kiện không bị gắn, ở lại trang', (tester) async {
    final h = await open(tester, failNoteCreate: true);
    await tester.tap(find.byKey(const Key('event-note-create')));
    await settle(tester);
    expect(h.event.noteId, isEmpty);
    expect(h.location, '/calendar/event/ev');
    expect(find.text('Không tạo được ghi chú.'), findsOneWidget, reason: 'thông báo của chính kho ghi chú, không phải câu chung chung');
  });

  testWidgets('gắn vào sự kiện lỗi (mất mạng): báo lỗi và ở lại trang, không mở trình soạn thảo', (tester) async {
    final h = await open(tester, failSave: true);
    await tester.tap(find.byKey(const Key('event-note-create')));
    await settle(tester);
    expect(h.event.noteId, isEmpty);
    expect(h.location, '/calendar/event/ev');
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('nút đủ 44dp và có tên cho trình đọc màn hình', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    expect(tester.getSize(find.byKey(const Key('event-note-create'))).height, greaterThanOrEqualTo(44));
    expect(find.bySemanticsLabel('Tạo ghi chú họp'), findsWidgets);
    handle.dispose();
  });
}
