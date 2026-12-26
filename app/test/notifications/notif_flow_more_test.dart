import 'dart:io';

import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/notif_permission_flow.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:best_note/features/settings/notification_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../editor/editor_no_magic_numbers_test.dart' show magicStrokes;
import '../settings/settings_no_magic_numbers_test.dart' show magicNumbers;
import '../support/test_fonts.dart';

class Host {
  bool? result;
}

Future<Host> runFlow(WidgetTester tester, FakeReminderPermissionService svc) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final host = Host();
  await tester.pumpWidget(ProviderScope(
    overrides: [reminderPermissionServiceProvider.overrideWithValue(svc)],
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Scaffold(
        body: Consumer(builder: (context, ref, _) => Center(child: TextButton(onPressed: () async => host.result = await ensureReminderPermission(context, ref), child: const Text('Chạy')))),
      ),
    ),
  ));
  await tester.tap(find.text('Chạy'));
  await tester.pumpAndSettle();
  return host;
}

/// Danh sách dựng lười: cuộn tới khi thấy mục (không cuộn nếu đã thấy).
Future<void> showKey(WidgetTester tester, String k) async {
  final f = find.byKey(Key(k));
  if (f.evaluate().isEmpty && find.byType(Scrollable).evaluate().isNotEmpty) {
    final sc = find.byType(Scrollable).first;
    await tester.drag(sc, const Offset(0, 2000)); // về đầu danh sách
    await tester.pumpAndSettle();
    if (f.evaluate().isEmpty) await tester.scrollUntilVisible(f, 300, scrollable: sc);
  }
  await tester.ensureVisible(f);
}

Future<void> tapKey(WidgetTester tester, String k) async {
  await showKey(tester, k);
  await tester.tap(find.byKey(Key(k)));
  await tester.pumpAndSettle();
}

Future<FakeReminderPermissionService> openSettings(WidgetTester tester, ReminderPermission perm, {ReminderPermission? onRequest}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final svc = FakeReminderPermissionService(perm, onRequest: onRequest);
  await tester.pumpWidget(ProviderScope(
    overrides: [sharedPreferencesProvider.overrideWithValue(prefs), reminderPermissionServiceProvider.overrideWithValue(svc)],
    child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: NotificationSettingsPage())),
  ));
  await tester.pumpAndSettle();
  return svc;
}

/// Q26 (WP-11 lát 1): xem thử thông báo ở màn giải thích, hộp thoại hệ điều hành mô phỏng, lối vào từ Cài đặt.
void main() {
  setUpAll(loadTestFonts);

  group('SCR-NOTIF-PRIMER: xem thử thông báo', () {
    testWidgets('chạm một loại thì hiện thông báo mẫu của loại đó; chưa chạm thì chưa có', (tester) async {
      await runFlow(tester, FakeReminderPermissionService(ReminderPermission.notDetermined));
      expect(find.byKey(const Key('notif-preview-card')), findsNothing);
      await tapKey(tester, 'notif-preview-event');
      expect(find.byKey(const Key('notif-preview-card')), findsOneWidget);
      final eventText = tester.widget<Text>(find.byKey(const Key('notif-preview-title'))).data;
      await tapKey(tester, 'notif-preview-task');
      expect(tester.widget<Text>(find.byKey(const Key('notif-preview-title'))).data, isNot(eventText));
    });
    testWidgets('xem thử không hỏi hệ điều hành', (tester) async {
      final svc = FakeReminderPermissionService(ReminderPermission.notDetermined);
      await runFlow(tester, svc);
      await tapKey(tester, 'notif-preview-comment');
      expect(svc.requestCalls, 0);
    });
  });

  group('SCR-NOTIF-OSPROMPT: hộp thoại hệ điều hành mô phỏng (chỉ bản debug)', () {
    testWidgets('bản giả tương tác: "Bật thông báo" → hiện hộp thoại mô phỏng, CHƯA hỏi cho tới khi chọn; Cho phép → được cấp', (tester) async {
      final svc = FakeReminderPermissionService(ReminderPermission.notDetermined, onRequest: ReminderPermission.granted, interactive: true);
      final host = await runFlow(tester, svc);
      await tapKey(tester, 'notif-primer-yes');
      expect(find.byKey(const Key('notif-osprompt')), findsOneWidget);
      expect(svc.requestCalls, 0);
      await tapKey(tester, 'osprompt-allow');
      expect(svc.requestCalls, 1);
      expect(host.result, isTrue);
      expect(find.byKey(const Key('notif-osprompt')), findsNothing);
    });
    testWidgets('Không cho phép → bị từ chối, flow trả false, không bật lại', (tester) async {
      final svc = FakeReminderPermissionService(ReminderPermission.notDetermined, interactive: true);
      final host = await runFlow(tester, svc);
      await tapKey(tester, 'notif-primer-yes');
      await tapKey(tester, 'osprompt-deny');
      expect(host.result, isFalse);
      expect(await svc.status(), isNot(ReminderPermission.granted));
    });
    testWidgets('bản giả không tương tác (test thường): không có hộp thoại mô phỏng', (tester) async {
      final svc = FakeReminderPermissionService(ReminderPermission.notDetermined, onRequest: ReminderPermission.granted);
      await runFlow(tester, svc);
      await tapKey(tester, 'notif-primer-yes');
      expect(find.byKey(const Key('notif-osprompt')), findsNothing);
      expect(svc.requestCalls, 1);
    });
  });

  group('SCR-NOTIF-SETTINGS: lối vào xin quyền từ Cài đặt', () {
    testWidgets('chưa hỏi: có nút "Bật thông báo"; chạm → màn giải thích → được cấp thì thẻ chuyển sang "đang bật"', (tester) async {
      final svc = await openSettings(tester, ReminderPermission.notDetermined, onRequest: ReminderPermission.granted);
      expect(find.byKey(const Key('notif-perm-unknown')), findsOneWidget);
      await tapKey(tester, 'notif-perm-enable');
      expect(find.byKey(const Key('notif-primer')), findsOneWidget);
      await tapKey(tester, 'notif-primer-yes');
      expect(svc.requestCalls, 1);
      await showKey(tester, 'notif-perm-ok');
      expect(find.byKey(const Key('notif-perm-ok')), findsOneWidget);
      expect(find.byKey(const Key('notif-perm-enable')), findsNothing);
    });
    testWidgets('chưa hỏi mà chọn "Để sau": vẫn ở trạng thái chưa cấp, không hỏi hệ điều hành', (tester) async {
      final svc = await openSettings(tester, ReminderPermission.notDetermined);
      await tapKey(tester, 'notif-perm-enable');
      await tapKey(tester, 'notif-primer-later');
      expect(svc.requestCalls, 0);
      expect(find.byKey(const Key('notif-perm-unknown')), findsOneWidget);
    });
    testWidgets('bị từ chối vĩnh viễn: có nút "Xem hướng dẫn" mở màn "Thông báo đang tắt"; mở Cài đặt rồi bật lại → thẻ "đang bật"', (tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final svc = FakeReminderPermissionService(ReminderPermission.permanentlyDenied, afterSettings: ReminderPermission.granted);
      await tester.pumpWidget(ProviderScope(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs), reminderPermissionServiceProvider.overrideWithValue(svc)],
        child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: NotificationSettingsPage())),
      ));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('notif-perm-denied')), findsOneWidget);
      await tapKey(tester, 'notif-perm-guide');
      expect(find.byKey(const Key('notif-denied')), findsOneWidget);
      expect(svc.openSettingsCalls, 0);
      await tapKey(tester, 'notif-denied-open');
      expect(svc.openSettingsCalls, 1);
      await showKey(tester, 'notif-perm-ok');
      expect(find.byKey(const Key('notif-perm-ok')), findsOneWidget);
    });
    testWidgets('đã cấp: không có nút bật', (tester) async {
      await openSettings(tester, ReminderPermission.granted);
      expect(find.byKey(const Key('notif-perm-enable')), findsNothing);
      expect(find.byKey(const Key('notif-perm-guide')), findsNothing);
    });
  });

  test('luồng xin quyền không còn số cứng (khoảng cách, cỡ chữ, độ dày viền) — dùng token', () {
    final src = File('lib/core/widgets/notif_permission_flow.dart').readAsStringSync();
    expect(magicNumbers(src), isEmpty);
    expect(magicStrokes(src), isEmpty);
  });

  testWidgets('chưa có dịch vụ thông báo nào được cấp: thẻ quyền báo chưa khả dụng, không có nút bật', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs), allowFakeRemindersProvider.overrideWithValue(false), reminderSchedulerProvider.overrideWithValue(null), reminderPermissionServiceProvider.overrideWithValue(null)],
      child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: NotificationSettingsPage())),
    ));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('notif-perm-enable')), findsNothing);
    expect(find.textContaining('chưa khả dụng'), findsOneWidget);
  });
}
