import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/meeting/event_note_series.dart' show EventNoteLinkState;
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/fake/fake_share_repository.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/share_providers.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/core/widgets/share_note_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

void main() {
  setUpAll(loadTestFonts);

  group('tên miền chia sẻ theo flavor', () {
    test('prod chưa có tên miền thật nên shareHost = null (không dùng teamnotes.example)', () {
      expect(AppEnv.prod.shareHost, isNull);
    });

    test('dev và staging có tên miền thử riêng, khác nhau', () {
      expect(AppEnv.dev.shareHost, isNotNull);
      expect(AppEnv.staging.shareHost, isNotNull);
      expect(AppEnv.dev.shareHost, isNot(AppEnv.staging.shareHost));
    });

    test('shareHostProvider và shareAvailableProvider theo flavor', () {
      for (final env in [AppEnv.dev, AppEnv.staging, AppEnv.prod]) {
        final c = ProviderContainer(overrides: [appEnvProvider.overrideWithValue(env)]);
        addTearDown(c.dispose);
        expect(c.read(shareHostProvider), env.shareHost, reason: env.flavor.name);
        expect(c.read(shareAvailableProvider), env.shareHost != null, reason: env.flavor.name);
      }
    });
  });

  testWidgets('prod: sheet chia sẻ báo chưa khả dụng, không có liên kết hay nút sao chép', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [
        appEnvProvider.overrideWithValue(AppEnv.prod),
        shareRepositoryProvider.overrideWithValue(FakeShareRepository()),
        currentRoleProvider.overrideWith(_Owner.new),
      ],
      child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: ShareNoteSheet(noteId: 'n1', title: 'Họp'))),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('share-unavailable')), findsOneWidget);
    expect(find.text('Sao chép liên kết'), findsNothing);
    // Gỡ cây và chờ hết bộ hẹn giờ hoạt ảnh (250 ms) trước khi test kết thúc.
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
  });

  testWidgets('prod: trình soạn thảo ẩn nút Chia sẻ; dev vẫn có', (tester) async {
    for (final (env, expected) in [(AppEnv.prod, false), (AppEnv.dev, true)]) {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final router = GoRouter(initialLocation: '/page', routes: [
        GoRoute(path: '/page', builder: (_, _) => const Scaffold(body: EditorPage(args: EditorArgs(noteId: 'n1')))),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        overrides: [
          appEnvProvider.overrideWithValue(env),
          noteDocumentsRepositoryProvider.overrideWithValue(FakeNoteDocumentsRepository()),
          eventNoteSourceProvider.overrideWith((ref, id) => null),
    eventNoteLinkStateProvider.overrideWith((ref, id) => EventNoteLinkState.none),
          currentRoleProvider.overrideWith(_Owner.new),
        ],
        child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      expect(find.bySemanticsLabel('Chia sẻ'), expected ? findsOneWidget : findsNothing, reason: env.flavor.name);
    }
  });
}
