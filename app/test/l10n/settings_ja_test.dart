import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/security/app_lock.dart' show LockTimeout;
import 'package:best_note/data/settings/reach.dart';
import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:best_note/features/settings/settings_l10n.dart';
import 'package:best_note/l10n/app_localizations.dart';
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

/// WP-18 lát 3 (phần Cài đặt, đợt 1): chữ đổi theo ngôn ngữ, ja không tràn ở 200% và giao diện tối.
void main() {
  setUpAll(loadTestFonts);

  test('hàm ghép/chọn chuỗi của Cài đặt đúng ở cả ba ngôn ngữ', () {
    final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));
    expect((vi.settingsCalDurationText(45), en.settingsCalDurationText(120), ja.settingsCalDurationText(90)), ('45 phút', '2 h', '1時間30分'));
    expect(vi.settingsCalDurationText(90), '1 giờ 30 phút');
    expect(en.settingsUsageHistoryText('Hôm nay', true, false), 'Hôm nay · sharing on · crash reports off');
    expect(vi.settingsUsageHistoryText('x', false, true), 'x · chia sẻ tắt · báo lỗi bật');
    expect(vi.settingsLockLimits.length, 4);
    expect(ja.settingsLockLimits.first, isNot(vi.settingsLockLimits.first));
    expect((vi.settingsReachText(250), en.settingsReachText(250)), ('Tầm với của bạn: khoảng 250 dp (≈ 4,0 cm)', 'Your reach: about 250 dp (≈ 4.0 cm)'));
    expect((vi.settingsReachZoneText(ReachZone.red), en.settingsReachZoneText(ReachZone.green), ja.settingsReachZoneText(ReachZone.yellow)), ('đỏ (khó)', 'green (easy)', '黄（やや伸ばす）'));
    expect((vi.editSimMergedAutoText(0), vi.editSimMergedAutoText(2)), ('Không cần gộp tự động.', 'Đã tự gộp 2 khối chỉ một bên sửa.'));
    expect(en.editSimMergedAutoText(1), contains('1 block '));
    expect((vi.settingsTextSourceSystem(120), en.settingsTextSourceSystem(120)), ('Đang theo cỡ chữ của máy (120%).', 'Following the device text size (120%).'));
    expect(vi.editSimImeComposing(2, 5), 'Đang soạn [2–5]');
  });

  test('danh mục cài đặt: mọi nhóm và mục đều có tên đủ ba ngôn ngữ, mục có mô tả thì mô tả không rỗng', () {
    for (final code in ['vi', 'en', 'ja']) {
      final l = lookupAppLocalizations(Locale(code));
      for (final g in settingsGroups) {
        expect(l.settingsGroupTitle(g), isNot(g.id), reason: '$code nhóm ${g.id}');
        expect(l.settingsGroupDesc(g), isNotEmpty, reason: '$code nhóm ${g.id}');
        for (final i in g.items) {
          expect(l.settingsItemTitle(i), allOf(isNotEmpty, isNot(i.id)), reason: '$code mục ${i.id}');
          expect(l.settingsItemDesc(i) != null, i.hasDesc, reason: '$code mục ${i.id}');
        }
      }
    }
    final en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));
    expect((en.settingsGroupTitle(settingsGroups.first), ja.settingsGroupTitle(settingsGroups.first)), ('Account', 'アカウント'));
    expect((en.settingsMoreScopeTitle(SettingScope.workspace, workspaceName: 'Kuma'), ja.settingsMoreScopeSub(SettingScope.device)), ('Workspace: Kuma', '手元の端末のみ'));
    expect((en.settingsMoreLabel('dark_theme'), en.settingsMoreOnOff(true), ja.settingsMoreOnOff(false)), ('Dark appearance', 'On', 'オフ'));
    expect(en.settingsMoreOfflineSummary(2, 6), 'Keeping 2 workspaces ready · 6 calendar months');
    expect(en.settingsMoreOfflineSummary(1, 1), 'Keeping 1 workspace ready · 1 calendar month');
  });

  test('hàm chọn chuỗi của lát cuối đúng ở ba ngôn ngữ', () {
    final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));
    final now = DateTime.utc(2026, 12, 7, 12);
    expect((vi.settingsSecLastActiveText(now, now), en.settingsSecLastActiveText(now, now.subtract(const Duration(minutes: 5))), ja.settingsSecLastActiveText(now, now.subtract(const Duration(hours: 3)))), ('Vừa dùng', 'Used 5 minutes ago', '3時間前に使用'));
    expect(en.settingsSecLastActiveText(now, now.subtract(const Duration(days: 1))), 'Used 1 day ago');
    expect((vi.settingsSecPlatformName(2), en.settingsSecPlatformName(2), ja.settingsSecPlatformName(2)), ('Trình duyệt', 'Browser', 'ブラウザ'));
    expect(en.settingsSecReasons.length, 5);
    expect(ja.settingsSecReasons.first.$1, isNot(vi.settingsSecReasons.first.$1));
    expect((vi.settingsPrefsShortcutName('bold'), en.settingsPrefsShortcutName('bold'), ja.settingsPrefsShortcutResult('undo')), ('Chữ đậm', 'Bold', '元に戻しました'));
    expect((vi.settingsPrefsShortcutName('xyz'), en.settingsPrefsShortcutResult('xyz')), ('Quay lại', 'Went back to the previous screen'));
    expect((vi.settingsPrefsLineHeightName(165), en.settingsPrefsLineHeightName(140), ja.settingsPrefsLineHeightName(200)), ('Vừa', 'Compact', 'ゆったり'));
    expect((vi.settingsM2SetupStepOf(1, 3), en.settingsM2SetupStepOf(2, 3)), ('Bước 1/3', 'Step 2/3'));
    expect((vi.settingsLogScopeName('device'), en.settingsLogScopeName('account'), ja.settingsLogScopeName('ws')), ('Máy này', 'Account', 'ワークスペース'));
    expect(en.settingsPrefsExportLead('Kuma'), contains('Kuma'));
    expect(en.releaseNote010Item1, isNot(vi.releaseNote010Item1));
    expect(settingsKeysRan('A', 'B'), 'A — B');
    expect((vi.settingsLockTimeoutName(LockTimeout.oneMinute), en.settingsLockTimeoutName(LockTimeout.immediately), ja.settingsLockTimeoutName(LockTimeout.fifteenMinutes)), ('Sau 1 phút', 'Immediately', '15分後'));
  });

  testWidgets('Cài đặt bằng tiếng Nhật', (tester) async {
    await open(tester, '/settings', 'ja');
    expect(find.text('クイック設定'), findsWidgets);
    expect(find.text('アカウント'), findsWidgets, reason: 'tên nhóm trong danh mục theo ngôn ngữ');
    expect(tester.takeException(), isNull);
  });

  testWidgets('Cài đặt bằng tiếng Anh', (tester) async {
    await open(tester, '/settings', 'en');
    expect(find.text('Quick settings'), findsWidgets);
  });

  for (final route in ['/settings', '/settings/appearance', '/settings/text', '/settings/usage', '/settings/about', '/settings/account', '/settings/setup', '/settings/reach', '/settings/ime', '/settings/merge-lab', '/settings/storage', '/settings/calendar', '/settings/whatsnew', '/settings/notif', '/settings/region', '/settings/sync', '/settings/applock', '/settings/language', '/settings/layout', '/settings/offline', '/settings/scopes', '/settings/devices', '/settings/notes', '/settings/gestures', '/settings/shortcuts', '/settings/export', '/settings/log', '/settings/quick', '/settings/studio', '/settings/security', '/settings/report']) {
    testWidgets('ja ở $route: không tràn ở chữ 200% và giao diện tối', (tester) async {
      await open(tester, route, 'ja', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  }
}
