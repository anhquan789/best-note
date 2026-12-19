import 'dart:io';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_file_share_gateway.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
import 'package:best_note/data/local/local_auth_repository.dart';
import 'package:best_note/data/local/local_workspace_admin_repository.dart';
import 'package:best_note/data/local/local_workspace_repository.dart';
import 'package:best_note/data/local/local_workspace_store.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/l10n/app_localizations_vi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

Future<SharedPreferences> freshPrefs() async {
  SharedPreferences.setMockInitialValues({});
  return SharedPreferences.getInstance();
}

/// Q152 (R0): phiên cục bộ ở bản release không lộ dữ liệu demo và không mất trạng thái.
void main() {
  setUpAll(loadTestFonts);
  final l = AppLocalizationsVi();

  group('LocalWorkspaceStore và các repository cục bộ', () {
    test('chưa tạo thì chưa có; lưu rồi đọc lại đúng tên/màu/biểu tượng (kể cả với đối tượng mới cùng prefs)', () async {
      final prefs = await freshPrefs();
      expect(LocalWorkspaceStore(prefs).load(), isNull);
      await LocalWorkspaceStore(prefs).save(name: 'Nhà', colorIndex: 3, icon: 'home');
      final w = LocalWorkspaceStore(prefs).load()!;
      expect((w.name, w.colorIndex, w.icon), ('Nhà', 3, 'home'));
    });
    test('không có prefs: không ném, không lưu', () async {
      final s = LocalWorkspaceStore(null);
      await s.save(name: 'x', colorIndex: 0, icon: 'a');
      expect(s.load(), isNull);
    });
    test('createWorkspace lưu vào kho', () async {
      final prefs = await freshPrefs();
      await LocalWorkspaceRepository(store: LocalWorkspaceStore(prefs)).createWorkspace(name: 'Nhà', colorIndex: 2, icon: 'folder');
      expect(LocalWorkspaceStore(prefs).load()!.name, 'Nhà');
    });
    test('LocalWorkspaceAdminRepository: rỗng khi chưa tạo; sau đó một không gian do mình làm chủ; đổi tên lưu lại', () async {
      final prefs = await freshPrefs();
      final repo = LocalWorkspaceAdminRepository(LocalWorkspaceStore(prefs));
      expect(await repo.loadAll(), isEmpty);
      await LocalWorkspaceStore(prefs).save(name: 'Nhà', colorIndex: 1, icon: 'home');
      final all = await repo.loadAll();
      expect(all.single.id, localWorkspaceId);
      expect((all.single.name, all.single.initial, all.single.colorIndex, all.single.role), ('Nhà', 'N', 1, WorkspaceRole.owner));
      await repo.updateInfo(localWorkspaceId, name: 'Nhà mới', colorIndex: 4);
      expect((await LocalWorkspaceAdminRepository(LocalWorkspaceStore(prefs)).loadAll()).single.name, 'Nhà mới');
    });
    test('các thao tác cần máy chủ (chuyển quyền, rời, xóa) báo chưa khả dụng', () async {
      final repo = LocalWorkspaceAdminRepository(LocalWorkspaceStore(await freshPrefs()));
      for (final f in <Future<void> Function()>[() => repo.transferOwnership('x', 'y'), () => repo.leave('x', wipeLocal: false), () => repo.scheduleDelete('x', typedName: 'x'), () => repo.undoDelete('x')]) {
        await expectLater(f(), throwsA(isA<WorkspaceAdminException>().having((e) => e.error, 'error', WorkspaceAdminError.unavailable)));
      }
    });
  });

  group('phiên được lưu qua lần mở app sau', () {
    test('LocalAuthRepository: đăng nhập lưu; đối tượng mới cùng prefs có sẵn phiên; đăng xuất xóa', () async {
      final prefs = await freshPrefs();
      expect(LocalAuthRepository(prefs: prefs).currentUser, isNull);
      await LocalAuthRepository(prefs: prefs).signIn(AuthProviderKind.local);
      expect(LocalAuthRepository(prefs: prefs).currentUser?.id, 'local');
      await LocalAuthRepository(prefs: prefs).signOut();
      expect(LocalAuthRepository(prefs: prefs).currentUser, isNull);
    });
    test('SessionNotifier: đồng ý và đã chọn không gian được khôi phục; đăng xuất xóa chúng', () async {
      final prefs = await freshPrefs();
      ProviderContainer make() {
        final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
        addTearDown(c.dispose);
        return c;
      }

      final a = make();
      a.read(sessionProvider.notifier)
        ..signIn()
        ..consent()
        ..chooseWorkspace();
      final b = make().read(sessionProvider);
      expect((b.consented, b.workspaceChosen), (true, true));
      expect(b.signedIn, isFalse, reason: 'đăng nhập do repository xác nhận, không lưu riêng');
      a.read(sessionProvider.notifier).signOut();
      final c = make().read(sessionProvider);
      expect((c.consented, c.workspaceChosen), (false, false));
    });
  });

  group('hành trình ở release', () {
    Future<void> settle(WidgetTester tester, [int n = 6]) async {
      for (var i = 0; i < n; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    final banned = ['Studio Hoa Mai', 'Quân Phạm', 'Google', 'CS-14', 'GQ-33'];
    List<String> leaks(WidgetTester tester) => [
          for (final t in tester.widgetList<Text>(find.byType(Text)))
            for (final b in banned)
              if ((t.data ?? '').contains(b)) '$b trong "${t.data}"',
        ];

    Future<ProviderContainer> boot(WidgetTester tester, SharedPreferences prefs, Directory tmp) async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          releaseModeProvider.overrideWithValue(true),
          useLocalDataProvider.overrideWithValue(true),
          bootRoleOverride(debug: false),
          sharedPreferencesProvider.overrideWithValue(prefs),
          notificationsGatewayProvider.overrideWithValue(FakeNotificationsGateway()),
          fileShareGatewayProvider.overrideWithValue(FakeFileShareGateway()),
          exportTempDirProvider.overrideWithValue(() async => tmp),
        ],
        child: const BestNoteApp(),
      ));
      await settle(tester, 8);
      return ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
    }

    String loc(ProviderContainer c) => c.read(routerProvider).routerDelegate.currentConfiguration.last.matchedLocation;

    testWidgets('tạo "Nhà": đầu danh sách ghi "Nhà", không lộ dữ liệu demo; mở lại app vào thẳng /notes', (tester) async {
      tester.view.physicalSize = const Size(402, 874);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final tmp = Directory.systemTemp.createTempSync('polish');
      addTearDown(() => tmp.deleteSync(recursive: true));
      final prefs = await freshPrefs();
      var c = await boot(tester, prefs, tmp);

      await tester.tap(find.text(l.authIntroStart));
      await settle(tester);
      await tester.tap(find.byKey(const Key('login-local')));
      await settle(tester);
      await tester.tap(find.text(l.authConsentDecline));
      await settle(tester, 8);
      await tester.tap(find.text(l.authIntroSkip));
      await settle(tester);
      expect(loc(c), '/choose');
      expect(leaks(tester), isEmpty, reason: 'màn chọn không gian');
      await tester.tap(find.text(l.authChooseCreate));
      await settle(tester);
      await tester.enterText(find.byType(TextField), 'Nhà');
      await settle(tester, 2);
      await tester.tap(find.text(l.wsfCreateTitle).last);
      await settle(tester, 10);
      await tester.tap(find.text('Để sau, vào ghi chú'));
      await settle(tester, 8);
      expect(loc(c), '/notes');
      expect(find.text('Nhà'), findsWidgets, reason: 'đầu danh sách ghi tên không gian vừa tạo');
      expect(leaks(tester), isEmpty, reason: 'danh sách ghi chú');

      for (final route in ['/calendar', '/settings', '/settings/profile']) {
        c.read(routerProvider).go(route);
        await settle(tester, 8);
        expect(leaks(tester), isEmpty, reason: route);
        expect(tester.takeException(), isNull, reason: route);
      }
      expect(find.text(l.authProfileEmailLocal), findsOneWidget, reason: 'hồ sơ cục bộ nói dữ liệu nằm trên máy này');

      // Mở lại app: container mới, cùng prefs.
      await tester.pumpWidget(const SizedBox.shrink());
      await settle(tester, 2);
      c = await boot(tester, prefs, tmp);
      expect(loc(c), '/notes', reason: 'không lặp onboarding');
      expect(find.text('Nhà'), findsWidgets);
      expect(leaks(tester), isEmpty);
    });
  });
}
