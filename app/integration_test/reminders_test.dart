// Q374: thông báo nhắc THẬT trên máy ảo. Mỗi lần mở app chạy một bước, chọn bằng tệp `qa_phase.txt` (xem scripts/device_reminders.sh).
// Không nối Firebase, không đăng nhập; dữ liệu giả.
import 'dart:convert';
import 'dart:io';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/l10n/formats.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('Q374 lời nhắc', timeout: const Timeout(Duration(minutes: 9)), (tester) async {
    final docs = await getApplicationDocumentsDirectory();
    final phaseFile = File(p.join(docs.path, 'qa_phase.txt'));
    final phase = phaseFile.existsSync() ? phaseFile.readAsStringSync().trim() : '';
    final report = File(p.join(docs.path, 'qa_report_$phase.txt'));
    final lines = <String>[];
    void say(String s) {
      lines.add(s);
      debugPrint('QA| $s');
      report.writeAsStringSync('${lines.join('\n')}\n');
    }

    final prefs = await SharedPreferences.getInstance();
    await initFormats();
    // Đã qua màn chào và chọn không gian, như người dùng bản cài (phiên cục bộ, không tài khoản).
    await prefs.setBool('pref.session.consented', true);
    await prefs.setBool('pref.session.workspaceChosen', true);
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      appEnvProvider.overrideWithValue(AppEnv.staging),
      firebaseReadyProvider.overrideWithValue(false),
      ...dataModeOverrides(AppEnv.staging, release: true),
      bootRoleOverride(),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const BestNoteApp()));

    Future<void> run(int seconds) async {
      for (var i = 0; i < seconds * 2; i++) {
        await tester.pump(const Duration(milliseconds: 500));
      }
    }

    String where() => c.read(routerProvider).routerDelegate.currentConfiguration.uri.toString();
    final plugin = FlutterLocalNotificationsPlugin();
    Future<List<String>> pending() async => [for (final r in await plugin.pendingNotificationRequests()) r.title ?? '']..sort();
    Future<List<String>> shown() async => [for (final a in await plugin.getActiveNotifications()) a.title ?? '']..sort();

    await run(3);
    if (phase != 'tapped' && !c.read(sessionProvider).signedIn) {
      await c.read(authControllerProvider.notifier).signInWith(AuthProviderKind.values.first);
      await run(3);
    }
    say('bước $phase; ${Platform.operatingSystem}; mở ở ${where()}');

    if (phase == 'ask') {
      // Chỉ iOS: hỏi quyền để script (hoặc người chạy) bấm "Cho phép" trên hộp thoại hệ thống.
      final outcome = await c.read(reminderCoordinatorProvider)!.requestAfterPrimer();
      say('hỏi quyền: ${outcome.name}');
    } else if (phase == 'denied') {
      say('trạng thái quyền: ${(await c.read(reminderCoordinatorProvider)!.permission()).name}');
      c.read(routerProvider).go('/settings/notif');
      await run(3);
      final found = [for (final k in ['notif-perm-denied', 'notif-perm-unknown', 'notif-perm-ok']) if (find.byKey(Key(k)).evaluate().isNotEmpty) k];
      say('màn cài đặt thông báo (${where()}) hiện: $found');
    } else {
      c.listen(calendarProvider, (_, _) {});
      c.listen(tasksProvider, (_, _) {});
      await c.read(calendarProvider.future);
      await c.read(tasksProvider.future);
      final gate = await c.read(reminderCoordinatorProvider)!.permission();
      say('quyền: ${gate.name}');
      final tasks = c.read(tasksProvider.notifier);
      final calendar = c.read(calendarProvider.notifier);
      // Giờ đích: tròn phút, cách ít nhất 100 giây.
      final now = DateTime.now();
      final at = DateTime(now.year, now.month, now.day, now.hour, now.minute + 3);
      Future<String> task(String title, DateTime when) async => (await tasks.create(title, DateTime(when.year, when.month, when.day), timeMinutes: when.hour * 60 + when.minute)).id;
      Future<CalendarEvent> event(String id, String title, DateTime when) => calendar.create(CalendarEvent.timed(id: id, title: title, startUtc: when.toUtc(), endUtc: when.toUtc().add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', reminders: const [0]));
      Future<void> remind(String id) => tasks.edit(id, remind: (minutes: 0));

      if (phase == 'fire') {
        await remind(await task('Việc giữ nguyên', at));
        final done = await task('Việc đã xong', at);
        await remind(done);
        final gone = await task('Việc đã xóa', at);
        await remind(gone);
        final moved = await task('Việc dời giờ', at);
        await remind(moved);
        await event('e-keep', 'Sự kiện giữ nguyên', at);
        final e2 = await event('e-moved', 'Sự kiện dời sang mai', at);
        await event('e-gone', 'Sự kiện đã xóa', at);
        await run(5);
        say('đang chờ sau khi đặt: ${await pending()}');
        await tasks.toggleDone(done);
        await tasks.remove(gone);
        await tasks.edit(moved, day: DateTime(at.year, at.month, at.day + 1));
        await calendar.edit(CalendarEvent.timed(id: e2.id, title: e2.title, startUtc: e2.startUtc!.add(const Duration(days: 1)), endUtc: e2.endUtc!.add(const Duration(days: 1)), tz: e2.tz!, reminders: e2.reminders, revision: e2.revision));
        await calendar.delete('e-gone');
        await run(5);
        say('đang chờ sau khi xong/xóa/dời: ${await pending()}');
        final wait = at.difference(DateTime.now());
        say('giờ đích ${at.hour}:${at.minute.toString().padLeft(2, '0')}, chờ ${wait.inSeconds}s');
        await run(wait.inSeconds + 20);
        var seen = await shown();
        for (var i = 0; i < 30 && seen.length < 2; i++) {
          await run(10);
          seen = await shown();
        }
        say('đã hiện (${DateTime.now().difference(at).inSeconds}s sau giờ đích): $seen');
      } else if (phase == 'later') {
        // Đặt rồi để script tắt app (hoặc khởi động lại máy); giờ đích xa hơn chút.
        final later = at.add(const Duration(minutes: 1));
        await remind(await task('Nhắc sau khi tắt app', later));
        await run(5);
        say('đang chờ: ${await pending()}');
        say('GIỜ ${later.millisecondsSinceEpoch ~/ 1000}');
      } else if (phase == 'tz') {
        // Việc chỉ có ngày nhắc lúc 9:00 giờ người xem: đổi múi giờ máy thì giờ UTC của lần nhắc phải đổi theo.
        if (!(await pending()).contains('Việc chỉ có ngày')) {
          final d = DateTime(now.year, now.month, now.day + 2);
          await remind((await tasks.create('Việc chỉ có ngày', d)).id);
        }
        await run(8);
        for (final r in await plugin.pendingNotificationRequests()) {
          if (r.title != 'Việc chỉ có ngày') continue;
          final rid = (jsonDecode(r.payload!) as Map<String, dynamic>)['rid'] as String;
          final due = DateTime.fromMillisecondsSinceEpoch(int.parse(rid.split('@')[1]), isUtc: true);
          say('múi giờ ${c.read(viewerTzProvider)}; nhắc lúc ${due.toIso8601String()}');
        }
      } else if (phase == 'move') {
        // Q402: dời việc vừa nhắc sang 5 ngày sau; thông báo đã hiện vẫn nằm đó, chạm vào phải mở ngày MỚI.
        final t = (await c.read(tasksProvider.future)).tasks.firstWhere((t) => t.title == 'Nhắc sau khi tắt app');
        final d = DateTime(now.year, now.month, now.day + 5);
        await tasks.edit(t.id, day: d);
        await run(3);
        say('đã dời việc sang ${d.year}-${d.month}-${d.day}; đã hiện: ${await shown()}');
      } else if (phase == 'wait') {
        // App chạy nền chờ người (hoặc script) chạm thông báo.
        say('đang chờ chạm, ở ${where()}');
        for (var i = 0; i < 180 && !where().startsWith('/calendar/date'); i++) {
          await run(1);
        }
        await run(3);
        say('sau khi chạm thông báo app ở: ${where()}; thấy tên việc: ${find.text('Nhắc sau khi tắt app').evaluate().length}');
      } else if (phase == 'check') {
        await run(3);
        say('đã hiện: ${await shown()}');
        say('đang chờ: ${await pending()}');
      } else if (phase == 'tapped') {
        await run(8);
        say('sau khi chạm thông báo app ở: ${where()}; thấy tên việc: ${find.text('Nhắc sau khi tắt app').evaluate().length}');
      } else {
        fail('qa_phase.txt phải ghi ask, denied, fire, later, check, move, wait, tz hoặc tapped');
      }
    }
    say('XONG');
  });
}
