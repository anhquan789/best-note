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

/// Ghi chú vừa tạo (mã ở đường dẫn còn rỗng): chip đầu trang phải mở đúng ghi chú đó, không ra "/notes/edit//…" (Q405).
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

void main() {
  setUpAll(loadTestFonts);

  for (final (chip, seg) in [('chip-attachments', 'ATTACH'), ('chip-images', 'IMAGES')]) {
    testWidgets('ghi chú vừa tạo: $chip mở đúng ghi chú đó', (tester) async {
      await pump(tester, args: const EditorArgs(noteId: ''), files: 0, images: 0);
      await tester.enterText(find.byType(TextField).first, 'Ghi chú mới');
      await tester.pump(autosaveDelay);
      await tester.pump(const Duration(milliseconds: 500));
      await tester.tap(find.byKey(Key(chip)));
      await tester.pumpAndSettle();
      expect(find.textContaining(RegExp('^$seg .+')), findsOneWidget, reason: 'mã ghi chú không được rỗng');
      await unmount(tester);
    });
  }
}
