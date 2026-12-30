// Q404: chạm thông báo nhắc việc mở màn "Ngày" của ngày hạn và THẤY tên việc (app thật, DB cục bộ thật).
import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/reminders/local_notifications.dart';
import 'package:best_note/data/reminders/task_reminders.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _SignedIn extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final _now = DateTime(2026, 12, 30, 10);
// Xa hơn khoảng nạp nền (hết tháng thứ 2 sau).
final _far = DateTime(2027, 6, 15);
final _near = DateTime(2027, 1, 4);

DayTask _task(String id, String title, DateTime day) => DayTask.dated(id: id, title: title, dueDate: day, remindMinutes: 0);

String _payload(DayTask t) => encodePayload(taskReminder(t, viewerTz: 'Asia/Ho_Chi_Minh')!);

void main() {
  setUpAll(loadTestFonts);

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  late FakeNotificationsGateway gw;

  /// Dựng app với [tasks] có sẵn trong DB; [launch] = thông báo đã mở app từ trạng thái tắt.
  Future<ProviderContainer> boot(WidgetTester tester, List<DayTask> tasks, {String? launch}) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    gw = FakeNotificationsGateway()..launch = launch;
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      sessionProvider.overrideWith(_SignedIn.new),
      currentRoleProvider.overrideWith(_Owner.new),
      releaseModeProvider.overrideWithValue(true),
      useLocalDataProvider.overrideWithValue(true),
      notificationsGatewayProvider.overrideWithValue(gw),
      clockProvider.overrideWithValue(() => _now),
    ]);
    await tester.runAsync(() async {
      for (final t in tasks) {
        await c.read(tasksRepositoryProvider).create(t);
      }
    });
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const BestNoteApp()));
    await settle(tester);
    return c;
  }

  Future<void> close(WidgetTester tester, ProviderContainer c) async {
    await tester.pumpWidget(const SizedBox());
    c.dispose();
    await tester.pump(const Duration(seconds: 5));
  }

  Future<void> tap(WidgetTester tester, DayTask t) async {
    gw.tap(_payload(t));
    await settle(tester);
  }

  String at(ProviderContainer c) => c.read(routerProvider).routeInformationProvider.value.uri.path;

  testWidgets('mở app từ thông báo: thấy tên việc ở ngày xa, nút quay lại dùng được', (tester) async {
    final t = _task('t1', 'Nộp hồ sơ xa', _far);
    final c = await boot(tester, [t], launch: _payload(t));
    expect(at(c), '/calendar/date/2027-06-15');
    expect(find.text('Nộp hồ sơ xa'), findsOneWidget);
    await tester.tap(find.byTooltip('Quay lại').evaluate().isNotEmpty ? find.byTooltip('Quay lại') : find.bySemanticsLabel('Quay lại'));
    await settle(tester);
    expect(at(c), '/calendar');
    await close(tester, c);
  });

  testWidgets('màn Ngày đang mở: thông báo khác nhảy đúng ngày; lật ngày rồi bấm lại cũng về đúng ngày', (tester) async {
    final a = _task('a', 'Việc gần', _near), b = _task('b', 'Việc xa', _far);
    final c = await boot(tester, [a, b]);
    await tap(tester, a);
    expect(find.text('Việc gần'), findsOneWidget);
    await tap(tester, b);
    expect(find.text('Việc xa'), findsOneWidget);
    expect(find.text('Việc gần'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Ngày sau'));
    await settle(tester);
    expect(find.text('Việc xa'), findsNothing);
    await tap(tester, b);
    expect(find.text('Việc xa'), findsOneWidget);
    await close(tester, c);
  });

  testWidgets('việc đã xóa: mở ngày hôm nay, không lỗi', (tester) async {
    final c = await boot(tester, const []);
    await tap(tester, _task('gone', 'Đã xóa', _near));
    expect(at(c), '/calendar/date/2026-12-30');
    await close(tester, c);
  });
}
