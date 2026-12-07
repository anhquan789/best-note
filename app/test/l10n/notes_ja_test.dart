import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/notes/note_views.dart';
import 'package:best_note/features/notes/notes_l10n.dart';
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

/// WP-18 lát 2: chữ của nhóm Ghi chú đổi theo ngôn ngữ, ja không tràn ở 200%.
void main() {
  setUpAll(loadTestFonts);

  test('hàm chọn chuỗi theo giá trị (ghim, màu, biểu tượng, sắp xếp, nhóm, điều kiện) đúng ở cả ba ngôn ngữ', () {
    final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));
    expect((vi.pinLabel(true, 'A'), en.pinLabel(false, 'A'), ja.pinLabel(true, 'A')), ('Bỏ ghim A', 'Pin A', '「A」のピン留めを外す'));
    expect((vi.styleColorLabel(0), en.styleColorLabel(1), ja.styleColorLabel(2)), ('Màu Xanh dương', 'Color Green', '色：オレンジ'));
    expect(en.styleColorName(9), en.styleColorName(1), reason: 'chỉ số vòng quanh 8 màu');
    expect((vi.styleIconLabel('star'), en.styleIconLabel('mail'), ja.styleIconLabel('khong-co')), ('Biểu tượng Ngôi sao', 'Icon Mail', 'アイコン：khong-co'));
    expect((en.gallerySortedBy(GallerySort.name), ja.gallerySortName(GallerySort.edited)), ('Sorted by: Name (A–Z)', '編集日'));
    expect((vi.galleryGroupName(GalleryGroupKey.week), en.galleryGroupName(GalleryGroupKey.today), ja.galleryGroupName(GalleryGroupKey.older)), ('7 ngày qua', 'Today', 'それ以前'));
    expect(en.smartRuleLabel(const EditedWithinRule(7)), 'Edited in the last 7 days');
    expect(ja.smartRuleLabel(const PinnedRule()), 'ピン留め済み');
    expect(vi.smartRuleLabel(const TagRule('t'), tagName: 'kế-hoạch'), '#kế-hoạch');
  });

  testWidgets('Ghi chú bằng tiếng Nhật: tiêu đề và bố cục', (tester) async {
    await open(tester, '/notes', 'ja');
    expect(find.text('ノート'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Ghi chú bằng tiếng Anh', (tester) async {
    await open(tester, '/notes', 'en');
    expect(find.text('Notes'), findsWidgets);
  });

  for (final route in ['/notes', '/notes/new', '/notes/templates', '/notes/gallery', '/notes/smart']) {
    testWidgets('ja ở $route: không tràn ở chữ 200% và giao diện tối', (tester) async {
      await open(tester, route, 'ja', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  }
}
