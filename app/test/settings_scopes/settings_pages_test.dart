import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:best_note/features/settings/layout_page.dart';
import 'package:best_note/features/settings/offline_prefs_page.dart';
import 'package:best_note/features/settings/scopes_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

Future<ProviderContainer> boot({bool offline = false, bool release = false}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (release) workspaceAdminRepositoryProvider.overrideWithValue(null), // ý của test: chưa có cổng máy chủ
  ]);
  addTearDown(c.dispose);
  c.listen(scopedSettingsProvider, (_, _) {});
  c.listen(workspacesProvider, (_, _) {});
  return c;
}

Future<void> pumpApp(WidgetTester tester, ProviderContainer c, Widget home, {double scale = 1, bool dark = false, Size size = const Size(402, 3200)}) async {
  win(tester, size);
  addTearDown(tester.view.reset);
  final router = GoRouter(initialLocation: '/x', routes: [
    GoRoute(path: '/x', builder: (_, _) => home),
    GoRoute(path: '/settings', builder: (_, _) => const Scaffold(body: Text('SETTINGS'))),
    GoRoute(path: '/settings/storage', builder: (_, _) => const Scaffold(body: Text('STORAGE'))),
  ]);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      routerConfig: router,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settle(tester);
}

/// Đặt kích thước cửa sổ logic (MediaQuery cũng đổi theo).
void win(WidgetTester tester, Size size) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
}

void main() {
  setUpAll(loadTestFonts);

  test('catalog: ba mục mới có route (SCR-SET-OFFLINE, SCR-SET-LAYOUT, SCR-SET-SCOPES)', () {
    final all = {for (final g in settingsGroups) for (final i in g.items) i.id: i};
    expect(all['offline']!.route, '/settings/offline');
    expect(all['layout']!.route, '/settings/layout');
    expect(all['scopes']!.route, '/settings/scopes');
  });

  group('SCR-SET-OFFLINE', () {
    testWidgets('liệt kê không gian (không gồm nơi đã gỡ), mặc định chưa giữ sẵn gì, 3 tháng', (tester) async {
      final c = await boot();
      await pumpApp(tester, c, const OfflinePrefsPage());
      for (final id in ['w1', 'w2', 'w3']) {
        expect(find.byKey(Key('offline-ws-$id-switch')), findsOneWidget, reason: id);
      }
      expect(find.byKey(const Key('offline-ws-w4-switch')), findsNothing);
      expect(find.text('Chưa giữ sẵn không gian nào'), findsOneWidget);
      expect(find.textContaining('3 tháng'), findsWidgets);
    });
    testWidgets('bật một không gian và đổi số tháng: tóm tắt và bộ lưu đúng', (tester) async {
      final c = await boot();
      await pumpApp(tester, c, const OfflinePrefsPage());
      await tapKey(tester, 'offline-ws-w1-switch');
      expect(c.read(offlinePrefsProvider).workspaceIds, ['w1']);
      await tapKey(tester, 'offline-months-6');
      expect(c.read(offlinePrefsProvider).months, 6);
      expect(find.text('Giữ sẵn 1 không gian · 6 tháng lịch'), findsOneWidget);
      await tapKey(tester, 'offline-ws-w1-switch');
      expect(find.text('Chưa giữ sẵn không gian nào'), findsOneWidget);
    });
    testWidgets('ngoại tuyến: vẫn chọn được, báo việc tải sẽ chờ có mạng', (tester) async {
      final c = await boot(offline: true);
      await pumpApp(tester, c, const OfflinePrefsPage());
      expect(find.byKey(const Key('offline-wait-note')), findsOneWidget);
      await tapKey(tester, 'offline-ws-w2-switch');
      expect(c.read(offlinePrefsProvider).workspaceIds, ['w2']);
    });
    testWidgets('có mạng: không có ghi chú chờ', (tester) async {
      final c = await boot();
      await pumpApp(tester, c, const OfflinePrefsPage());
      expect(find.byKey(const Key('offline-wait-note')), findsNothing);
    });
    testWidgets('Đặt lại nhóm Dữ liệu: về mặc định', (tester) async {
      final c = await boot();
      c.read(scopedSettingsProvider.notifier).setOfflineMonths(12);
      c.read(scopedSettingsProvider.notifier).toggleOfflineWorkspace('w1', known: {'w1'});
      await pumpApp(tester, c, const OfflinePrefsPage());
      await tapKey(tester, 'offline-reset');
      expect(c.read(offlinePrefsProvider).months, 3);
      expect(c.read(offlinePrefsProvider).workspaceIds, isEmpty);
    });
    testWidgets('Xem dữ liệu đã tải mở màn dung lượng', (tester) async {
      final c = await boot();
      await pumpApp(tester, c, const OfflinePrefsPage());
      await tapKey(tester, 'offline-open-storage');
      expect(find.text('STORAGE'), findsOneWidget);
    });
    testWidgets('release chưa có danh sách không gian: báo chưa khả dụng, số tháng vẫn chỉnh được', (tester) async {
      final c = await boot(release: true);
      await pumpApp(tester, c, const OfflinePrefsPage());
      expect(find.byKey(const Key('offline-no-workspaces')), findsOneWidget);
      await tapKey(tester, 'offline-months-12');
      expect(c.read(offlinePrefsProvider).months, 12);
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      final c = await boot(offline: true);
      await pumpApp(tester, c, const OfflinePrefsPage(), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-SET-LAYOUT', () {
    for (final (w, name) in [(402.0, 'Compact'), (700.0, 'Medium'), (900.0, 'Expanded')]) {
      testWidgets('cửa sổ rộng ${w.round()}dp: hiện lớp $name', (tester) async {
        final c = await boot();
        await pumpApp(tester, c, const LayoutPage(), size: Size(w, 1400));
                expect(find.descendant(of: find.byKey(const Key('layout-current')), matching: find.text(name)), findsOneWidget);
      });
    }
    testWidgets('nêu ba cỡ và ngưỡng', (tester) async {
      final c = await boot();
      await pumpApp(tester, c, const LayoutPage());
      expect(find.textContaining('600–839dp'), findsOneWidget);
      expect(find.textContaining('840dp'), findsWidgets);
    });
    testWidgets('chọn 3 hay 4 mục điều hướng: lưu ngay', (tester) async {
      final c = await boot();
      await pumpApp(tester, c, const LayoutPage());
      await tapKey(tester, 'layout-nav-4');
      expect(c.read(navItemCountProvider), 4);
      await tapKey(tester, 'layout-nav-3');
      expect(c.read(navItemCountProvider), 3);
    });
    testWidgets('xoay màn hình: chữ đang gõ, hộp thoại đang mở và vị trí cuộn không mất', (tester) async {
      final c = await boot();
      await pumpApp(tester, c, const LayoutPage(), size: const Size(402, 874));
      await tester.enterText(find.byKey(const Key('layout-demo-field')), 'họp kế hoạch quý 4 ・来週');
      await tapKey(tester, 'layout-demo-dialog');
      expect(find.byKey(const Key('layout-demo-dialog-open')), findsOneWidget);
      win(tester, const Size(874, 402));
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byKey(const Key('layout-demo-dialog-open')), findsOneWidget, reason: 'hộp thoại vẫn còn sau khi xoay');
      await tester.tap(find.byKey(const Key('layout-demo-dialog-close')));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(find.byKey(const Key('layout-demo-field'))).controller!.text, 'họp kế hoạch quý 4 ・来週');
      win(tester, const Size(402, 874));
      await tester.pumpAndSettle();
      expect(tester.widget<TextField>(find.byKey(const Key('layout-demo-field'))).controller!.text, 'họp kế hoạch quý 4 ・来週');
    });
    testWidgets('ngang ở chữ 200% tối không tràn', (tester) async {
      final c = await boot();
      await pumpApp(tester, c, const LayoutPage(), scale: 2, dark: true, size: const Size(874, 402));
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-SET-SCOPES', () {
    testWidgets('ba thẻ phạm vi: Tài khoản, Máy này, không gian đang mở (có tên)', (tester) async {
      final c = await boot();
      await pumpApp(tester, c, const ScopesPage());
      await tester.pump(const Duration(seconds: 1));
      for (final k in ['account', 'device', 'workspace']) {
        expect(find.byKey(Key('scope-card-$k')), findsOneWidget, reason: k);
      }
      expect(find.descendant(of: find.byKey(const Key('scope-card-workspace')), matching: find.textContaining('Studio Hoa Mai')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('scope-card-device')), matching: find.byKey(const Key('scope-row-nav_items'))), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('scope-card-account')), matching: find.byKey(const Key('scope-row-language'))), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('scope-card-workspace')), matching: find.byKey(const Key('scope-row-trash_days'))), findsOneWidget);
    });
    testWidgets('chưa đổi gì: nói chưa có gì khác mặc định', (tester) async {
      final c = await boot();
      await pumpApp(tester, c, const ScopesPage());
      expect(find.text('Chưa có gì đổi khác mặc định'), findsOneWidget);
    });
    testWidgets('đã đổi: liệt kê trong "khác mặc định"; Đặt lại Máy này xóa thay đổi của Máy', (tester) async {
      final c = await boot();
      c.read(scopedSettingsProvider.notifier).setNavItems(4);
      await pumpApp(tester, c, const ScopesPage());
      expect(find.byKey(const Key('scope-changed-nav_items')), findsOneWidget);
      expect(find.text('Chưa có gì đổi khác mặc định'), findsNothing);
      await tapKey(tester, 'scope-reset-device');
      expect(find.text('Chưa có gì đổi khác mặc định'), findsOneWidget);
      expect(c.read(navItemCountProvider), 3);
    });
    testWidgets('cài đặt của không gian này không hiện khi đang ở không gian khác', (tester) async {
      final c = await boot();
      c.read(scopedSettingsProvider.notifier).set(defTrashDays, 7, workspaceId: 'w1');
      await pumpApp(tester, c, const ScopesPage());
      expect(find.byKey(const Key('scope-changed-trash_days')), findsOneWidget);
      c.read(currentWorkspaceIdProvider.notifier).set('w2');
      await settle(tester);
      expect(find.byKey(const Key('scope-changed-trash_days')), findsNothing);
    });
    testWidgets('ngoại tuyến: nói cài đặt Máy này đổi được, Tài khoản và Không gian đồng bộ khi có mạng', (tester) async {
      final c = await boot(offline: true);
      await pumpApp(tester, c, const ScopesPage());
      expect(find.byKey(const Key('scopes-offline-note')), findsOneWidget);
    });
    testWidgets('nêu quy tắc: không gian được ưu tiên khi xung đột', (tester) async {
      final c = await boot();
      await pumpApp(tester, c, const ScopesPage());
      expect(find.textContaining('quy tắc của không gian được ưu tiên'), findsOneWidget);
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      final c = await boot(offline: true);
      c.read(scopedSettingsProvider.notifier).setNavItems(4);
      await pumpApp(tester, c, const ScopesPage(), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });
}
