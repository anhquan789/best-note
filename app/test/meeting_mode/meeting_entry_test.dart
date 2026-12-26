import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_attachments_repository.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/meeting/event_note_series.dart' show EventNoteLinkState;
import 'package:best_note/data/meeting/event_note_source.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/features/editor/editor_page.dart';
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

late GoRouter router;
String get location => router.routerDelegate.currentConfiguration.last.matchedLocation;

final event = CalendarEvent.timed(id: 'e1', title: 'Họp tuần', startUtc: DateTime.utc(2026, 10, 2, 2), endUtc: DateTime.utc(2026, 10, 2, 3), tz: 'Asia/Ho_Chi_Minh');

Future<void> pump(WidgetTester tester, {EditorArgs args = const EditorArgs(noteId: 'n1'), WorkspaceRole role = WorkspaceRole.owner, bool fromEvent = false, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
    GoRoute(path: '/page', builder: (_, _) => Scaffold(body: EditorPage(args: args))),
    GoRoute(path: '/notes/edit/:id/meeting', builder: (_, s) => Text('MEETING ${s.pathParameters['id']}')),
    GoRoute(path: '/notes/edit/:id/toevent', builder: (_, s) => Text('TOEVENT ${s.pathParameters['id']}')),
    GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      noteDocumentsRepositoryProvider.overrideWithValue(FakeNoteDocumentsRepository()),
      attachmentsRepositoryProvider.overrideWithValue(FakeAttachmentsRepository(seed: false)),
      currentRoleProvider.overrideWith(() => _Role(role)),
      noteRejectedProvider('n1').overrideWith((ref) async => null),
      eventNoteSourceProvider.overrideWith((ref, id) => fromEvent && id == 'n1' ? EventNoteSource(event: event) : null),
      eventNoteLinkStateProvider.overrideWith((ref, id) => EventNoteLinkState.none),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      routerConfig: router,
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  router.go('/page');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}


/// Q122: các chip ít dùng nằm trong menu "Thêm" (nút `chip-more`).
Future<void> openMore(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('chip-more')));
  await tester.pump();
  await tester.tap(find.byKey(const Key('chip-more')));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('chip "Chữ thành sự kiện" mở đúng màn của đúng ghi chú', (tester) async {
    await pump(tester);
    await openMore(tester);
    await tester.ensureVisible(find.byKey(const Key('chip-toevent')));
    await tester.tap(find.byKey(const Key('chip-toevent')));
    await tester.pumpAndSettle();
    expect(location, '/notes/edit/n1/toevent');
    await unmount(tester);
  });

  testWidgets('ghi chú mới chưa lưu: không có chip; mọi vai trò đều thấy chip với ghi chú đã lưu', (tester) async {
    await pump(tester, args: const EditorArgs());
    expect(find.byKey(const Key('chip-toevent')), findsNothing);
    await unmount(tester);
    for (final r in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
      await pump(tester, role: r);
      await openMore(tester);
      expect(find.byKey(const Key('chip-toevent')), findsOneWidget, reason: r.name);
      await unmount(tester);
    }
  });

  testWidgets('ghi chú thuộc sự kiện: có nút "Chế độ họp" mở đúng màn', (tester) async {
    await pump(tester, fromEvent: true);
    expect(find.byKey(const Key('event-note-meeting')), findsOneWidget);
    await tester.tap(find.byKey(const Key('event-note-meeting')));
    await tester.pumpAndSettle();
    expect(location, '/notes/edit/n1/meeting');
    await unmount(tester);
  });

  testWidgets('ghi chú thường: không có nút "Chế độ họp"', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('event-note-meeting')), findsNothing);
    await unmount(tester);
  });

  testWidgets('ở 200% không tràn', (tester) async {
    await pump(tester, fromEvent: true, scale: 2);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
