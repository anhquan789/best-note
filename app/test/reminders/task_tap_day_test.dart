// Q402/Q404: chạm thông báo nhắc VIỆC mở màn "Ngày" của ngày hạn hiện tại (theo múi giờ người xem). Màn thật: `task_tap_shows_task_test.dart`.
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/reminder_tap_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/reminders/local_notifications.dart';
import 'package:best_note/data/reminders/task_reminders.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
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
      GoRoute(path: '/calendar/date/:d', builder: (_, _) => const Scaffold(body: Text('DATE'))),
    ]);
    final c = ProviderContainer(overrides: [
      releaseModeProvider.overrideWithValue(true),
      useLocalDataProvider.overrideWithValue(true),
      workspaceAdminRepositoryProvider.overrideWithValue(_Repo()),
      currentRoleProvider.overrideWith(_Role.new),
      cloudAdminUidProvider.overrideWithValue('u1'),
      routerProvider.overrideWithValue(router),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 30, 10)),
    ]);
    addTearDown(c.dispose);
    return c;
  }

  String? day() => at().pathSegments.length == 3 && at().pathSegments[1] == 'date' ? at().pathSegments[2] : null;

  Future<void> tap(ProviderContainer c, String payload) => c.read(reminderTapHandlerProvider)(payload);

  test('việc chỉ có ngày: mở đúng ngày hạn', () async {
    final c = make();
    final t = _dated('t1', DateTime(2026, 12, 31));
    await c.read(tasksRepositoryProvider).create(t);
    await tap(c, _payload(t));
    expect(at().path, '/calendar/date/2026-12-31');
  });

  test('việc có giờ: ngày tính theo múi giờ người xem', () async {
    final c = make(); // múi giờ mặc định Asia/Ho_Chi_Minh (+7)
    final t = DayTask.timed(id: 't2', title: 'Việc', dueUtc: DateTime.utc(2026, 12, 31, 17, 30), tz: 'Asia/Ho_Chi_Minh', remindMinutes: 60, revision: 1);
    await c.read(tasksRepositoryProvider).create(t);
    await tap(c, _payload(t));
    expect(day(), '2027-01-01', reason: '17:30Z là 00:30 hôm sau; nhắc trước 1 giờ nổ lúc còn là hôm trước');
  });

  test('việc đã dời ngày sau khi đặt nhắc: mở ngày hiện tại của việc; thông báo giờ yên lặng (id có @q) cũng vậy', () async {
    final c = make();
    final old = _dated('note-1:block-2', DateTime(2026, 12, 20));
    final saved = await c.read(tasksRepositoryProvider).create(old);
    await c.read(tasksRepositoryProvider).update(DayTask.dated(id: saved.id, title: saved.title, dueDate: DateTime(2026, 12, 24), remindMinutes: 0, revision: saved.revision));
    await tap(c, encodePayload(taskReminder(old, viewerTz: 'Asia/Ho_Chi_Minh')!.keyedByFireTime()));
    expect(day(), '2026-12-24');
  });

  test('thông báo im lặng trong giờ yên lặng (id có @s) cũng mở đúng ngày của việc (Q407)', () async {
    final c = make();
    final t = _dated('note-1:block-2', DateTime(2027, 1, 4));
    await c.read(tasksRepositoryProvider).create(t);
    await tap(c, encodePayload(taskReminder(t, viewerTz: 'Asia/Ho_Chi_Minh')!.asSilent()));
    expect(day(), '2027-01-04');
  });

  test('việc đã xóa hoặc payload không có id việc: mở ngày hôm nay, không lỗi', () async {
    final c = make();
    for (final p in [_payload(_dated('gone', DateTime(2026, 12, 31))), '{"rid":"x","route":"/calendar/day"}', '{"route":"/calendar/day"}']) {
      router.go('/');
      await tap(c, p);
      expect(day(), '2026-12-30', reason: p);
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
    expect(day(), '2027-01-05');
  });
}
