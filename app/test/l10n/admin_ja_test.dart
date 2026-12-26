import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/l10n/admin_l10n.dart';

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

/// Q56 đợt 1 (quản trị không gian, thành viên, sheet giao việc): chữ đổi theo ngôn ngữ, ja không tràn ở 200% sáng/tối.
void main() {
  setUpAll(loadTestFonts);

  test('hàm chọn/ghép chuỗi của nhóm quản trị và thành viên đúng ở ba ngôn ngữ', () {
    final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));
    expect((vi.wsAdminUnreadText(5), en.wsAdminUnreadText(120), ja.wsAdminUnreadText(3)), ('5 chưa đọc', '99+ unread', '未読3件'));
    expect(vi.wsAdminUnreadText(100), '99+ chưa đọc');
    expect((vi.wsAdminErrorText(WorkspaceAdminError.emptyName), en.wsAdminErrorText(WorkspaceAdminError.notFound), ja.wsAdminErrorText(WorkspaceAdminError.undoExpired)), ('Hãy nhập tên không gian', "This workspace wasn't found", '元に戻せる期限が過ぎました'));
    expect(en.wsAdminErrorText(WorkspaceAdminError.nameTooLong), contains('$workspaceNameMax'));
    for (final e in WorkspaceAdminError.values) {
      for (final l in [vi, en, ja]) {
        expect(l.wsAdminErrorText(e), isNotEmpty, reason: '${l.localeName} $e');
      }
    }
    final ago = const Duration(minutes: 5);
    expect((vi.membersPageSentText(Duration.zero), en.membersPageSentText(ago), ja.membersPageSentText(const Duration(hours: 3))), ('Gửi vừa xong', 'Sent 5 minutes ago', '3時間前に送信'));
    expect((en.membersPageSentText(const Duration(days: 1)), en.membersPageSentText(const Duration(days: 4))), ('Sent yesterday', 'Sent 4 days ago'));
    expect((vi.membersPageChangeRoleOf('An'), en.membersPageRoleChanged('An', 'Editor'), ja.wsAdminRemoveTitle('An')), ('Đổi vai trò của An', 'Changed An to Editor', 'Anをワークスペースから削除しますか？'));
  });

  testWidgets('Thành viên bằng tiếng Nhật', (tester) async {
    await open(tester, '/settings/members', 'ja');
    expect(find.text('メンバー'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  for (final route in ['/settings/members', '/settings/members/roles', '/settings/workspace']) {
    testWidgets('ja ở $route: không tràn ở chữ 200% và giao diện tối', (tester) async {
      await open(tester, route, 'ja', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  }
}
