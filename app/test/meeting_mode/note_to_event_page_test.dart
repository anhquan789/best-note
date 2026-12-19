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
import 'package:best_note/data/meeting/text_to_event.dart';
import 'package:best_note/features/editor/note_to_event_page.dart';
import 'package:best_note/features/editor/note_to_event_sheet.dart';
import 'package:flutter/material.dart';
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
  final created = <CalendarEvent>[];
  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(events: const [], from: DateTime(2026, 1, 1), to: DateTime(2027, 6, 30));
  @override
  Future<CalendarEvent> createEvent(CalendarEvent d) async {
    created.add(d);
    return d;
  }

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
  TestDocs(this.doc);
  final NoteDocument doc;
  @override
  Future<NoteDocument> load(String id) async => doc;
  @override
  Future<NoteDocument> save(NoteDocument d) => throw UnimplementedError();
  @override
  Future<NoteDocument> create(NoteDocument d) => throw UnimplementedError();
  @override
  Future<void> discard(String id) async {}
}

NoteDocument docOf(List<String> lines, {String title = 'Gặp khách Hoa Mai'}) => NoteDocument(id: 'n1', title: title, revision: 1, blocks: [for (var i = 0; i < lines.length; i++) DocBlock(id: 'b$i', kind: DocBlockKind.paragraph, text: lines[i])]);

late TestCal cal;

Future<void> open(WidgetTester tester, List<String> lines, {WorkspaceRole role = WorkspaceRole.owner, bool offline = false, double textScale = 1, Brightness brightness = Brightness.light}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  cal = TestCal();
  final router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
    GoRoute(path: '/page', builder: (_, _) => const NoteToEventPage(noteId: 'n1')),
    GoRoute(path: '/calendar/event/:id', builder: (_, s) => Scaffold(body: Text('EVENT ${s.pathParameters['id']}'))),
  ]);
  addTearDown(router.dispose);
  final container = ProviderContainer(overrides: [
    calendarRepositoryProvider.overrideWithValue(cal),
    noteDocumentsRepositoryProvider.overrideWithValue(TestDocs(docOf(lines))),
    notesRepositoryProvider.overrideWithValue(_Notes()),
    clockProvider.overrideWithValue(() => DateTime(2026, 12, 5, 10)),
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

Future<void> tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.tap(find.byKey(Key(key)));
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 150));
  }
}

/// SCR-NOTE-TOEVENT.
void main() {
  setUpAll(loadTestFonts);

  test('tên gợi ý: bỏ cụm ngày giờ, không để lại khoảng trắng trước dấu câu; rỗng thì dùng tên ghi chú', () {
    const line = 'Gặp khách mai 9h, chốt hợp đồng';
    final hit = parseDateHits(line, DateTime(2026, 12, 5, 10)).single;
    expect(suggestEventTitle(line, hit, hit.start, 'X'), 'Gặp khách, chốt hợp đồng');
    const only = 'mai 9h';
    final h2 = parseDateHits(only, DateTime(2026, 12, 5, 10)).single;
    expect(suggestEventTitle(only, h2, h2.start, 'Tên ghi chú'), 'Tên ghi chú');
  });

  testWidgets('không có ngày giờ: báo không thấy; Hoa Mai không bị nhận nhầm', (tester) async {
    await open(tester, ['Gặp khách Hoa Mai', 'giá 5 triệu']);
    expect(find.text('Không thấy ngày giờ nào trong ghi chú này.'), findsOneWidget);
    expect(find.byKey(const Key('toevent-hit-0')), findsNothing);
  });

  testWidgets('có ngày giờ: liệt kê cụm tìm thấy, hướng dẫn chạm', (tester) async {
    await open(tester, ['Gặp khách mai 9h', 'Họp lại thứ hai 14h']);
    expect(find.textContaining('Chạm vào cụm được gạch chấm'), findsOneWidget);
    expect(find.byKey(const Key('toevent-hit-0')), findsOneWidget);
    expect(find.byKey(const Key('toevent-hit-1')), findsOneWidget);
  });

  testWidgets('tạo sự kiện: tên gợi ý bỏ cụm ngày giờ, giờ UTC đúng, thời lượng mặc định 1 giờ', (tester) async {
    await open(tester, ['Gặp khách mai 9h']);
    await tap(tester, 'toevent-hit-0');
    expect(find.text('Tạo sự kiện từ ghi chú?'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('toevent-title'))).controller!.text, 'Gặp khách');
    await tap(tester, 'toevent-create');
    expect(cal.created, hasLength(1));
    expect(cal.created.single.title, 'Gặp khách');
    expect(cal.created.single.startUtc, DateTime.utc(2026, 12, 6, 2));
    expect(cal.created.single.endUtc, DateTime.utc(2026, 12, 6, 3));
    expect(find.textContaining('Đã tạo sự kiện'), findsOneWidget);
  });

  testWidgets('chọn thời lượng 2 giờ và màu; Bỏ qua thì không tạo', (tester) async {
    await open(tester, ['Họp mai 9h']);
    await tap(tester, 'toevent-hit-0');
    await tap(tester, 'toevent-skip');
    expect(cal.created, isEmpty);
    await tap(tester, 'toevent-hit-0');
    await tap(tester, 'toevent-len-120');
    await tap(tester, 'toevent-color-2');
    await tap(tester, 'toevent-create');
    expect(cal.created.single.endUtc, DateTime.utc(2026, 12, 6, 4));
    expect(cal.created.single.colorIndex, 2);
  });

  testWidgets('giờ mơ hồ ("5h"): phải chọn sáng/chiều mới tạo được', (tester) async {
    await open(tester, ['Họp mai 5h']);
    await tap(tester, 'toevent-hit-0');
    expect(find.text('Giờ nào?'), findsOneWidget);
    await tap(tester, 'toevent-create');
    expect(cal.created, isEmpty);
    await tap(tester, 'toevent-time-1020');
    await tap(tester, 'toevent-create');
    expect(cal.created.single.startUtc, DateTime.utc(2026, 12, 6, 10));
  });

  testWidgets('chỉ có ngày: ghi chú đặt 09:00', (tester) async {
    await open(tester, ['Nộp báo cáo thứ sáu']);
    await tap(tester, 'toevent-hit-0');
    expect(find.textContaining('đặt 09:00'), findsOneWidget);
    await tap(tester, 'toevent-create');
    expect(cal.created.single.startUtc, DateTime.utc(2026, 12, 11, 2));
  });

  testWidgets('tên trống: báo lỗi, không tạo', (tester) async {
    await open(tester, ['mai 9h']);
    await tap(tester, 'toevent-hit-0');
    await tester.enterText(find.byKey(const Key('toevent-title')), '   ');
    await tester.pump();
    await tap(tester, 'toevent-create');
    expect(find.text('Hãy đặt tên cho sự kiện'), findsOneWidget);
    expect(cal.created, isEmpty);
  });

  testWidgets('người xem: có thông báo, không tạo được', (tester) async {
    await open(tester, ['Họp mai 9h'], role: WorkspaceRole.viewer);
    expect(find.byKey(const Key('toevent-viewer')), findsOneWidget);
    await tap(tester, 'toevent-hit-0');
    expect(find.byKey(const Key('toevent-create')), findsNothing);
  });

  testWidgets('ngoại tuyến: biểu ngữ; tạo xong báo lưu trên máy', (tester) async {
    await open(tester, ['Họp mai 9h'], offline: true);
    expect(find.byKey(const Key('toevent-offline')), findsOneWidget);
    await tap(tester, 'toevent-hit-0');
    await tap(tester, 'toevent-create');
    expect(find.descendant(of: find.byType(SnackBar), matching: find.textContaining('lưu trên máy')), findsOneWidget);
  });

  for (final b in [Brightness.light, Brightness.dark]) {
    testWidgets('chữ 200% và giao diện $b không tràn (trang và sheet)', (tester) async {
      await open(tester, ['Gặp khách Hoa Mai mai 9h để bàn hợp đồng dài dòng nhiều chữ'], textScale: 2, brightness: b);
      expect(tester.takeException(), isNull);
      await tap(tester, 'toevent-hit-0');
      expect(tester.takeException(), isNull);
    });
  }
}
