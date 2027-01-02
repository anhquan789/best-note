import 'dart:io';

import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_file_share_gateway.dart';
import 'package:best_note/data/fake/fake_notifications_gateway.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';
import 'package:best_note/core/router/guards.dart';
import '../l10n/no_internal_codes_test.dart' show internalCode;

/// Q227: ở bản release, không màn nào trong số này hiện mã nội bộ.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('release: tùy chỉnh nhanh, thiết lập, studio, vùng với tới, các màn gói không lộ mã nội bộ', (tester) async {
    tester.view.physicalSize = const Size(402, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final tmp = Directory.systemTemp.createTempSync('codes');
    addTearDown(() => tmp.deleteSync(recursive: true));
    SharedPreferences.setMockInitialValues({'pref.language': 'vi'});
    final prefs = await SharedPreferences.getInstance();
    await tester.pumpWidget(ProviderScope(
      overrides: [
        releaseModeProvider.overrideWithValue(true),
        useLocalDataProvider.overrideWithValue(true),
        bootRoleOverride(debug: false),
        sharedPreferencesProvider.overrideWithValue(prefs),
        notificationsGatewayProvider.overrideWithValue(FakeNotificationsGateway()),
        fileShareGatewayProvider.overrideWithValue(FakeFileShareGateway()),
        exportTempDirProvider.overrideWithValue(() async => tmp),
        sessionProvider.overrideWith(_Signed.new),
      ],
      child: const BestNoteApp(),
    ));
    Future<void> settle() async {
      for (var i = 0; i < 6; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 300));
      }
    }

    await settle();
    final router = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider);
    for (final path in ['/settings', '/settings/quick', '/settings/setup', '/settings/studio', '/settings/reach', '/settings/plan', '/settings/plan/upgrade', '/settings/plan/limit?kind=members']) {
      router.go(path);
      await settle();
      expect(router.routerDelegate.currentConfiguration.last.matchedLocation, path.split('?').first, reason: 'phải tới đúng màn $path');
      final leaked = [for (final t in tester.widgetList<Text>(find.byType(Text))) if (internalCode.hasMatch(t.data ?? '')) t.data];
      expect(leaked, isEmpty, reason: path);
    }
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });
}

class _Signed extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}
