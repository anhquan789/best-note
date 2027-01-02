import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/features/folders/folders_page.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q280: kéo tay cầm để đổi thứ tự thư mục.
class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);

  Future<ProviderContainer> boot(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, List<String> names = const ['Một', 'Hai', 'Ba']}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(() => _Role(role)),
      syncBlockProvider.overrideWithValue(SyncBlock.none),
    ]);
    addTearDown(c.dispose);
    await tester.runAsync(() async {
      for (final n in names) {
        await c.read(foldersRepositoryProvider).create(n, 1);
      }
      await c.read(appDatabaseProvider).customStatement('DELETE FROM outbox');
    });
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: FoldersPage()))));
    for (var i = 0; i < 4; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(milliseconds: 300));
    }
    return c;
  }

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 5; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
      await tester.pump(const Duration(milliseconds: 250));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  List<String> shown(WidgetTester tester, List<String> names) => [...names]..sort((a, b) => tester.getTopLeft(find.text(a)).dy.compareTo(tester.getTopLeft(find.text(b)).dy));

  Finder handle(String id) => find.byKey(Key('folder-drag-$id'));

  Future<List<String>> ids(WidgetTester tester, ProviderContainer c) async => (await tester.runAsync(() async => [for (final f in await c.read(foldersRepositoryProvider).load()) f.id]))!;

  Future<List<OutboxOp>> ops(WidgetTester tester, ProviderContainer c) async => (await tester.runAsync(() => c.read(appDatabaseProvider).outbox.byStatus(OutboxStatus.pending)))!;

  testWidgets('kéo tay cầm đổi thứ tự; một lần kéo chỉ ghi một thao tác thứ tự cuối; Hoàn tác trả về như cũ', (tester) async {
    final c = await boot(tester);
    final before = await ids(tester, c);
    expect(shown(tester, ['Một', 'Hai', 'Ba']), ['Một', 'Hai', 'Ba']);
    final g = await tester.startGesture(tester.getCenter(handle(before[0])));
    await tester.pump(const Duration(milliseconds: 50));
    for (var i = 0; i < 10; i++) {
      await g.moveBy(const Offset(0, 17));
      await tester.pump(const Duration(milliseconds: 50));
    }
    await g.up();
    await settle(tester);
    expect(shown(tester, ['Một', 'Hai', 'Ba']), ['Hai', 'Ba', 'Một']);
    expect(await ids(tester, c), [before[1], before[2], before[0]]);
    final queued = await ops(tester, c);
    expect([for (final o in queued) (o.entity, o.entityId)], [('folders', 'order')]);
    await tester.tap(find.text('Hoàn tác'));
    await settle(tester);
    expect(await ids(tester, c), before);
    expect(shown(tester, ['Một', 'Hai', 'Ba']), ['Một', 'Hai', 'Ba']);
    await close(tester);
  });

  testWidgets('thả lại đúng chỗ cũ: không ghi gì, không báo', (tester) async {
    final c = await boot(tester);
    final g = await tester.startGesture(tester.getCenter(handle((await ids(tester, c))[1])));
    await tester.pump(const Duration(milliseconds: 50));
    await g.moveBy(const Offset(0, 6));
    await tester.pump(const Duration(milliseconds: 50));
    await g.up();
    await settle(tester);
    expect(await ops(tester, c), isEmpty);
    expect(find.text('Hoàn tác'), findsNothing);
    await close(tester);
  });

  testWidgets('người chỉ xem không thấy tay cầm; chỉ có một thư mục thì cũng không', (tester) async {
    var c = await boot(tester, role: WorkspaceRole.viewer);
    for (final id in await ids(tester, c)) {
      expect(handle(id), findsNothing);
    }
    await close(tester);
    c = await boot(tester, names: ['Riêng']);
    expect(handle((await ids(tester, c)).single), findsNothing);
    await close(tester);
  });

  testWidgets('tay cầm đủ 44dp; hai mục "Đưa lên"/"Đưa xuống" còn trong ⋮; câu gợi ý nói cách kéo', (tester) async {
    final c = await boot(tester);
    final first = (await ids(tester, c)).first;
    expect(tester.getSize(handle(first)).shortestSide, greaterThanOrEqualTo(44));
    expect(find.text('Giữ và kéo tay cầm ở cuối dòng để sắp xếp lại.'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Thao tác thư mục Một'));
    await tester.pumpAndSettle();
    expect(find.text('Đưa lên'), findsOneWidget);
    expect(find.text('Đưa xuống'), findsOneWidget);
    await close(tester);
  });
}
