import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/data/privacy/privacy_state.dart';
import 'package:best_note/l10n/privacy_l10n.dart';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _S extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

Future<void> open(WidgetTester tester, String route, String lang, {double scale = 1, bool dark = false}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'pref.language': lang, if (dark) 'pref.themeMode': 'dark', if (scale != 1) 'pref.textScale': (scale * 100).round()});
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(sp), sessionProvider.overrideWith(_S.new), currentRoleProvider.overrideWith(_Owner.new)], child: const BestNoteApp()));
  await tester.pump(const Duration(seconds: 1));
  ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider).go(route);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Q56 đợt 4 (Quyền riêng tư, khóa ứng dụng, tính năng tạm tắt, đăng xuất): chữ đổi theo ngôn ngữ, ja không tràn ở 200% sáng/tối.
void main() {
  setUpAll(loadTestFonts);

  test('hàm chọn/ghép và khóa tham số đúng ở ba ngôn ngữ', () {
    final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));
    expect(vi.privacySends.length, 3);
    expect(vi.privacyNever.length, 2);
    expect(ja.privacySends.first, isNot(vi.privacySends.first));
    expect((vi.privacyFeatureNameText('gcal'), en.privacyFeatureNameText('sync'), ja.privacyFeatureNameText('notes'), en.privacyFeatureNameText('khac')), ('Lịch Google', 'Sync', 'ノート', 'khac'));
    expect((vi.privacyCount(2), en.privacyCount(1), en.privacyCount(3), ja.privacyCount(5)), ('2 báo lỗi trên máy', '1 crash report on this device', '3 crash reports on this device', 'この端末に5件のクラッシュ報告'));
    expect((vi.featureOffTitle('Đồng bộ'), en.featureOffTitle('Sync'), ja.featureOffTitle('同期')), ('Đồng bộ tạm thời tắt', 'Sync is temporarily off', '同期は一時的にオフです'));
    expect((en.logoutUnsynced(1), en.logoutKeepOut(2), ja.logoutUnsynced(3)), ('1 unsynced change', 'Sign out, keep 2 changes on this device', '未同期の変更が3件'));
    expect(vi.privacyStatusText(const PrivacyState(), needsChoice: false), vi.privacyStatusNone);
    expect(en.privacySampleStack, contains('\n'), reason: 'dấu xuống dòng của vết lỗi mẫu được giữ');
  });

  testWidgets('Quyền riêng tư bằng tiếng Nhật', (tester) async {
    await open(tester, '/settings/privacy', 'ja');
    expect(find.text('プライバシー'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  for (final route in ['/settings/privacy', '/settings/privacy/crash', '/settings/privacy/features']) {
    testWidgets('ja ở $route: không tràn ở chữ 200% và giao diện tối', (tester) async {
      await open(tester, route, 'ja', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  }
}
