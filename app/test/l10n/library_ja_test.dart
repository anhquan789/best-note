import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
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

/// Q56 đợt 2 (Tìm kiếm, Thùng rác, Thẻ, Thư mục): chữ đổi theo ngôn ngữ, ja không tràn ở 200% sáng/tối.
void main() {
  setUpAll(loadTestFonts);

  test('khóa có tham số/số nhiều của nhóm Thư viện đúng ở ba ngôn ngữ', () {
    final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));
    expect((vi.foldersNoteCount(3), en.foldersNoteCount(1), en.foldersNoteCount(2), ja.foldersNoteCount(5)), ('3 ghi chú', '1 note', '2 notes', '5件のノート'));
    expect((vi.trashDaysLeft(3), en.trashDaysLeft(1), ja.trashDaysLeft(7)), ('Còn 3 ngày', '1 day left', '残り7日'));
    expect((vi.searchResultCount(2), en.searchResultCount(1), en.searchResultCount(9)), ('2 KẾT QUẢ', '1 RESULT', '9 RESULTS'));
    expect((vi.tagsMerged('a', 'b'), en.tagsMerged('a', 'b'), ja.tagsMerged('a', 'b')), ('Đã gộp #a vào #b', 'Merged #a into #b', '#a を #b に統合しました'));
    expect(en.tagsMergeText(2, 'a', 'b'), '2 notes tagged #a will move to #b, then tag #a is deleted.');
    expect(en.trashRestoredOne('“X”', ''), 'Restored to “X” with its version history');
    expect(vi.trashDeletedBy('Linh', vi.trashToday), 'Linh đã xóa · hôm nay');
    expect(en.trashDeletedBy('Linh', en.trashDaysAgo(2)), 'Linh deleted · 2 days ago');
  });

  testWidgets('Thùng rác bằng tiếng Nhật', (tester) async {
    await open(tester, '/notes/trash', 'ja');
    expect(find.text('ゴミ箱'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Thẻ và Thư mục bằng tiếng Anh', (tester) async {
    await open(tester, '/notes/tags', 'en');
    expect(find.text('Tags'), findsWidgets);
  });

  for (final route in ['/notes/search', '/notes/trash', '/notes/tags', '/notes/folders']) {
    testWidgets('ja ở $route: không tràn ở chữ 200% và giao diện tối', (tester) async {
      await open(tester, route, 'ja', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  }
}
