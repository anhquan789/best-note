// Q402: chạm thông báo nhắc VIỆC mở đúng ngày hạn hiện tại của việc (theo múi giờ người xem), không phải hôm nay.
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/reminder_tap_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/reminders/local_notifications.dart';
import 'package:best_note/data/reminders/task_reminders.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:best_note/features/calendar/calendar_day_page.dart';
import 'package:best_note/features/calendar/widgets/calendar_chrome.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _Repo extends FakeWorkspaceAdminRepository {
  @override
  Future<List<WorkspaceSummary>> loadAll() async => const [
        WorkspaceSummary(id: 'local-ws', name: 'Cá nhân', initial: 'C', colorIndex: 0, role: WorkspaceRole.owner),
        WorkspaceSummary(id: 'w2', name: 'Hai', initial: 'H', colorIndex: 2, role: WorkspaceRole.viewer),
      ];
}

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

DayTask _dated(String id, DateTime day) => DayTask.dated(id: id, title: 'Việc', dueDate: day, remindMinutes: 0, revision: 1);

/// Payload đúng như app đặt cho [t] (kể cả bản đặt từ trước khi sửa: cùng khuôn).
String _payload(DayTask t, {String? wid}) => encodePayload(taskReminder(t, viewerTz: 'Asia/Ho_Chi_Minh')!.withWorkspace(wid));

void main() {
  late GoRouter router;
  Uri at() => router.routeInformationProvider.value.uri;

  ProviderContainer make() {
    router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('HOME'))),
      GoRoute(path: '/calendar/day', builder: (_, _) => const Scaffold(body: Text('DAY'))),
    ]);
    final c = ProviderContainer(overrides: [
      releaseModeProvider.overrideWithValue(true),
      useLocalDataProvider.overrideWithValue(true),
      workspaceAdminRepositoryProvider.overrideWithValue(_Repo()),
      currentRoleProvider.overrideWith(_Role.new),
      cloudAdminUidProvider.overrideWithValue('u1'),
      routerProvider.overrideWithValue(router),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  Future<void> tap(ProviderContainer c, String payload) => c.read(reminderTapHandlerProvider)(payload);

  test('việc chỉ có ngày: mở đúng ngày hạn', () async {
    final c = make();
    final t = _dated('t1', DateTime(2026, 12, 31));
    await c.read(tasksRepositoryProvider).create(t);
    await tap(c, _payload(t));
    expect(at().path, '/calendar/day');
    expect(at().queryParameters['d'], '2026-12-31');
  });

  test('việc có giờ: ngày tính theo múi giờ người xem', () async {
    final c = make(); // múi giờ mặc định Asia/Ho_Chi_Minh (+7)
    final t = DayTask.timed(id: 't2', title: 'Việc', dueUtc: DateTime.utc(2026, 12, 31, 17, 30), tz: 'Asia/Ho_Chi_Minh', remindMinutes: 60, revision: 1);
    await c.read(tasksRepositoryProvider).create(t);
    await tap(c, _payload(t));
    expect(at().queryParameters['d'], '2027-01-01', reason: '17:30Z là 00:30 hôm sau; nhắc trước 1 giờ nổ lúc còn là hôm trước');
  });

  test('việc đã dời ngày sau khi đặt nhắc: mở ngày hiện tại của việc; thông báo giờ yên lặng (id có @q) cũng vậy', () async {
    final c = make();
    final old = _dated('note-1:block-2', DateTime(2026, 12, 20));
    final saved = await c.read(tasksRepositoryProvider).create(old);
    await c.read(tasksRepositoryProvider).update(DayTask.dated(id: saved.id, title: saved.title, dueDate: DateTime(2026, 12, 24), remindMinutes: 0, revision: saved.revision));
    await tap(c, encodePayload(taskReminder(old, viewerTz: 'Asia/Ho_Chi_Minh')!.keyedByFireTime()));
    expect(at().queryParameters['d'], '2026-12-24');
  });

  test('việc đã xóa hoặc payload không có id việc: mở lịch hôm nay, không lỗi', () async {
    final c = make();
    for (final p in [_payload(_dated('gone', DateTime(2026, 12, 31))), '{"rid":"x","route":"/calendar/day"}', '{"route":"/calendar/day"}']) {
      router.go('/');
      await tap(c, p);
      expect(at().path, '/calendar/day', reason: p);
      expect(at().queryParameters['d'], isNull, reason: p);
    }
  });

  test('việc của không gian khác: chuyển sang đúng không gian rồi mở đúng ngày', () async {
    final c = make();
    await c.read(workspacesProvider.future);
    await c.read(workspacesProvider.notifier).switchTo('w2');
    final t = _dated('t3', DateTime(2027, 1, 5));
    await c.read(tasksRepositoryProvider).create(t);
    await c.read(workspacesProvider.notifier).switchTo('local-ws');
    await tap(c, _payload(t, wid: 'w2'));
    expect(c.read(currentWorkspaceIdProvider), 'w2');
    expect(at().queryParameters['d'], '2027-01-05');
  });

  testWidgets('đang ở lịch ngày mà chạm thông báo: chuyển sang ngày của việc, kể cả chạm lại cùng ngày sau khi đã lật trang', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // Một container cho cả bài: mỗi lần dựng lại chỉ đổi tham số của trang, như router.
    final c = ProviderContainer(overrides: [
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository()),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 29, 10)),
    ]);
    Widget page(DateTime? day, String jump) => UncontrolledProviderScope(
          container: c,
          child: MaterialApp(
            theme: buildTheme(Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: Scaffold(body: CalendarDayPage(initialDay: day, jump: jump)),
          ),
        );
    String title() => tester.widget<CalendarTitleRow>(find.byType(CalendarTitleRow)).title;
    Future<void> show(DateTime? day, String jump) async {
      await tester.pumpWidget(page(day, jump));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
    }

    await show(DateTime(2026, 12, 31), '1');
    final first = title();
    await show(DateTime(2027, 1, 5), '2');
    final second = title();
    expect(second, isNot(first));
    tester.widget<CalendarTitleRow>(find.byType(CalendarTitleRow)).onNext();
    await tester.pump();
    expect(title(), isNot(second));
    await show(DateTime(2027, 1, 5), '2');
    expect(title(), isNot(second), reason: 'dựng lại không phải một lần chạm mới thì giữ ngày đang xem');
    await show(DateTime(2027, 1, 5), '3');
    expect(title(), second);
    await tester.pumpWidget(const SizedBox());
    c.dispose(); // hủy hẹn giờ của đồng hồ trước khi bài kết thúc
  });
}
