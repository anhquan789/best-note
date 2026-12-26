import 'dart:convert';
import 'dart:typed_data';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_icon.dart';
import 'package:best_note/l10n/admin_l10n.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/widgets/share_note_sheet.dart';
import 'package:best_note/core/widgets/workspace_notice_host.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/fake_reminder_permission_service.dart';
import 'package:best_note/data/fake/fake_reminder_scheduler.dart';
import 'package:best_note/data/fake/fake_share_repository.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/notifications/notification_prefs.dart';
import 'package:best_note/data/security/app_lock.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/data/models/share_link.dart';
import 'package:best_note/data/providers/app_lock_providers.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/providers/notification_prefs_providers.dart';
import 'package:best_note/data/providers/privacy_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/providers/share_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart' show docStoreProvider, syncNowActionProvider;
import 'package:best_note/data/providers/sync_settings_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/reminders/reminder.dart';
import 'package:best_note/data/reminders/reminder_coordinator.dart';
import 'package:best_note/data/reminders/reminder_permission.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/features/notes/quick_note_page.dart';
import 'package:best_note/features/settings/import_page.dart';
import 'package:best_note/features/workspace/join_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_functions_gateway.dart';
import '../support/test_fonts.dart';

/// Q312: chỗ từng nuốt lỗi nay phải nói cho người dùng khi việc họ yêu cầu chưa làm được.
final vi = lookupAppLocalizations(const Locale('vi'));
const settingFailed = 'Chưa lưu được cài đặt trên máy này. Lần mở ứng dụng sau có thể trở lại như cũ.';
const reminderFailed = 'Một số lời nhắc chưa đặt được trên máy này.';

/// Kho tùy chọn đọc được nhưng mọi lần ghi đều hỏng ([fail] ném lỗi, không thì trả false).
class _BadPrefs implements SharedPreferences {
  _BadPrefs({this.fail = true});
  final bool fail;
  Future<bool> _write() => fail ? Future.error(StateError('đầy bộ nhớ')) : Future.value(false);

  @override
  String? getString(String key) => null;
  @override
  int? getInt(String key) => null;
  @override
  bool? getBool(String key) => null;
  @override
  Object? get(String key) => null;
  @override
  List<String>? getStringList(String key) => null;
  @override
  Future<bool> setString(String key, String value) => _write();
  @override
  Future<bool> setInt(String key, int value) => _write();
  @override
  Future<bool> setBool(String key, bool value) => _write();
  @override
  Future<bool> setStringList(String key, List<String> value) => _write();
  @override
  Future<bool> remove(String key) => _write();

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _BadScheduler extends FakeReminderScheduler {
  @override
  Future<void> schedule(Reminder r) async => throw StateError('hệ điều hành từ chối');
}

class _BadShare extends FakeShareRepository {
  @override
  Future<ShareLink> createMemberLink(String noteId) async => throw StateError('mất mạng giữa chừng');
}

class _BadTasks extends TasksNotifier {
  @override
  Future<int> syncFromNote(doc) async => throw const TaskException('Không lưu được việc. Kiểm tra mạng rồi thử lại.');
}

class _NoSwitch extends WorkspacesNotifier {
  @override
  Future<void> switchTo(String id) async => throw const WorkspaceAdminException(WorkspaceAdminError.needsNetwork);
}

class _BadMembers extends MembersNotifier {
  @override
  Future<List<Member>> build() async => throw StateError('chưa tải được');
}

class _Calendar implements CalendarRepository {
  @override
  Future<CalendarData> load(DateTime around) async => CalendarData(
        events: [CalendarEvent.timed(id: 'e1', title: 'Họp', startUtc: DateTime.utc(2026, 10, 27, 2), endUtc: DateTime.utc(2026, 10, 27, 3), tz: 'Asia/Ho_Chi_Minh', reminders: const [10])],
        from: DateTime(2026, 8, 1),
        to: DateTime(2026, 12, 31),
      );

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

Widget _app(Widget home) => MaterialApp(
      theme: buildTheme(Brightness.light),
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: home,
    );

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 6; i++) {
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<ProviderContainer> _pump(WidgetTester tester, Widget home, {List<Override> overrides = const []}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [currentRoleProvider.overrideWith(_Owner.new), ...overrides], retry: (_, _) => null);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: c, child: _app(home)));
  await _settle(tester);
  return c;
}

Future<void> _finish(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 30));
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);

  final changes = <String, void Function(ProviderContainer c)>{
    'giao diện sáng/tối': (c) => c.read(themeModeProvider.notifier).set(ThemeMode.dark),
    'cỡ chữ': (c) => c.read(textScaleProvider.notifier).set(130),
    'khóa ứng dụng': (c) => c.read(appLockProvider.notifier).setTimeout(LockTimeout.values.last),
    'khóa ghi chú': (c) => c.read(noteLockSettingsProvider.notifier).set('n1', const NoteLockSettings(enabled: true)),
    'quyền riêng tư': (c) => c.read(privacyProvider.notifier).choose(shareUsage: false, crashReports: false),
    'thông báo': (c) => c.read(notificationPrefsProvider.notifier).setKind(NotifyKind.values.first, false),
    'đồng bộ': (c) => c.read(syncSettingsProvider.notifier).setWifiOnly(true),
    'phạm vi cài đặt': (c) => c.read(scopedSettingsProvider.notifier).resetAll(),
  };
  for (final fail in [true, false]) {
    for (final e in changes.entries) {
      testWidgets('${e.key}: ghi ${fail ? 'ném lỗi' : 'trả false'} thì báo chưa lưu được', (tester) async {
        final c = await _pump(tester, const WorkspaceNoticeHost(child: Scaffold()), overrides: [sharedPreferencesProvider.overrideWithValue(_BadPrefs(fail: fail))]);
        e.value(c);
        await _settle(tester);
        expect(find.text(settingFailed), findsOneWidget);
        await _finish(tester);
      });
    }
  }

  testWidgets('lời nhắc không đặt được thì báo một lần', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final c = await _pump(tester, const WorkspaceNoticeHost(child: Scaffold()), overrides: [
      appDatabaseProvider.overrideWithValue(db),
      baseDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => DateTime(2026, 10, 26)), // trước giờ nhắc của sự kiện
      calendarRepositoryProvider.overrideWithValue(_Calendar()),
      reminderCoordinatorProvider.overrideWithValue(ReminderCoordinator(scheduler: _BadScheduler(), gate: ReminderPermissionGate(FakeReminderPermissionService(ReminderPermission.granted)))),
    ]);
    final sub = c.listen(reminderAutoSyncProvider, (_, _) {});
    await _settle(tester);
    await _settle(tester);
    expect(find.text(reminderFailed), findsOneWidget);
    sub.close();
    await _finish(tester);
  });

  testWidgets('ghi chú nhanh: không giữ được nháp thì không báo đã giữ, đóng cũng không rời màn', (tester) async {
    await _pump(tester, const QuickNotePage(), overrides: [sharedPreferencesProvider.overrideWithValue(_BadPrefs())]);
    await tester.enterText(find.byType(TextField), 'ý vừa nghĩ');
    await _settle(tester);
    expect(find.text(vi.quickSaveFailed), findsOneWidget);
    await tester.tap(find.byWidgetPredicate((w) => w.runtimeType.toString() == 'AppIcon' && (w as AppIcon).name == 'x'));
    await _settle(tester);
    expect(find.text('ý vừa nghĩ'), findsOneWidget);
    expect(find.text(vi.quickCloseKept), findsNothing);
    await _finish(tester);
  });

  testWidgets('chia sẻ ghi chú: tạo liên kết thành viên hỏng thì nói rõ', (tester) async {
    late BuildContext context;
    await _pump(tester, Scaffold(body: Builder(builder: (c) {
      context = c;
      return const SizedBox.shrink();
    })), overrides: [shareRepositoryProvider.overrideWithValue(_BadShare()), shareHostProvider.overrideWithValue('note.example.com')]);
    showShareNoteSheet(context, noteId: 'n1', title: 'Biên bản').ignore();
    await _settle(tester);
    await _settle(tester);
    expect(find.byKey(const Key('share-link-error')), findsOneWidget); // Q315: nằm trong bảng, không còn là SnackBar bị bảng che
    await _finish(tester);
  });

  testWidgets('tích việc trong ghi chú mà việc ở lịch không cập nhật được thì báo', (tester) async {
    final c = await _pump(tester, const Scaffold(body: EditorPage(args: EditorArgs(noteId: 'n1'))), overrides: [tasksProvider.overrideWith(_BadTasks.new)]);
    final sub = c.listen(tasksProvider, (_, _) {});
    await _settle(tester);
    await tester.enterText(find.byType(TextField).first, 'Đổi tên');
    await _settle(tester);
    expect(find.text('Không lưu được việc. Kiểm tra mạng rồi thử lại.'), findsOneWidget);
    sub.close();
    await _finish(tester);
  });

  testWidgets('nhập tệp có người tham gia mà chưa tải được thành viên: báo lỗi, không nhập thiếu', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final json = exportJson(WorkspaceExport(workspaceName: 'Cũ', exportedAt: DateTime.utc(2026, 12, 26), events: [
      CalendarEvent.allDay(id: 'e', title: 'Nghỉ', startDate: DateTime.utc(2027, 1, 1), attendees: const ['u2']),
    ]));
    await _pump(tester, const Scaffold(body: ImportPage()), overrides: [
      useLocalDataProvider.overrideWithValue(true),
      appDatabaseProvider.overrideWithValue(db),
      baseDatabaseProvider.overrideWithValue(db),
      membersProvider.overrideWith(_BadMembers.new),
      importPickerProvider.overrideWithValue(() async => (name: 'a.json', bytes: Uint8List.fromList(utf8.encode(json)))),
    ]);
    await tester.tap(find.byKey(const Key('import-pick')));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('import-confirm')));
    await _settle(tester);
    expect(find.text(vi.importErrFailed), findsOneWidget);
    expect((await tester.runAsync(() => db.events.all()))!, isEmpty);
    await _finish(tester);
  });

  testWidgets('tham gia xong mà chưa chuyển được không gian thì nói rõ', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
    await auth.signUpWithEmail('lan@example.com', 'mat-khau-dai');
    final uid = auth.currentUser!.id;
    final store = InMemoryDocStore();
    final fn = FakeFunctionsGateway();
    fn.replies['previewInvite'] = {'workspaceName': 'Nhóm thiết kế', 'role': 'viewer'};
    fn.replies['acceptInvite'] = {'workspaceId': 'b', 'role': 'viewer'};
    var ops = 0;
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      useLocalDataProvider.overrideWithValue(true),
      releaseModeProvider.overrideWithValue(true),
      authRepositoryProvider.overrideWithValue(auth),
      docStoreProvider.overrideWithValue(store),
      functionsGatewayProvider.overrideWithValue(fn),
      workspacesProvider.overrideWith(_NoSwitch.new),
      outboxRecorderProvider.overrideWith((ref) => OutboxRecorder(ref.watch(appDatabaseProvider), now: () => DateTime.utc(2026), newOpId: () => 'op${ops++}')),
      syncNowActionProvider.overrideWithValue(() async => store.commit([DocWrite.set('users/$uid/memberships/b', {'role': 'viewer'}), DocWrite.set('workspaces/b', {'name': 'Nhóm thiết kế'})])),
    ]);
    addTearDown(c.dispose);
    c.read(sessionProvider.notifier).signIn();
    final router = GoRouter(initialLocation: '/join/b.Abc_def-ghiJKLmnopQRStuvwxyz0123456789ABCDE', routes: [
      GoRoute(path: '/join/:token', builder: (_, s) => JoinPage(token: s.pathParameters['token']!)),
      GoRoute(path: '/notes', builder: (_, _) => const Scaffold(body: Text('GHI CHU'))),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp.router(routerConfig: router, theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales)));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byType(SlideToJoin));
    await tester.tap(find.bySemanticsLabel(vi.wsfSlideOrTap));
    await tester.pumpAndSettle(const Duration(seconds: 1));
    await tester.tap(find.text(vi.wsfOpenNotes));
    await tester.pumpAndSettle();
    expect(find.text(vi.wsAdminErrorText(WorkspaceAdminError.needsNetwork)), findsOneWidget);
  });
}
