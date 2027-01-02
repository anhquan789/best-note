import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_attachments_repository.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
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

/// Lối vào SCR-NOTE-FIND và SCR-NOTE-COLLAPSE từ trình soạn thảo: hai chip, chỉ với ghi chú đã lưu, mọi vai trò.
Future<void> pump(WidgetTester tester, {EditorArgs args = const EditorArgs(noteId: 'n1'), int files = 2, int images = 1, WorkspaceRole role = WorkspaceRole.owner, double scale = 1}) async {
  final repo = FakeAttachmentsRepository(seed: false);
  for (var i = 0; i < files; i++) {
    await repo.add('n1', name: 'tai-lieu-$i.pdf', sizeBytes: 1000);
  }
  for (var i = 0; i < images; i++) {
    await repo.add('n1', name: 'anh-$i.jpg', sizeBytes: 1000);
  }
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const SizedBox()),
    GoRoute(path: '/page', builder: (_, _) => Scaffold(body: EditorPage(args: args))),
    GoRoute(path: '/notes/edit/:id/attachments', builder: (_, s) => Text('ATTACH ${s.pathParameters['id']}')),
    GoRoute(path: '/notes/edit/:id/find', builder: (_, s) => Text('FIND ${s.pathParameters['id']}')),
    GoRoute(path: '/notes/edit/:id/collapse', builder: (_, s) => Text('COLLAPSE ${s.pathParameters['id']}')),
    GoRoute(path: '/notes/edit/:id/images', builder: (_, s) => Text('IMAGES ${s.pathParameters['id']}')),
    GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      noteDocumentsRepositoryProvider.overrideWithValue(FakeNoteDocumentsRepository()),
      attachmentsRepositoryProvider.overrideWithValue(repo),
      currentRoleProvider.overrideWith(() => _Role(role)),
      noteRejectedProvider('n1').overrideWith((ref) async => null),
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

  testWidgets('chạm chip "Tìm trong ghi chú" và "Gập/mở mục" mở đúng màn của đúng ghi chú', (tester) async {
    await pump(tester);
    await openMore(tester);
    await tester.tap(find.byKey(const Key('chip-find')));
    await tester.pumpAndSettle();
    expect(location, '/notes/edit/n1/find');
    router.go('/page');
    await tester.pumpAndSettle();
    await openMore(tester);
    await tester.tap(find.byKey(const Key('chip-collapse')));
    await tester.pumpAndSettle();
    expect(location, '/notes/edit/n1/collapse');
    await unmount(tester);
  });

  testWidgets('ghi chú mới chưa lưu: không có hai chip', (tester) async {
    await pump(tester, args: const EditorArgs());
    expect(find.byKey(const Key('chip-find')), findsNothing);
    expect(find.byKey(const Key('chip-collapse')), findsNothing);
    await unmount(tester);
  });

  for (final r in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
    testWidgets('${r.name}: vẫn tìm và gập được', (tester) async {
      await pump(tester, role: r);
      await openMore(tester);
      expect(find.byKey(const Key('chip-find')), findsOneWidget);
      expect(find.byKey(const Key('chip-collapse')), findsOneWidget);
      await unmount(tester);
    });
  }

  testWidgets('ở 200% không tràn', (tester) async {
    await pump(tester, scale: 2);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
