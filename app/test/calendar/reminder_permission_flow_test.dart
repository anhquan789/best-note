import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:best_note/core/widgets/notif_permission_flow.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

class FlowHost {
  bool? result;
  bool done = false;
}

/// Chạy [ensureReminderPermission] từ nút "Chạy" với dịch vụ quyền giả [service].
Future<FlowHost> run(WidgetTester tester, FakeReminderPermissionService service, {bool dark = false, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final host = FlowHost();
  await tester.pumpWidget(ProviderScope(
    overrides: [reminderPermissionServiceProvider.overrideWithValue(service)],
    child: MaterialApp(
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
      home: Scaffold(
        body: Consumer(
          builder: (context, ref, _) => Center(
            child: TextButton(
              onPressed: () async {
                host.result = await ensureReminderPermission(context, ref);
                host.done = true;
              },
              child: const Text('Chạy'),
            ),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('Chạy'));
  await tester.pumpAndSettle();
  return host;
}

Future<void> tapKey(WidgetTester tester, String k) async {
  await tester.ensureVisible(find.byKey(Key(k)));
  await tester.tap(find.byKey(Key(k)));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  testWidgets('đã cấp quyền: trả true ngay, không hiện màn nào', (tester) async {
    final s = FakeReminderPermissionService(ReminderPermission.granted);
    final h = await run(tester, s);
    expect(h.result, isTrue);
    expect(find.byKey(const Key('notif-primer')), findsNothing);
    expect(s.requestCalls, 0);
  });

  testWidgets('chưa hỏi: hiện màn giải thích; "Bật thông báo" hỏi hệ điều hành đúng một lần, được cấp → true', (tester) async {
    final s = FakeReminderPermissionService(ReminderPermission.notDetermined, onRequest: ReminderPermission.granted);
    final h = await run(tester, s);
    expect(find.byKey(const Key('notif-primer')), findsOneWidget);
    expect(s.requestCalls, 0, reason: 'chưa giải thích thì chưa hỏi');
    await tapKey(tester, 'notif-primer-yes');
    expect(s.requestCalls, 1);
    expect(h.result, isTrue);
  });

  testWidgets('primer: "Để sau" không hỏi hệ điều hành, trả false', (tester) async {
    final s = FakeReminderPermissionService(ReminderPermission.notDetermined, onRequest: ReminderPermission.granted);
    final h = await run(tester, s);
    await tapKey(tester, 'notif-primer-later');
    expect(s.requestCalls, 0);
    expect(h.result, isFalse);
  });

  testWidgets('primer: bị từ chối ở hộp thoại hệ điều hành → false, không bật lại', (tester) async {
    final s = FakeReminderPermissionService(ReminderPermission.notDetermined, onRequest: ReminderPermission.denied);
    final h = await run(tester, s);
    await tapKey(tester, 'notif-primer-yes');
    expect(h.result, isFalse);
    expect(find.byKey(const Key('notif-denied')), findsNothing);
  });

  testWidgets('primer: từ chối vĩnh viễn ở hộp thoại → chuyển sang màn "Thông báo đang tắt"', (tester) async {
    final s = FakeReminderPermissionService(ReminderPermission.notDetermined, onRequest: ReminderPermission.permanentlyDenied);
    await run(tester, s);
    await tapKey(tester, 'notif-primer-yes');
    expect(find.byKey(const Key('notif-denied')), findsOneWidget);
  });

  testWidgets('đã từ chối vĩnh viễn từ trước: vào thẳng màn "đang tắt"; mở Cài đặt rồi bật lại → true', (tester) async {
    final s = FakeReminderPermissionService(ReminderPermission.permanentlyDenied, afterSettings: ReminderPermission.granted);
    final h = await run(tester, s);
    expect(find.byKey(const Key('notif-denied')), findsOneWidget);
    expect(find.byKey(const Key('notif-primer')), findsNothing);
    await tapKey(tester, 'notif-denied-open');
    expect(s.openSettingsCalls, 1);
    expect(h.result, isTrue);
  });

  testWidgets('màn "đang tắt": mở Cài đặt mà vẫn chưa bật → ở lại và báo chưa bật; "Để sau" → false', (tester) async {
    final s = FakeReminderPermissionService(ReminderPermission.permanentlyDenied);
    final h = await run(tester, s);
    await tapKey(tester, 'notif-denied-open');
    expect(find.byKey(const Key('notif-denied')), findsOneWidget);
    expect(find.byKey(const Key('notif-denied-still-off')), findsOneWidget);
    await tapKey(tester, 'notif-denied-later');
    expect(h.result, isFalse);
  });

  testWidgets('thoát màn "đang tắt" bằng cử chỉ quay lại (không có kết quả) → false, không coi là đã bật', (tester) async {
    final s = FakeReminderPermissionService(ReminderPermission.permanentlyDenied);
    final h = await run(tester, s);
    await Navigator.of(tester.element(find.byKey(const Key('notif-denied')))).maybePop();
    await tester.pumpAndSettle();
    expect(h.done, isTrue);
    expect(h.result, isFalse);
  });

  testWidgets('thoát màn giải thích bằng cử chỉ quay lại → false và không hỏi hệ điều hành', (tester) async {
    final s = FakeReminderPermissionService(ReminderPermission.notDetermined, onRequest: ReminderPermission.granted);
    final h = await run(tester, s);
    await Navigator.of(tester.element(find.byKey(const Key('notif-primer')))).maybePop();
    await tester.pumpAndSettle();
    expect(h.result, isFalse);
    expect(s.requestCalls, 0);
  });

  testWidgets('lời nhắc chưa khả dụng (không có dịch vụ quyền): trả false, không hiện màn nào', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    bool? result;
    await tester.pumpWidget(ProviderScope(
      overrides: [allowFakeRemindersProvider.overrideWithValue(false), reminderSchedulerProvider.overrideWithValue(null), reminderPermissionServiceProvider.overrideWithValue(null)],
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Scaffold(
          body: Consumer(
            builder: (context, ref, _) => TextButton(onPressed: () async => result = await ensureReminderPermission(context, ref), child: const Text('Chạy')),
          ),
        ),
      ),
    ));
    await tester.tap(find.text('Chạy'));
    await tester.pumpAndSettle();
    expect(result, isFalse);
    expect(find.byKey(const Key('notif-primer')), findsNothing);
  });

  testWidgets('dịch vụ quyền lỗi khi đọc: coi như chưa hỏi (hiện primer), không sập', (tester) async {
    final s = FakeReminderPermissionService(ReminderPermission.granted, statusThrows: true);
    await run(tester, s);
    expect(find.byKey(const Key('notif-primer')), findsOneWidget);
  });

  testWidgets('primer: vùng chạm ≥ 44dp và chữ 200% không tràn', (tester) async {
    await run(tester, FakeReminderPermissionService(ReminderPermission.notDetermined), scale: 2);
    expect(tester.takeException(), isNull);
    for (final k in ['notif-primer-yes', 'notif-primer-later', 'notif-close']) {
      expect(tester.getSize(find.byKey(Key(k))).height, greaterThanOrEqualTo(44), reason: k);
    }
  });

  testWidgets('đang tắt: vùng chạm ≥ 44dp và chữ 200% không tràn', (tester) async {
    await run(tester, FakeReminderPermissionService(ReminderPermission.permanentlyDenied), scale: 2);
    expect(tester.takeException(), isNull);
    for (final k in ['notif-denied-open', 'notif-denied-later', 'notif-close']) {
      expect(tester.getSize(find.byKey(Key(k))).height, greaterThanOrEqualTo(44), reason: k);
    }
  });

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('golden primer $mode', (tester) async {
      await run(tester, FakeReminderPermissionService(ReminderPermission.notDetermined), dark: dark);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/notif_primer_$mode.png'));
    });
    testWidgets('golden đang tắt $mode', (tester) async {
      await run(tester, FakeReminderPermissionService(ReminderPermission.permanentlyDenied), dark: dark);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/notif_denied_$mode.png'));
    });
  }
}
