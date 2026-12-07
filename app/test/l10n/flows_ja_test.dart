import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/sync/connectivity_states.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/flows_l10n.dart';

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

/// Q56 đợt 3 (hủy diệt không gian, trạng thái kết nối, luồng thông báo, các lần họp): chữ đổi theo ngôn ngữ, ja không tràn ở 200% sáng/tối.
void main() {
  setUpAll(loadTestFonts);

  test('hàm chọn/ghép và khóa tham số đúng ở ba ngôn ngữ', () {
    final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));
    expect(vi.wsDangerDeleteEffects.length, 3);
    expect(ja.wsDangerLeaveEffects.first.$1, isNot(vi.wsDangerLeaveEffects.first.$1));
    expect((vi.wsDangerMembersCount(3), en.wsDangerMembersCount(1), ja.wsDangerMembersCount(4)), ('3 thành viên', '1 member', '4人のメンバー'));
    expect((vi.seriesSummary(2, 3), en.seriesSummary(2, 3), ja.seriesOrdinal(4)), ('2 lần đã họp · 3 lần sắp tới', '2 held · 3 upcoming', '第4回'));
    expect((en.seriesCarry(1), en.seriesCarry(3)), ('Carry 1 unfinished task to this meeting', 'Carry 3 unfinished tasks to this meeting'));
    expect((vi.connectivityNeedTitle('tạo không gian'), en.connectivityNeedRole('Admin'), ja.connectivityNeedRole('管理者')), ('Cần mạng để tạo không gian', 'Admin permission or higher is required', '管理者以上の権限が必要です'));
    for (final a in offlineActions) {
      for (final l in [vi, en, ja]) {
        expect(l.offlineActionLabel(a), isNotEmpty, reason: '${l.localeName} ${a.id}');
        expect(l.offlineActionVerb(a), isNotEmpty, reason: '${l.localeName} ${a.id}');
      }
    }
    final a = offlineActions.firstWhere((x) => x.id == 'ws-create');
    expect((vi.offlineActionLabel(a), en.offlineActionLabel(a), ja.offlineActionVerb(a)), ('Tạo không gian làm việc', 'Create a workspace', 'ワークスペースを作成する'));
  });

  testWidgets('Cần mạng hay không bằng tiếng Nhật', (tester) async {
    await open(tester, '/settings/offline-actions', 'ja');
    expect(find.text('接続は必要？'), findsWidgets);
    expect(find.text('ワークスペースを作成'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  for (final route in ['/settings/workspace/transfer', '/settings/workspace/transfer/confirm?to=m1', '/settings/workspace/delete', '/settings/workspace/leave', '/settings/offline-actions']) {
    testWidgets('ja ở $route: không tràn ở chữ 200% và giao diện tối', (tester) async {
      await open(tester, route, 'ja', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  }
}
