import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/privacy/privacy_state.dart';
import 'package:best_note/data/providers/privacy_providers.dart';
import 'package:best_note/features/auth/consent_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:best_note/features/settings/usage_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

Future<ProviderContainer> pumpApp(WidgetTester tester, Widget page, {double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 3, 9))]);
  addTearDown(c.dispose);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => page),
    GoRoute(path: '/intro', builder: (_, _) => const Scaffold(body: Text('INTRO'))),
    GoRoute(path: '/legal', builder: (_, _) => const Scaffold(body: Text('LEGAL'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      theme: buildTheme(Brightness.light),
      routerConfig: router,
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  await tester.pump();
  return c;
}

void main() {
  setUpAll(loadTestFonts);

  test('mục "Chia sẻ dữ liệu sử dụng" trong Cài đặt dẫn tới màn thật và không cần đăng nhập (lựa chọn của thiết bị)', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'usage');
    expect(item.route, '/settings/usage');
    expect(item.needsAuth, isFalse);
  });

  group('ConsentPage ghi lựa chọn', () {
    testWidgets('Đồng ý: chia sẻ dữ liệu bật, báo lỗi vẫn tắt (chọn riêng), có phiên bản chính sách', (tester) async {
      final c = await pumpApp(tester, const ConsentPage());
      await tester.tap(find.text('Đồng ý'));
      await tester.pump();
      final s = c.read(privacyProvider);
      expect([s.shareUsage, s.crashReports], [true, false]);
      expect(s.version, c.read(privacyPolicyVersionProvider));
      await tester.pump(const Duration(seconds: 1));
    });

    testWidgets('Không đồng ý: không chia sẻ gì nhưng vẫn ghi là ĐÃ chọn (không hỏi lại)', (tester) async {
      final c = await pumpApp(tester, const ConsentPage());
      await tester.tap(find.text('Không đồng ý'));
      await tester.pump();
      final s = c.read(privacyProvider);
      expect([s.shareUsage, s.crashReports], [false, false]);
      expect(needsChoice(s, currentVersion: c.read(privacyPolicyVersionProvider)), isFalse);
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('UsagePage', () {
    testWidgets('công tắc chia sẻ bật/tắt ghi lựa chọn kèm lịch sử; báo lỗi tắt khi chưa chia sẻ', (tester) async {
      final c = await pumpApp(tester, const UsagePage());
      expect(tester.widget<Switch>(find.byKey(const Key('usage-share-switch'))).value, isFalse);
      expect(tester.widget<Switch>(find.byKey(const Key('usage-crash-switch'))).onChanged, isNull, reason: 'khóa khi chưa chia sẻ');
      await tester.tap(find.byKey(const Key('usage-share-row')));
      await tester.pump();
      expect(c.read(privacyProvider).shareUsage, isTrue);
      expect(c.read(privacyProvider).history, hasLength(1));
      expect(find.byKey(const Key('usage-history-0')), findsOneWidget);
      await tester.tap(find.byKey(const Key('usage-crash-row')));
      await tester.pump();
      expect(c.read(privacyProvider).crashReports, isTrue);
      await tester.tap(find.byKey(const Key('usage-share-row')));
      await tester.pump();
      expect([c.read(privacyProvider).shareUsage, c.read(privacyProvider).crashReports], [false, false]);
      expect(c.read(privacyProvider).history, hasLength(3));
    });

    testWidgets('hàng đủ 44dp, có nhãn và trạng thái bật cho trình đọc màn hình', (tester) async {
      final handle = tester.ensureSemantics();
      await pumpApp(tester, const UsagePage());
      for (final k in ['usage-share-row', 'usage-crash-row']) {
        expect(tester.getSize(find.byKey(Key(k))).height, greaterThanOrEqualTo(44), reason: k);
      }
      expect(find.bySemanticsLabel(RegExp('Chia sẻ dữ liệu sử dụng')), findsWidgets);
      handle.dispose();
    });

    testWidgets('200% không tràn', (tester) async {
      await pumpApp(tester, const UsagePage(), scale: 2);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(Scrollable).first, const Offset(0, -500));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });
}
