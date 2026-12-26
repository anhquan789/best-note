import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/providers/share_link_providers.dart';
import 'package:best_note/features/workspace/create_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q266: "Mời thành viên" sau khi tạo không gian mở màn mời, không phải Ghi chú.
Future<(ProviderContainer, GoRouter)> _created(WidgetTester tester, {List<Object> overrides = const []}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(initialLocation: '/create', routes: [
    GoRoute(path: '/create', builder: (_, _) => const Scaffold(body: CreatePage())),
    GoRoute(path: '/notes', builder: (_, _) => const Scaffold(body: Text('NOTES'))),
    GoRoute(path: '/settings/members/invite', builder: (_, _) => const Scaffold(body: Text('INVITE'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(overrides: [...overrides.cast()], child: MaterialApp.router(routerConfig: router, theme: buildTheme(Brightness.light))));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.enterText(find.byType(TextField), 'Studio Hoa Mai');
  await tester.tap(find.text('Tạo không gian làm việc').last);
  await tester.pump(const Duration(seconds: 1));
  await tester.pump(const Duration(seconds: 1));
  return (ProviderScope.containerOf(tester.element(find.byType(CreatePage))), router);
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('mở màn mời; Quay lại thì vào app', (tester) async {
    final (c, router) = await _created(tester);
    await tester.tap(find.text('Mời thành viên'));
    await _settle(tester);
    expect(find.text('INVITE'), findsOneWidget);
    expect(c.read(sessionProvider).workspaceChosen, isTrue);
    router.pop();
    await _settle(tester);
    expect(find.text('NOTES'), findsOneWidget);
  });

  testWidgets('chưa mời được: không có nút mời, vẫn vào được Ghi chú', (tester) async {
    await _created(tester, overrides: [inviteLinkGatewayProvider.overrideWithValue(null)]);
    expect(find.text('Mời thành viên'), findsNothing);
    expect(find.text('Mời người đầu tiên'), findsNothing);
    expect(find.text('Để sau, vào ghi chú'), findsNothing, reason: 'không có gì để làm sau');
    await tester.tap(find.text('Mở ghi chú'));
    await _settle(tester);
    expect(find.text('NOTES'), findsOneWidget);
  });
}
