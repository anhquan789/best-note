import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_devices_gateway.dart';
import 'package:best_note/data/providers/devices_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/features/settings/devices_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class TestOffline extends OfflineNotifier {
  TestOffline(this.v);
  final bool v;
  @override
  bool build() => v;
}

final t0 = DateTime.utc(2026, 12, 10, 3);

Future<FakeDevicesGateway> open(WidgetTester tester, {bool offline = false, bool release = false, double scale = 1, Brightness b = Brightness.light}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final gw = FakeDevicesGateway(now: () => t0);
  final c = ProviderContainer(overrides: [
    offlineProvider.overrideWith(() => TestOffline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (!release) devicesGatewayProvider.overrideWithValue(gw),
    clockProvider.overrideWithValue(() => t0),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildTheme(b),
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: const Scaffold(body: DevicesPage()),
    ),
  ));
  await tester.pump();
  await tester.pump();
  return gw;
}

/// SCR-SET-DEVICES
void main() {
  setUpAll(loadTestFonts);

  test('mục "Thiết bị đã đăng nhập" trong Cài đặt dẫn tới màn thật', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'devices');
    expect(item.route, '/settings/devices');
  });

  testWidgets('máy này hiện nhưng KHÔNG có nút đăng xuất; máy khác có', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('device-d-me')), findsOneWidget);
    expect(find.byKey(const Key('device-signout-d-me')), findsNothing);
    expect(find.byKey(const Key('device-signout-d-ipad')), findsOneWidget);
    expect(find.byKey(const Key('device-signout-d-pixel')), findsOneWidget);
  });

  testWidgets('đăng xuất một máy phải xác nhận; hủy thì không gọi cổng', (tester) async {
    final gw = await open(tester);
    await tester.tap(find.byKey(const Key('device-signout-d-ipad')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('devices-confirm-no')));
    await tester.pumpAndSettle();
    expect(gw.signedOut, isEmpty);
    expect(find.byKey(const Key('device-d-ipad')), findsOneWidget);
  });

  testWidgets('xác nhận thì máy đó biến mất khỏi danh sách', (tester) async {
    final gw = await open(tester);
    await tester.tap(find.byKey(const Key('device-signout-d-ipad')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('devices-confirm-yes')));
    await tester.pumpAndSettle();
    expect(gw.signedOut, ['d-ipad']);
    expect(find.byKey(const Key('device-d-ipad')), findsNothing);
    expect(find.byKey(const Key('device-d-me')), findsOneWidget);
  });

  testWidgets('đăng xuất tất cả máy khác: xác nhận rồi chỉ còn máy này', (tester) async {
    final gw = await open(tester);
    await tester.ensureVisible(find.byKey(const Key('devices-signout-all')));
    await tester.tap(find.byKey(const Key('devices-signout-all')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('devices-confirm-yes')));
    await tester.pumpAndSettle();
    expect(gw.signOutOthersCalls, 1);
    expect(find.byKey(const Key('device-d-pixel')), findsNothing);
    expect(find.byKey(const Key('devices-empty')), findsOneWidget);
  });

  testWidgets('ngoại tuyến: có biểu ngữ, nút đăng xuất bị khóa, không gọi cổng', (tester) async {
    final gw = await open(tester, offline: true);
    expect(find.byKey(const Key('devices-offline')), findsOneWidget);
    expect(find.byKey(const Key('devices-signout-all')), findsNothing);
    expect(gw.signedOut, isEmpty);
  });

  testWidgets('release chưa có cổng: báo chưa khả dụng', (tester) async {
    await open(tester, release: true);
    expect(find.byKey(const Key('devices-unavailable')), findsOneWidget);
  });

  testWidgets('chữ 200% và giao diện tối không tràn', (tester) async {
    await open(tester, scale: 2, b: Brightness.dark);
    expect(tester.takeException(), isNull);
  });
}
