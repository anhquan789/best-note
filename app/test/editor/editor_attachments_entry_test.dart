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

/// Lối vào SCR-NOTE-ATTACH và SCR-NOTE-IMAGE từ trình soạn thảo: hai chip kèm số lượng, chỉ với ghi chú đã lưu.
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

  testWidgets('ghi chú đã lưu: hai chip kèm số lượng (tệp tính cả ảnh)', (tester) async {
    await pump(tester);
    expect(find.text('Tệp đính kèm · 3'), findsOneWidget);
    expect(find.text('Ảnh · 1'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('chưa có tệp nào: chip vẫn có để thêm, số 0', (tester) async {
    await pump(tester, files: 0, images: 0);
    expect(find.text('Tệp đính kèm · 0'), findsOneWidget);
    expect(find.text('Ảnh · 0'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('chạm chip mở đúng màn của đúng ghi chú', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Tệp đính kèm · 3'));
    await tester.pumpAndSettle();
    expect(location, '/notes/edit/n1/attachments');
    expect(find.text('ATTACH n1'), findsOneWidget);
    router.go('/page');
    await tester.pumpAndSettle();
    await tester.tap(find.text('Ảnh · 1'));
    await tester.pumpAndSettle();
    expect(location, '/notes/edit/n1/images');
    await unmount(tester);
  });

  testWidgets('ghi chú mới chưa lưu: không có chip (chưa có mã để gắn tệp)', (tester) async {
    await pump(tester, args: const EditorArgs());
    expect(find.textContaining('Tệp đính kèm'), findsNothing);
    expect(find.textContaining('Ảnh ·'), findsNothing);
    await unmount(tester);
  });

  for (final r in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
    testWidgets('${r.name}: vẫn xem được tệp và ảnh qua chip', (tester) async {
      await pump(tester, role: r);
      expect(find.text('Tệp đính kèm · 3'), findsOneWidget);
      await unmount(tester);
    });
  }

  testWidgets('ở 200% không tràn', (tester) async {
    await pump(tester, scale: 2);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
