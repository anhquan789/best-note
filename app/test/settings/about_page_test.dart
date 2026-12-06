import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/settings/about_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Offline extends OfflineNotifier {
  @override
  bool build() => true;
}

Future<(GoRouter, List<String>)> open(WidgetTester tester, {bool offline = false, double scale = 1, AppEnv? env}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final copied = <String>[];
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') copied.add((call.arguments as Map)['text'] as String);
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: AboutPage())),
    GoRoute(path: '/legal', builder: (_, s) => Scaffold(body: Text('LEGAL ${s.uri.queryParameters['tab']}'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      if (env != null) appEnvProvider.overrideWithValue(env),
      appInfoProvider.overrideWithValue(const AppInfo(version: '2.3.4', build: '77', platform: 'iOS')),
      if (offline) offlineProvider.overrideWith(_Offline.new),
    ],
    child: MaterialApp.router(
      theme: buildTheme(Brightness.light),
      routerConfig: router,
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  await tester.pump();
  return (router, copied);
}

void main() {
  setUpAll(loadTestFonts);

  test('mục "Về ứng dụng và phiên bản" dẫn tới màn thật và không cần đăng nhập', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'about');
    expect(item.route, '/settings/about');
    expect(item.needsAuth, isFalse);
  });

  testWidgets('hiện tên app và phiên bản (bản dựng) lấy từ appInfo', (tester) async {
    await open(tester);
    expect(find.text('Team Calendar Notes'), findsOneWidget);
    expect(find.textContaining('2.3.4 (77)'), findsWidgets);
  });

  testWidgets('"Sao chép thông tin" đưa tên app, phiên bản, bản dựng, nền tảng vào bộ nhớ tạm', (tester) async {
    final (_, copied) = await open(tester);
    await tester.ensureVisible(find.byKey(const Key('about-copy-info')));
    await tester.tap(find.byKey(const Key('about-copy-info')));
    await tester.pump();
    expect(copied, hasLength(1));
    for (final part in ['Team Calendar Notes', '2.3.4', '77', 'iOS']) {
      expect(copied.single, contains(part), reason: part);
    }
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('chạm email hỗ trợ sao chép địa chỉ và báo đã sao chép', (tester) async {
    final (_, copied) = await open(tester);
    await tester.ensureVisible(find.byKey(const Key('about-mail')));
    await tester.tap(find.byKey(const Key('about-mail')));
    await tester.pump();
    expect(copied, ['support@teamnotes.example']);
    expect(find.byType(SnackBar), findsOneWidget);
  });

  testWidgets('bản prod chưa có email hỗ trợ thật thì ẩn dòng email', (tester) async {
    await open(tester, env: AppEnv.prod);
    expect(find.byKey(const Key('about-mail')), findsNothing);
    expect(find.byKey(const Key('about-copy-info')), findsOneWidget);
  });

  testWidgets('chính sách và điều khoản mở đúng tab của trang pháp lý', (tester) async {
    final (router, _) = await open(tester);
    await tester.ensureVisible(find.byKey(const Key('about-privacy')));
    await tester.tap(find.byKey(const Key('about-privacy')));
    await tester.pumpAndSettle();
    expect(find.text('LEGAL privacy'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('about-terms')));
    await tester.tap(find.byKey(const Key('about-terms')));
    await tester.pumpAndSettle();
    expect(find.text('LEGAL terms'), findsOneWidget);
  });

  testWidgets('ngoại tuyến: có biểu ngữ báo liên kết web chưa mở được; các mục cục bộ vẫn dùng được', (tester) async {
    final (_, copied) = await open(tester, offline: true);
    expect(find.byKey(const Key('about-offline')), findsOneWidget);
    await tester.ensureVisible(find.byKey(const Key('about-mail')));
    await tester.tap(find.byKey(const Key('about-mail')));
    await tester.pump();
    expect(copied, isNotEmpty);
  });

  testWidgets('hàng đủ 44dp; 200% không tràn', (tester) async {
    await open(tester, scale: 2);
    expect(tester.takeException(), isNull);
    for (final k in ['about-mail', 'about-privacy', 'about-terms']) {
      await tester.scrollUntilVisible(find.byKey(Key(k)), 200, scrollable: find.byType(Scrollable).first);
      expect(tester.getSize(find.byKey(Key(k))).height, greaterThanOrEqualTo(44), reason: k);
    }
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -900));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
