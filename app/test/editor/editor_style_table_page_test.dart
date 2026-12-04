import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/meeting/event_note_series.dart' show EventNoteLinkState;
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/features/editor/editor_page.dart';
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

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<(ProviderContainer, FakeNoteDocumentsRepository)> pump(
  WidgetTester tester, {
  FakeDocumentsScenario scenario = FakeDocumentsScenario.normal,
  EditorArgs args = const EditorArgs(noteId: 'n1'),
  bool offline = false,
  WorkspaceRole role = WorkspaceRole.owner,
  bool dark = false,
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final repo = FakeNoteDocumentsRepository(scenario);
  final c = ProviderContainer(overrides: [
    eventNoteSourceProvider.overrideWith((ref, id) => null),
    eventNoteLinkStateProvider.overrideWith((ref, id) => EventNoteLinkState.none),
    noteDocumentsRepositoryProvider.overrideWithValue(repo),
    offlineProvider.overrideWith(() => _Offline(offline)),
    currentRoleProvider.overrideWith(() => _Role(role)),
  ]);
  addTearDown(c.dispose);
  final router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
    GoRoute(path: '/page', builder: (_, _) => Scaffold(body: EditorPage(args: args))),
    GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      routerConfig: router,
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  router.go('/page');
  await settle(tester);
  return (c, repo);
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

/// Chờ debounce tự lưu (600 ms) và thời gian lưu của repository giả.
Future<void> autosave(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 700));
  await tester.pump(const Duration(milliseconds: 300));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('chưa chạm khối nào: nút kiểu chữ nhắc chạm trước, nút bảng chèn bảng 3 × 3 ở cuối', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('tb-style')));
    await tester.pump();
    expect(find.text('Chạm vào một khối trước'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tb-table')));
    await tester.pump();
    expect(find.byKey(const Key('cell-2-2')), findsOneWidget);
    expect(find.byKey(const Key('cell-3-0')), findsNothing);
    await autosave(tester);
  });

  testWidgets('chèn bảng, gõ vào ô: tự lưu đúng nội dung bảng vào repository', (tester) async {
    final (_, repo) = await pump(tester);
    await tester.tap(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tb-table')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('cell-0-0')));
    await tester.enterText(find.byKey(const Key('cell-0-0')), 'Hạng mục');
    await tester.enterText(find.byKey(const Key('cell-1-1')), '45.000');
    await autosave(tester);
    // Bản giả đọc có độ trễ thật (Future.delayed): phải chạy ngoài đồng hồ giả của testWidgets.
    final saved = (await tester.runAsync(() => repo.load('n1')))!.blocks;
    final table = saved.firstWhere((b) => b.kind == DocBlockKind.table);
    expect(table.cells[0][0], 'Hạng mục');
    expect(table.cells[1][1], '45.000');
    expect(saved.indexOf(table), 2, reason: 'bảng chèn ngay sau khối đang chọn');
  });

  testWidgets('chọn khối rồi mở sheet kiểu chữ: tô sáng hiện trên khối bằng màu token và lưu', (tester) async {
    final (_, repo) = await pump(tester);
    await tester.tap(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tb-style')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('hl-2')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('style-close')));
    await tester.pumpAndSettle();
    final box = tester.widget<Container>(find.byKey(const Key('block-b2')));
    expect((box.decoration as BoxDecoration).color, AppTokens.light.successSoft);
    await autosave(tester);
    expect((await tester.runAsync(() => repo.load('n1')))!.blocks.firstWhere((b) => b.id == 'b2').highlight, 2);
  });

  testWidgets('đổi sang tiêu đề phụ và mono từ sheet', (tester) async {
    final (c, _) = await pump(tester);
    await tester.tap(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tb-style')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('style-subheading')));
    await tester.pump();
    expect(c.read(editorProvider(const EditorArgs(noteId: 'n1'))).requireValue.doc.blocks.firstWhere((b) => b.id == 'b2').kind, DocBlockKind.subheading);
    await tester.tap(find.byKey(const Key('style-mono')));
    await tester.pump();
    expect(c.read(editorProvider(const EditorArgs(noteId: 'n1'))).requireValue.doc.blocks.firstWhere((b) => b.id == 'b2').kind, DocBlockKind.mono);
    await tester.tap(find.byKey(const Key('style-close')));
    await tester.pumpAndSettle();
    await autosave(tester);
  });

  testWidgets('mục lục dùng cả tiêu đề phụ: đổi hai khối thành tiêu đề phụ vẫn đủ 3 tiêu đề để hiện mục lục', (tester) async {
    final (c, _) = await pump(tester);
    final n = c.read(editorProvider(const EditorArgs(noteId: 'n1'))).requireValue;
    expect(n.doc.blocks.where((b) => b.isHeadingLike).length, 2);
    await tester.tap(find.widgetWithText(TextField, 'Ra bản beta trước 15/12.'));
    await tester.pump();
    c.read(editorProvider(const EditorArgs(noteId: 'n1')).notifier).setKind('b2', DocBlockKind.subheading);
    await tester.pump();
    expect(find.bySemanticsLabel('Mục lục'), findsOneWidget);
    await autosave(tester);
  });

  testWidgets('vai trò chỉ xem: không có nút kiểu chữ và bảng', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.byKey(const Key('tb-style')), findsNothing);
    expect(find.byKey(const Key('tb-table')), findsNothing);
  });

  testWidgets('ở 200% chữ thanh công cụ và bảng không tràn', (tester) async {
    await pump(tester, scale: 2);
    await tester.tap(find.byKey(const Key('tb-table')));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await autosave(tester);
  });
}
