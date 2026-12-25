import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/workspace_notice_host.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
import 'package:best_note/data/local/local_workspace_store.dart' show localWorkspaceId;
import 'package:best_note/data/providers/cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/reminder_tap_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/providers/workspace_guard_providers.dart';
import 'package:best_note/data/reminders/local_notifications.dart';
import 'package:best_note/data/reminders/reminder.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

/// Mất mạng: máy chủ không đọc được nên danh sách chỉ còn không gian trên máy; có mạng lại thì đủ.
class _FlakyRepo extends FakeWorkspaceAdminRepository {
  bool online = false;
  @override
  Future<List<WorkspaceSummary>> loadAll() async => [
        const WorkspaceSummary(id: 'local-ws', name: 'Cá nhân', initial: 'C', colorIndex: 0, role: WorkspaceRole.owner),
        if (online) const WorkspaceSummary(id: 'w2', name: 'Hai', initial: 'H', colorIndex: 2, role: WorkspaceRole.viewer),
      ];
}

class _Repo extends FakeWorkspaceAdminRepository {
  @override
  Future<List<WorkspaceSummary>> loadAll() async => const [
        WorkspaceSummary(id: 'local-ws', name: 'Cá nhân', initial: 'C', colorIndex: 0, role: WorkspaceRole.owner),
        WorkspaceSummary(id: 'w2', name: 'Hai', initial: 'H', colorIndex: 2, role: WorkspaceRole.viewer),
        WorkspaceSummary(id: 'w3', name: 'Ba', initial: 'B', colorIndex: 3, role: WorkspaceRole.editor, removed: true),
      ];
}

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final _t = DateTime.utc(2026, 12, 1, 9);
Reminder rem({String? wid}) => Reminder(eventId: 'e1', title: 'Họp', occurrenceStartUtc: _t, fireAtUtc: _t, minutesBefore: 0, workspaceId: wid);

/// Q189 (d): chạm thông báo nhắc của không gian khác thì chuyển sang đúng không gian (qua switchTo, đổi cả vai) rồi mở.
void main() {
  group('payload', () {
    test('mang mã không gian; payload cũ (không có) vẫn mở như trước; mã lạ/không phải chuỗi bị bỏ', () {
      expect(widForPayload(encodePayload(rem(wid: 'w2'))), 'w2');
      expect(routeForPayload(encodePayload(rem(wid: 'w2'))), '/calendar/event/e1');
      expect(widForPayload(encodePayload(rem())), isNull);
      expect(widForPayload('{"rid":"x","route":"/calendar/day"}'), isNull);
      expect(widForPayload('{"rid":"x","route":"/calendar/day","wid":5}'), isNull);
      expect(widForPayload('{"rid":"x","route":"/calendar/day","wid":"../x/y"}'), isNull, reason: 'mã không gian phải là chuỗi an toàn');
      expect(widForPayload('hỏng'), isNull);
    });

    test('Reminder.id không phụ thuộc không gian (không lập lại lịch hàng loạt)', () {
      expect(rem(wid: 'w2').id, rem().id);
    });

    test('LocalNotificationScheduler ghi mã không gian vào payload thông báo', () async {
      final gw = FakeNotificationsGateway();
      await LocalNotificationScheduler(gw).schedule(rem(wid: 'w2').withFire(_t.add(const Duration(days: 1))));
      expect(widForPayload(gw.scheduled.single.payload), 'w2');
    });
  });

  group('chạm thông báo', () {
    late GoRouter router;
    ProviderContainer make([FakeWorkspaceAdminRepository? repo]) {
      router = GoRouter(routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('HOME'))),
        GoRoute(path: '/calendar/day', builder: (_, _) => const Scaffold(body: Text('DAY'))),
        GoRoute(path: '/calendar/event/:id', builder: (_, s) => Scaffold(body: Text('EVENT ${s.pathParameters['id']}'))),
      ]);
      final c = ProviderContainer(overrides: [
        releaseModeProvider.overrideWithValue(true),
        workspaceAdminRepositoryProvider.overrideWithValue(repo ?? _Repo()),
        currentRoleProvider.overrideWith(_Role.new),
        cloudAdminUidProvider.overrideWithValue('u1'),
        routerProvider.overrideWithValue(router),
      ]);
      addTearDown(c.dispose);
      return c;
    }

    String loc() => router.routeInformationProvider.value.uri.toString();

    test('đang ở cá nhân, chạm nhắc của w2: chuyển sang w2, vai theo w2 (người xem), rồi mở đúng sự kiện', () async {
      final c = make();
      await c.read(workspacesProvider.future);
      await c.read(reminderTapHandlerProvider)(encodePayload(rem(wid: 'w2')));
      expect(c.read(currentWorkspaceIdProvider), 'w2');
      expect(c.read(currentRoleProvider), WorkspaceRole.viewer, reason: 'người xem không sửa được ghi chú/sự kiện của không gian chung');
      expect(c.read(currentRoleProvider).canEdit, isFalse);
      expect(loc(), '/calendar/event/e1');
    });

    test('đang ở w2, chạm nhắc của cá nhân (mã p_<uid> hay local-ws): về cá nhân, vai chủ sở hữu, rồi mở', () async {
      final c = make();
      await c.read(workspacesProvider.future);
      await c.read(workspacesProvider.notifier).switchTo('w2');
      await c.read(reminderTapHandlerProvider)(encodePayload(rem(wid: localWorkspaceId)));
      expect(c.read(currentWorkspaceIdProvider), localWorkspaceId);
      expect(c.read(currentRoleProvider), WorkspaceRole.owner);
      expect(loc(), '/calendar/event/e1');
    });

    test('nhắc không có mã không gian (thông báo đặt từ bản cũ): mở trong không gian đang mở như trước', () async {
      final c = make();
      await c.read(workspacesProvider.future);
      await c.read(reminderTapHandlerProvider)(encodePayload(rem()));
      expect(c.read(currentWorkspaceIdProvider), localWorkspaceId);
      expect(loc(), '/calendar/event/e1');
    });

    test('không gian đã bị gỡ / không còn / đã mất quyền: KHÔNG mở sai nơi, giữ nguyên không gian đang mở và báo rõ', () async {
      for (final wid in ['w3', 'khong-co', 'w2']) {
        final c = make();
        await c.read(workspacesProvider.future);
        if (wid == 'w2') c.read(lostWorkspaceIdsProvider.notifier).add('w2');
        await c.read(reminderTapHandlerProvider)(encodePayload(rem(wid: wid)));
        expect(c.read(currentWorkspaceIdProvider), localWorkspaceId, reason: wid);
        expect(loc(), '/', reason: wid);
        expect(c.read(reminderTapNoticeProvider), ReminderTapNotice.gone, reason: wid);
      }
    });

    test('mất mạng, dữ liệu w2 vẫn ở trên máy: KHÔNG nói là không còn ở, chỉ nói chưa mở được; có mạng lại thì chạm là mở', () async {
      final repo = _FlakyRepo();
      final c = make(repo);
      await AppDatabase.view(c.read(baseDatabaseProvider), 'w2').syncDeferred.add('notes', 'n1');
      await c.read(workspacesProvider.future);
      await c.read(reminderTapHandlerProvider)(encodePayload(rem(wid: 'w2')));
      expect(c.read(currentWorkspaceIdProvider), localWorkspaceId);
      expect(loc(), '/');
      expect(c.read(reminderTapNoticeProvider), ReminderTapNotice.unreachable);
      repo.online = true;
      await c.read(reminderTapHandlerProvider)(encodePayload(rem(wid: 'w2')));
      expect(c.read(currentWorkspaceIdProvider), 'w2');
      expect(loc(), '/calendar/event/e1');
    });

    test('payload lạ: bỏ qua, không đổi gì, không báo', () async {
      final c = make();
      await c.read(workspacesProvider.future);
      await c.read(reminderTapHandlerProvider)('{"route":"https://x.example","wid":"w2"}');
      expect(c.read(currentWorkspaceIdProvider), localWorkspaceId);
      expect(c.read(reminderTapNoticeProvider), isNull);
      expect(loc(), '/');
    });

    testWidgets('mức màn hình: nhắc của nơi đã gỡ hiện thông báo rõ ràng (vi) và vẫn ở màn hiện tại', (tester) async {
      final c = make();
      await c.read(workspacesProvider.future);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp.router(
          theme: buildTheme(Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
          builder: (context, child) => WorkspaceNoticeHost(child: child!),
        ),
      ));
      expect(find.text('HOME'), findsOneWidget);
      await c.read(reminderTapHandlerProvider)(encodePayload(rem(wid: 'w3')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(lookupAppLocalizations(const Locale('vi')).reminderWorkspaceGone), findsOneWidget);
      expect(find.text('HOME'), findsOneWidget);
      expect(c.read(reminderTapNoticeProvider), isNull, reason: 'chỉ hiện một lần');
    });

    testWidgets('mức màn hình: chạm nhắc của w2 mở đúng màn sự kiện sau khi chuyển không gian', (tester) async {
      final c = make();
      await c.read(workspacesProvider.future);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router),
      ));
      await c.read(reminderTapHandlerProvider)(encodePayload(rem(wid: 'w2')));
      await tester.pumpAndSettle();
      expect(find.text('EVENT e1'), findsOneWidget);
      expect(c.read(currentWorkspaceIdProvider), 'w2');
    });
  });
}
