import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/meeting/event_note_series.dart' show EventNoteLinkState;
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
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
  await tester.binding.setSurfaceSize(const Size(390, 844));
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
    GoRoute(path: '/notes/edit/:id/:sub', builder: (_, s) => Scaffold(body: Text('ROUTE:${s.pathParameters['sub']}'))),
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


const quick = ['chip-attachments', 'chip-images', 'chip-comments'];
const more = {'chip-versions': 'versions', 'chip-checkdue': 'checkdue', 'chip-links': 'links', 'chip-export': 'export', 'chip-lock': 'lock', 'chip-find': 'find', 'chip-toevent': 'toevent', 'chip-collapse': 'collapse'};

Future<void> openMore(WidgetTester tester) async {
  await tester.ensureVisible(find.byKey(const Key('chip-more')));
  await tester.pump();
  await tester.tap(find.byKey(const Key('chip-more')));
  await tester.pumpAndSettle();
}

/// Q122: đầu màn soạn ghi chú gọn: chỉ giữ nhanh Tệp đính kèm, Ảnh, Bình luận và một nút "Thêm" mở menu các thao tác còn lại.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('hàng nút đầu trang chỉ có Tệp đính kèm, Ảnh, Bình luận và nút Thêm; các nút ít dùng không còn ở hàng', (tester) async {
    await pump(tester);
    for (final k in quick) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
    }
    expect(find.byKey(const Key('chip-more')), findsOneWidget);
    for (final k in more.keys) {
      expect(find.byKey(Key(k)), findsNothing, reason: '$k chỉ có trong menu');
    }
  });

  testWidgets('chiều cao khối nút đầu trang ≤ 15% màn ở 390x844 (trước đây khoảng 40%)', (tester) async {
    await pump(tester);
    final h = tester.getSize(find.byKey(const Key('attach-chips'))).height;
    expect(h, lessThanOrEqualTo(844 * .15), reason: 'cao ${h}dp');
  });

  for (final e in more.entries) {
    testWidgets('${e.key}: vẫn mở được qua menu Thêm', (tester) async {
      await pump(tester);
      await openMore(tester);
      expect(find.byKey(Key(e.key)), findsOneWidget, reason: e.key);
      await tester.ensureVisible(find.byKey(Key(e.key)));
      await tester.tap(find.byKey(Key(e.key)));
      await tester.pumpAndSettle();
      expect(find.text('ROUTE:${e.value}'), findsOneWidget, reason: e.key);
      await tester.pump(const Duration(seconds: 3));
    });
  }

  const routes = {'chip-attachments': 'attachments', 'chip-images': 'images', 'chip-comments': 'comments'};
  for (final e in routes.entries) {
    testWidgets('${e.key}: nút nhanh vẫn mở thẳng trang của nó', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(Key(e.key)));
      await tester.pumpAndSettle();
      expect(find.text('ROUTE:${e.value}'), findsOneWidget, reason: e.key);
      await tester.pump(const Duration(seconds: 3));
    });
  }

  testWidgets('ghi chú không có việc: menu không có "Việc có hạn"; người chỉ xem vẫn có nút Thêm', (tester) async {
    await pump(tester, args: const EditorArgs(noteId: 'n2'), role: WorkspaceRole.viewer);
    expect(find.byKey(const Key('chip-more')), findsOneWidget);
    await openMore(tester);
    expect(find.byKey(const Key('chip-checkdue')), findsNothing);
    expect(find.byKey(const Key('chip-export')), findsOneWidget);
  });

  testWidgets('nút Thêm và menu có nhãn Semantics; đóng menu bằng nút Đóng', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    expect(tester.getSemantics(find.byKey(const Key('chip-more'))).label, contains('Thêm'));
    await openMore(tester);
    expect(find.text('Thao tác khác'), findsOneWidget);
    await tester.tap(find.byKey(const Key('more-close')));
    await tester.pumpAndSettle();
    expect(find.text('Thao tác khác'), findsNothing);
    h.dispose();
  });

  for (final lang in ['en', 'ja']) {
    test('chuỗi mới có đủ ở $lang', () async {
      final l = await AppLocalizations.delegate.load(Locale(lang));
      expect(l.edMoreChip, isNotEmpty);
      expect(l.edMoreTitle, isNotEmpty);
    });
  }

  for (final dark in [false, true]) {
    for (final scale in [1.0, 2.0]) {
      testWidgets('đầu trang và menu không tràn (dark=$dark, chữ x$scale)', (tester) async {
        await pump(tester, dark: dark, scale: scale);
        expect(tester.takeException(), isNull);
        await openMore(tester);
        expect(find.byKey(const Key('chip-export')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
