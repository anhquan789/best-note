import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/meeting/event_note_series.dart' show EventNoteLinkState;
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/meeting/event_note_source.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/features/editor/event_note_access_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

final occ = DateTime.utc(2026, 10, 16, 2);
final event = CalendarEvent.timed(id: 'e1', title: 'Họp tuần sản phẩm', startUtc: DateTime.utc(2026, 10, 2, 2), endUtc: DateTime.utc(2026, 10, 2, 3), tz: 'Asia/Ho_Chi_Minh', rrule: 'FREQ=WEEKLY;BYDAY=FR', location: 'Phòng Hà Nội', attendees: const ['u2', 'u5']);

late GoRouter router;

Future<void> pumpEditor(WidgetTester tester, {EventNoteSource? source, FakeDocumentsScenario scenario = FakeDocumentsScenario.normal, bool offline = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  router = GoRouter(initialLocation: '/page', routes: [
    GoRoute(path: '/page', builder: (_, _) => const Scaffold(body: EditorPage(args: EditorArgs(noteId: 'n1')))),
    GoRoute(path: '/calendar/event/:id', builder: (_, s) => Text('EVENT ${s.pathParameters['id']} at=${s.uri.queryParameters['at']}')),
    GoRoute(path: '/notes/edit/:id/access', builder: (_, s) => Text('ACCESS ${s.pathParameters['id']}')),
    GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
  ]);
  addTearDown(router.dispose);
  final c = ProviderContainer(overrides: [
    noteDocumentsRepositoryProvider.overrideWithValue(FakeNoteDocumentsRepository(scenario)),
    offlineProvider.overrideWith(() => _Offline(offline)),
    eventNoteSourceProvider.overrideWith((ref, id) => id == 'n1' ? source : null),
    eventNoteLinkStateProvider.overrideWith((ref, id) => EventNoteLinkState.none),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), routerConfig: router),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

void main() {
  setUpAll(loadTestFonts);

  group('SCR-EVN-NOTE: thẻ sự kiện ở đầu ghi chú', () {
    testWidgets('hiện tên, giờ, nơi, số người, lần thứ mấy; nút mở sự kiện đúng lần họp', (tester) async {
      await pumpEditor(tester, source: EventNoteSource(event: event, occurrenceStartUtc: occ, ordinal: 3));
      expect(find.byKey(const Key('event-note-header')), findsOneWidget);
      expect(find.text('Từ sự kiện · tự cập nhật'), findsOneWidget);
      expect(find.text('Họp tuần sản phẩm'), findsOneWidget);
      expect(find.text('Lần 3 của chuỗi'), findsOneWidget);
      expect(find.text('Phòng Hà Nội'), findsOneWidget);
      expect(find.text('2 người được mời'), findsOneWidget);
      await tester.tap(find.byKey(const Key('event-note-open')));
      await tester.pumpAndSettle();
      expect(find.text('EVENT e1 at=${occ.millisecondsSinceEpoch}'), findsOneWidget);
    });

    testWidgets('nút "Ai xem và sửa" mở trang quyền của ghi chú', (tester) async {
      await pumpEditor(tester, source: EventNoteSource(event: event, occurrenceStartUtc: occ, ordinal: 3));
      await tester.tap(find.byKey(const Key('event-note-access')));
      await tester.pumpAndSettle();
      expect(find.text('ACCESS n1'), findsOneWidget);
    });

    testWidgets('tờ của cả chuỗi: ghi "Ghi chú chung của cả chuỗi", không có số lần', (tester) async {
      await pumpEditor(tester, source: EventNoteSource(event: event));
      expect(find.text('Ghi chú chung của cả chuỗi'), findsOneWidget);
      expect(find.textContaining('Lần '), findsNothing);
    });

    testWidgets('ghi chú thường: không có thẻ', (tester) async {
      await pumpEditor(tester);
      expect(find.byKey(const Key('event-note-header')), findsNothing);
    });
  });

  group('SCR-EVN-OFFLINE: chưa tải về máy', () {
    testWidgets('ngoại tuyến mà không mở được: báo chưa có dữ liệu, không phải ghi chú trống', (tester) async {
      await pumpEditor(tester, scenario: FakeDocumentsScenario.error, offline: true);
      expect(find.byKey(const Key('editor-not-downloaded')), findsOneWidget);
      expect(find.text('Chưa có dữ liệu của ghi chú này'), findsOneWidget);
      expect(find.text('Thử tải lại'), findsOneWidget);
      expect(find.text('Tiêu đề'), findsNothing, reason: 'không dựng khung ghi chú trống');
      expect(find.textContaining('Ngoại tuyến'), findsOneWidget, reason: 'vẫn có biển báo ngoại tuyến');
    });

    testWidgets('trực tuyến mà lỗi: vẫn là lỗi chung', (tester) async {
      await pumpEditor(tester, scenario: FakeDocumentsScenario.error);
      expect(find.byKey(const Key('editor-not-downloaded')), findsNothing);
      expect(find.text('Chưa mở được ghi chú'), findsOneWidget);
    });

    testWidgets('không có quyền: giữ màn không có quyền kể cả khi ngoại tuyến', (tester) async {
      await pumpEditor(tester, scenario: FakeDocumentsScenario.noAccess, offline: true);
      expect(find.text('Bạn không có quyền xem ghi chú này'), findsOneWidget);
      expect(find.byKey(const Key('editor-not-downloaded')), findsNothing);
    });
  });

  group('SCR-EVN-ACCESS: ai xem và sửa', () {
    Future<void> pumpAccess(WidgetTester tester, {FakeMembersScenario s = FakeMembersScenario.normal}) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      router = GoRouter(initialLocation: '/access', routes: [GoRoute(path: '/access', builder: (_, _) => const EventNoteAccessPage(noteId: 'n1'))]);
      addTearDown(router.dispose);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          membersRepositoryProvider.overrideWithValue(FakeMembersRepository(s)),
          eventNoteSourceProvider.overrideWith((ref, id) => EventNoteSource(event: event, occurrenceStartUtc: occ, ordinal: 3)),
        ],
        child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), routerConfig: router),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pump(const Duration(milliseconds: 600));
    }

    testWidgets('liệt kê thành viên, mình lên đầu, quyền theo vai trò; người được mời vào sự kiện không đổi quyền', (tester) async {
      await pumpAccess(tester);
      expect(find.byKey(const Key('access-u1')), findsOneWidget);
      expect(find.textContaining('Quân Phạm · Bạn'), findsOneWidget);
      // u5 (Người xem) được mời vào sự kiện: có nhãn "Có trong sự kiện" nhưng chỉ có quyền Xem.
      final viewer = find.byKey(const Key('access-u5'));
      expect(find.descendant(of: viewer, matching: find.textContaining('Có trong sự kiện')), findsOneWidget);
      expect(find.descendant(of: viewer, matching: find.text('Xem')), findsOneWidget);
      expect(find.descendant(of: viewer, matching: find.text('Sửa')), findsNothing);
      // u3 (Người chỉnh sửa) không được mời nhưng vẫn sửa được.
      final editor = find.byKey(const Key('access-u3'));
      expect(find.descendant(of: editor, matching: find.text('Sửa')), findsOneWidget);
      expect(find.descendant(of: editor, matching: find.textContaining('Có trong sự kiện')), findsNothing);
      // Người bình luận: Xem + Bình luận.
      expect(find.descendant(of: find.byKey(const Key('access-u4')), matching: find.text('Bình luận')), findsOneWidget);
      expect(find.byKey(const Key('access-outsider')), findsOneWidget);
    });

    testWidgets('thứ tự: mình, rồi chủ sở hữu/quản trị viên/chỉnh sửa/bình luận/xem', (tester) async {
      await pumpAccess(tester);
      double y(String id) => tester.getTopLeft(find.byKey(Key('access-$id'))).dy;
      expect(y('u1') < y('u2'), isTrue);
      expect(y('u2') < y('u3'), isTrue);
      expect(y('u3') < y('u4'), isTrue);
      expect(y('u4') < y('u5'), isTrue);
    });
  });
}
