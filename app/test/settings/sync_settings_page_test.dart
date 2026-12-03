import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/providers/sync_settings_providers.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:best_note/features/settings/sync_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

final t0 = DateTime(2026, 12, 3, 10);

Future<(ProviderContainer, GoRouter)> open(WidgetTester tester, {double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), clockProvider.overrideWithValue(() => t0)]);
  addTearDown(c.dispose);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SyncSettingsPage())),
    GoRoute(path: '/notes/sync', builder: (_, _) => const Scaffold(body: Text('SYNC CENTER'))),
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
  return (c, router);
}

void main() {
  setUpAll(loadTestFonts);

  test('mục "Đồng bộ và tiết kiệm dữ liệu" trong Cài đặt dẫn tới màn thật', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'sync');
    expect(item.route, '/settings/sync');
  });

  testWidgets('hai công tắc (chỉ Wi-Fi, tiết kiệm dữ liệu) mặc định tắt; chạm hàng đổi và lưu', (tester) async {
    final (c, _) = await open(tester);
    expect(tester.widget<Switch>(find.byKey(const Key('sync-wifi-switch'))).value, isFalse);
    expect(tester.widget<Switch>(find.byKey(const Key('sync-low-switch'))).value, isFalse);
    await tester.tap(find.byKey(const Key('sync-low-row')));
    await tester.pump();
    expect(c.read(syncSettingsProvider).lowData, isTrue);
    await tester.tap(find.byKey(const Key('sync-wifi-row')));
    await tester.pump();
    expect(c.read(syncSettingsProvider).wifiOnly, isTrue);
  });

  testWidgets('dòng "Mạng di động" nêu đúng quy tắc đang áp dụng theo cài đặt', (tester) async {
    final (c, _) = await open(tester);
    String rule() => tester.widget<Text>(find.byKey(const Key('sync-rule-cellular'))).data!;
    expect(rule(), contains('bình thường'));
    c.read(syncSettingsProvider.notifier).setLowData(true);
    await tester.pump();
    expect(rule(), contains('ảnh và tệp lớn chờ Wi-Fi'));
    c.read(syncSettingsProvider.notifier).setWifiOnly(true);
    await tester.pump();
    expect(rule(), contains('chờ Wi-Fi'));
    expect(rule(), contains('Chỉ Wi-Fi'));
  });

  testWidgets('tạm dừng 1 giờ rồi tiếp tục ngay: thẻ tạm dừng hiện/ẩn, nút tương ứng', (tester) async {
    final (c, _) = await open(tester);
    expect(find.byKey(const Key('sync-resume-btn')), findsNothing);
    await tester.ensureVisible(find.byKey(const Key('sync-pause-btn')));
    await tester.tap(find.byKey(const Key('sync-pause-btn')));
    await tester.pump();
    expect(c.read(syncSettingsProvider).pausedUntil, t0.toUtc().add(const Duration(hours: 1)));
    expect(find.byKey(const Key('sync-resume-btn')), findsOneWidget);
    expect(find.byKey(const Key('sync-pause-btn')), findsNothing);
    await tester.tap(find.byKey(const Key('sync-resume-btn')));
    await tester.pump();
    expect(c.read(syncSettingsProvider).pausedUntil, isNull);
    expect(find.byKey(const Key('sync-pause-btn')), findsOneWidget);
  });

  testWidgets('liên kết Trung tâm đồng bộ mở đúng màn', (tester) async {
    await open(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('sync-center-link')), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(const Key('sync-center-link')));
    await tester.pumpAndSettle();
    expect(find.text('SYNC CENTER'), findsOneWidget);
  });

  testWidgets('hàng đủ 44dp; 200% không tràn', (tester) async {
    await open(tester, scale: 2);
    expect(tester.takeException(), isNull);
    for (final k in ['sync-wifi-row', 'sync-low-row', 'sync-center-link']) {
      await tester.scrollUntilVisible(find.byKey(Key(k)), 200, scrollable: find.byType(Scrollable).first);
      expect(tester.getSize(find.byKey(Key(k))).height, greaterThanOrEqualTo(44), reason: k);
    }
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
