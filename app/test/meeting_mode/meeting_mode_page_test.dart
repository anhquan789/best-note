import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/features/editor/meeting_mode_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class TestCal implements CalendarRepository {
  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: const [], from: DateTime(2026, 1, 1), to: DateTime(2027, 6, 30));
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

class TestDocs implements NoteDocumentsRepository {
  TestDocs(this.doc, {this.fail = false});
  NoteDocument doc;
  bool fail;
  int saves = 0;
  @override
  Future<NoteDocument> load(String id) async => fail ? throw const DocumentException('mất mạng') : doc;
  @override
  Future<NoteDocument> save(NoteDocument d) async {
    saves++;
    doc = d.copyWith(revision: d.revision + 1);
    return doc;
  }

  @override
  Future<NoteDocument> create(NoteDocument d) => throw UnimplementedError();
  @override
  Future<void> discard(String id) async {}
}

DocBlock b(String id, DocBlockKind k, [String t = '']) => DocBlock(id: id, kind: k, text: t);
NoteDocument meetingDoc() => NoteDocument(id: 'n1', title: 'Họp kế hoạch quý 4', revision: 1, blocks: [
      b('h1', DocBlockKind.heading, 'Chương trình'),
      b('a1', DocBlockKind.paragraph, 'Mở đầu (10 phút)'),
      b('a2', DocBlockKind.paragraph, 'Ngân sách (5 phút)'),
      b('h2', DocBlockKind.heading, 'Ghi chú'),
      b('p1', DocBlockKind.paragraph),
      b('h3', DocBlockKind.heading, 'Việc cần làm'),
      b('t1', DocBlockKind.task),
    ]);

late TestDocs docs;
late DateTime now;

Future<void> open(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, bool offline = false, bool failLoad = false, double textScale = 1, Brightness brightness = Brightness.light}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  now = DateTime(2026, 12, 5, 10);
  docs = TestDocs(meetingDoc(), fail: failLoad);
  final router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
    GoRoute(path: '/page', builder: (_, _) => const MeetingModePage(noteId: 'n1')),
  ]);
  addTearDown(router.dispose);
  final container = ProviderContainer(overrides: [
    calendarRepositoryProvider.overrideWithValue(TestCal()),
    noteDocumentsRepositoryProvider.overrideWithValue(docs),
    notesRepositoryProvider.overrideWithValue(_Notes()),
    clockProvider.overrideWithValue(() => now),
    currentRoleProvider.overrideWith(() => _Role(role)),
    offlineProvider.overrideWith(() => _Offline(offline)),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(brightness),
      routerConfig: router,
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale)), child: child!),
    ),
  ));
  router.push('/page');
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> tick(WidgetTester tester, Duration d) async {
  now = now.add(d);
  await tester.pump(const Duration(seconds: 1));
}

String text(WidgetTester tester, String key) => tester.widget<Text>(find.byKey(Key(key))).data!;
Future<void> tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

List<String> texts(NoteDocument d) => [for (final x in d.blocks) '${x.kind.name}:${x.text}'];

/// SCR-EVN-MEETING.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mở ra: mục đầu của chương trình đang chạy, đồng hồ trôi theo thời gian', (tester) async {
    await open(tester);
    expect(find.text('Chế độ họp'), findsOneWidget);
    expect(find.text('Họp kế hoạch quý 4'), findsOneWidget);
    expect(find.text('Mở đầu'), findsWidgets);
    expect(text(tester, 'meeting-time'), '0:00');
    await tick(tester, const Duration(minutes: 3));
    expect(text(tester, 'meeting-time'), '3:00');
    expect(find.text('Kế hoạch 10 phút'), findsOneWidget);
  });

  testWidgets('tạm dừng thì đồng hồ đứng; tiếp tục thì chạy tiếp, không tính lúc dừng', (tester) async {
    await open(tester);
    await tick(tester, const Duration(minutes: 2));
    await tap(tester, 'meeting-pause');
    expect(find.text('Tiếp tục'), findsOneWidget);
    await tick(tester, const Duration(minutes: 30));
    expect(text(tester, 'meeting-time'), '2:00');
    await tap(tester, 'meeting-pause');
    await tick(tester, const Duration(minutes: 1));
    expect(text(tester, 'meeting-time'), '3:00');
  });

  testWidgets('quá giờ: báo "Quá giờ"', (tester) async {
    await open(tester);
    await tick(tester, const Duration(minutes: 12));
    expect(find.text('Quá giờ 2:00'), findsOneWidget);
  });

  testWidgets('mục tiếp theo, rồi mục cuối là "Kết thúc buổi họp" dẫn tới tóm tắt', (tester) async {
    await open(tester);
    await tick(tester, const Duration(minutes: 4));
    await tap(tester, 'meeting-next');
    expect(find.text('Mục 2/2'), findsOneWidget);
    expect(find.text('Kết thúc buổi họp'), findsOneWidget);
    await tick(tester, const Duration(minutes: 5));
    await tap(tester, 'meeting-next');
    expect(find.text('Tóm tắt buổi họp'), findsWidgets);
    expect(find.textContaining('Mở đầu — 4 phút'), findsOneWidget);
    expect(find.textContaining('Ngân sách — 5 phút'), findsOneWidget);
  });

  testWidgets('ghi quyết định: lưu vào đúng khối của ghi chú, đếm số đã ghi', (tester) async {
    await open(tester);
    await tap(tester, 'meeting-decision');
    await tester.enterText(find.byKey(const Key('meeting-decision-field')), 'Chốt ngân sách 200 triệu');
    await tester.pump();
    await tap(tester, 'meeting-decision-done');
    expect(docs.saves, 1);
    expect(texts(docs.doc), containsAllInOrder(['heading:Quyết định', 'paragraph:Chốt ngân sách 200 triệu', 'heading:Việc cần làm']));
    expect(find.text('Đã ghi 1 quyết định · 0 việc'), findsOneWidget);
  });

  testWidgets('quyết định trống: nút Ghi lại không bấm được, không lưu', (tester) async {
    await open(tester);
    await tap(tester, 'meeting-decision');
    await tap(tester, 'meeting-decision-done');
    expect(docs.saves, 0);
    expect(find.byKey(const Key('meeting-decision-field')), findsOneWidget);
  });

  testWidgets('thêm việc: giao cho và hạn ghi vào việc trong khối Việc cần làm', (tester) async {
    await open(tester);
    await tap(tester, 'meeting-task');
    await tester.enterText(find.byKey(const Key('meeting-task-field')), 'Gửi báo giá');
    await tester.pump();
    await tap(tester, 'meeting-assignee-u2');
    await tap(tester, 'meeting-due-tomorrow');
    await tap(tester, 'meeting-task-done');
    expect(texts(docs.doc).last, 'task:Gửi báo giá — @Linh Trần · hạn 06/12/2026');
    expect(find.text('Đã ghi 0 quyết định · 1 việc'), findsOneWidget);
  });

  testWidgets('người xem: có đồng hồ và thông báo, không có nút ghi quyết định/việc', (tester) async {
    await open(tester, role: WorkspaceRole.viewer);
    expect(find.byKey(const Key('meeting-viewer-note')), findsOneWidget);
    expect(find.byKey(const Key('meeting-decision')), findsNothing);
    expect(find.byKey(const Key('meeting-task')), findsNothing);
    await tick(tester, const Duration(minutes: 1));
    expect(text(tester, 'meeting-time'), '1:00');
  });

  testWidgets('ngoại tuyến: có biểu ngữ nhưng vẫn ghi được', (tester) async {
    await open(tester, offline: true);
    expect(find.byKey(const Key('meeting-offline')), findsOneWidget);
    expect(find.byKey(const Key('meeting-decision')), findsOneWidget);
  });

  testWidgets('quay lại khi đang họp: hỏi xác nhận; Ở lại giữ nguyên, Thoát rời đi', (tester) async {
    await open(tester);
    await tap(tester, 'subpage-back');
    expect(find.text('Thoát chế độ họp?'), findsOneWidget);
    await tap(tester, 'meeting-exit-stay');
    expect(find.text('Thoát chế độ họp?'), findsNothing);
    expect(find.byKey(const Key('meeting-time')), findsOneWidget);
    await tap(tester, 'subpage-back');
    await tap(tester, 'meeting-exit-leave');
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('tóm tắt: lưu vào ghi chú (một lần), sao chép; thoát không hỏi', (tester) async {
    await open(tester);
    await tick(tester, const Duration(minutes: 2));
    await tap(tester, 'meeting-finish');
    expect(find.byKey(const Key('meeting-summary')), findsOneWidget);
    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'Clipboard.setData') copied = (call.arguments as Map)['text'] as String;
      return null;
    });
    await tap(tester, 'meeting-share');
    expect(copied, contains('Tóm tắt buổi họp: Họp kế hoạch quý 4'));
    expect(find.text('Đã sao chép tóm tắt'), findsOneWidget);
    await tap(tester, 'meeting-save');
    expect(texts(docs.doc), contains('heading:Tóm tắt buổi họp'));
    expect(find.text('Đã lưu vào ghi chú'), findsWidgets);
    await tap(tester, 'meeting-done');
    expect(find.text('HOME'), findsOneWidget);
  });

  testWidgets('không mở được ghi chú: báo lỗi và Thử lại', (tester) async {
    await open(tester, failLoad: true);
    expect(find.text('Không mở được ghi chú họp'), findsOneWidget);
    docs.fail = false;
    await tap(tester, 'meeting-retry');
    expect(find.byKey(const Key('meeting-time')), findsOneWidget);
  });

  for (final b in [Brightness.light, Brightness.dark]) {
    testWidgets('chữ 200% và giao diện $b không tràn (đồng hồ và tóm tắt)', (tester) async {
      await open(tester, textScale: 2, brightness: b);
      await tick(tester, const Duration(minutes: 1));
      expect(tester.takeException(), isNull);
      await tap(tester, 'meeting-finish');
      expect(tester.takeException(), isNull);
    });
  }
}
