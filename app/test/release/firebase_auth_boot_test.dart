import 'dart:io';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_file_share_gateway.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/l10n/app_localizations_vi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// LOGIC-FIRST L2: toàn bộ app khi Firebase Auth khả dụng (cổng giả): đăng ký → đồng ý → tạo không gian → tạo ghi chú; mở lại app thì giữ phiên.
void main() {
  setUpAll(loadTestFonts);
  final l = AppLocalizationsVi();

  Future<void> settle(WidgetTester tester, [int n = 6]) async {
    for (var i = 0; i < n; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  testWidgets('đăng ký, dùng app, tắt mở lại vẫn đăng nhập; đăng xuất về màn chào', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tmp = Directory.systemTemp.createTempSync('fb_boot');
    addTearDown(() => tmp.deleteSync(recursive: true));
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final gw = FakeFirebaseAuthGateway();

    Future<ProviderContainer> boot() async {
      await tester.pumpWidget(ProviderScope(
        overrides: [
          releaseModeProvider.overrideWithValue(true),
          useLocalDataProvider.overrideWithValue(true),
          firebaseReadyProvider.overrideWithValue(true),
          firebaseAuthGatewayProvider.overrideWithValue(gw),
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
    var c = await boot();
    expect(loc(c), '/welcome');
    await tester.tap(find.text(l.authIntroStart));
    await settle(tester);
    expect(find.byKey(const Key('login-email')), findsOneWidget);
    await tester.tap(find.byKey(const Key('login-toggle-mode')));
    await settle(tester, 2);
    await tester.enterText(find.descendant(of: find.byKey(const Key('login-email')), matching: find.byType(EditableText)), 'Lan.Anh@Example.com');
    await tester.enterText(find.descendant(of: find.byKey(const Key('login-password')), matching: find.byType(EditableText)), 'secret-123');
    await tester.tap(find.byKey(const Key('login-submit')));
    await settle(tester, 8);
    expect(loc(c), '/consent');
    await tester.tap(find.text(l.authConsentDecline));
    await settle(tester, 8);
    await tester.tap(find.text(l.authIntroSkip));
    await settle(tester);
    expect(find.text('lan.anh@example.com'), findsNothing, reason: 'không in email ra màn chọn không gian');
    await tester.tap(find.text(l.authChooseCreate));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Nhà');
    await settle(tester, 2);
    await tester.tap(find.text(l.wsfCreateTitle).last);
    await settle(tester, 10);
    await tester.tap(find.text('Để sau, vào ghi chú'));
    await settle(tester, 8);
    expect(loc(c), '/notes');

    // Người dùng Firebase là chủ sở hữu dữ liệu trên máy: tạo được ghi chú, id người dùng là uid.
    expect(c.read(currentUserIdProvider), isNot('local'));
    await tester.runAsync(() => c.read(notesRepositoryProvider).loadNotes());

    // Mở lại app: cổng còn phiên, prefs còn đồng ý/không gian → thẳng /notes.
    await tester.pumpWidget(const SizedBox.shrink());
    await settle(tester, 2);
    c = await boot();
    expect(loc(c), '/notes');
    expect(c.read(authRepositoryProvider).currentUser?.email, 'lan.anh@example.com');

    // Đăng xuất: về màn chào.
    await c.read(authControllerProvider.notifier).signOut();
    await settle(tester, 6);
    expect(loc(c), '/welcome');
    expect(tester.takeException(), isNull);
  });
}
