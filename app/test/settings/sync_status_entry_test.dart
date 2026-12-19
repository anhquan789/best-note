import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:best_note/features/settings/settings_page.dart';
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

  test('mục "Trạng thái đồng bộ" dẫn tới trung tâm đồng bộ thật (/notes/sync)', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'sync-status');
    expect(item.route, '/notes/sync');
  });

  testWidgets('tìm "trang thai dong bo" rồi chạm kết quả thì mở trung tâm đồng bộ, không báo "sẽ có ở bước sau"', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer(overrides: [currentRoleProvider.overrideWith(_Owner.new)]);
    addTearDown(c.dispose);
    c.read(sessionProvider.notifier).signIn();
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SettingsPage())),
      GoRoute(path: '/notes/sync', builder: (_, _) => const Scaffold(body: Text('TRUNG TÂM ĐỒNG BỘ'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router)));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'trang thai dong bo');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Trạng thái đồng bộ').first);
    await tester.pumpAndSettle();
    expect(find.text('TRUNG TÂM ĐỒNG BỘ'), findsOneWidget);
    expect(find.text('Màn này sẽ có ở bước sau'), findsNothing);
  });
}
