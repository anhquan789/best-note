import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/notifications/notification_prefs.dart';
import 'package:best_note/data/providers/notification_prefs_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:best_note/features/settings/notification_settings_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

Future<(ProviderContainer, FakeReminderPermissionService)> open(WidgetTester tester, {ReminderPermission perm = ReminderPermission.granted, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final svc = FakeReminderPermissionService(perm);
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), reminderPermissionServiceProvider.overrideWithValue(svc)]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: const Scaffold(body: NotificationSettingsPage()),
    ),
  ));
  await tester.pump();
  await tester.pump();
  return (c, svc);
}

void main() {
  setUpAll(loadTestFonts);

  test('mục "Thông báo" trong Cài đặt dẫn tới màn thật', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'notif');
    expect(item.route, '/settings/notif');
  });

  testWidgets('sáu loại thông báo đều bật mặc định; chạm hàng đổi và lưu', (tester) async {
    final (c, _) = await open(tester);
    for (final k in NotifyKind.values) {
      expect(tester.widget<Switch>(find.byKey(Key('notif-kind-${k.name}-switch'))).value, isTrue, reason: k.name);
    }
    await tester.ensureVisible(find.byKey(const Key('notif-kind-mention-row')));
    await tester.tap(find.byKey(const Key('notif-kind-mention-row')));
    await tester.pump();
    expect(c.read(notificationPrefsProvider).isOn(NotifyKind.mention), isFalse);
    expect(tester.widget<Switch>(find.byKey(const Key('notif-kind-mention-switch'))).value, isFalse);
  });

  testWidgets('giờ yên lặng: công tắc bật hiện hai thanh trượt 0–23.5 (47 bước) với giờ hiện tại; tắt thì ẩn', (tester) async {
    final (c, _) = await open(tester);
    await tester.scrollUntilVisible(find.byKey(const Key('notif-quiet-start')), 200, scrollable: find.byType(Scrollable).first);
    final s = tester.widget<Slider>(find.byKey(const Key('notif-quiet-start')));
    expect([s.min, s.max, s.divisions, s.value], [0, 23.5, 47, 22]);
    expect(find.text('22:00'), findsOneWidget);
    expect(find.text('07:00'), findsOneWidget);
    s.onChanged!(21.5);
    await tester.pump();
    expect(c.read(notificationPrefsProvider).quiet.start, 21.5);
    expect(find.text('21:30'), findsOneWidget);
    await tester.tap(find.byKey(const Key('notif-quiet-row')));
    await tester.pump();
    expect(c.read(notificationPrefsProvider).quiet.enabled, isFalse);
    expect(find.byKey(const Key('notif-quiet-start')), findsNothing);
  });

  testWidgets('quyền hệ điều hành đã cấp: thẻ bình thường, không có cảnh báo', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('notif-perm-ok')), findsOneWidget);
    expect(find.byKey(const Key('notif-perm-denied')), findsNothing);
  });

  testWidgets('quyền hệ điều hành bị từ chối: cảnh báo có nút mở cài đặt máy', (tester) async {
    final (_, svc) = await open(tester, perm: ReminderPermission.permanentlyDenied);
    expect(find.byKey(const Key('notif-perm-denied')), findsOneWidget);
    await tester.tap(find.byKey(const Key('notif-perm-open-settings')));
    await tester.pump();
    expect(svc.openSettingsCalls, 1);
  });

  testWidgets('hàng đủ 44dp và 200% không tràn', (tester) async {
    await open(tester, scale: 2);
    expect(tester.takeException(), isNull);
    for (final k in ['notif-kind-invited-row', 'notif-quiet-row']) {
      await tester.scrollUntilVisible(find.byKey(Key(k)), 200, scrollable: find.byType(Scrollable).first);
      expect(tester.getSize(find.byKey(Key(k))).height, greaterThanOrEqualTo(44), reason: k);
    }
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -2000));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
