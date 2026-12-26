import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/core/utils/attachment_rules.dart';
import 'package:best_note/l10n/collab_l10n.dart';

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

/// Q56 đợt 5 (Bình luận, Tệp đính kèm, Ảnh): chữ đổi theo ngôn ngữ, ja không tràn ở 200% sáng/tối.
void main() {
  setUpAll(loadTestFonts);

  test('hàm chọn/ghép và khóa tham số đúng ở ba ngôn ngữ', () {
    final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));
    expect((vi.commentsRepliesText(0), vi.commentsRepliesText(3), en.commentsRepliesText(1), en.commentsRepliesText(2), ja.commentsRepliesText(4)), ('Chưa có trả lời', '3 trả lời', '1 reply', '2 replies', '返信4件'));
    expect((vi.attachmentCountText(0, 'x'), vi.attachmentCountText(2, '1,5 MB'), en.attachmentCountText(1, '3 MB'), ja.attachmentCountText(3, '2 MB')), ('Chưa có tệp', '2 tệp · 1,5 MB', '1 file · 3 MB', '3件のファイル · 2 MB'));
    for (final p in AttachmentProblem.values) {
      for (final l in [vi, en, ja]) {
        expect(l.attachmentProblemText(p, 'a.pdf'), isNotEmpty, reason: '${l.localeName} $p');
      }
    }
    expect(en.attachmentProblemText(AttachmentProblem.tooLarge, 'a.pdf'), contains('a.pdf'));
    expect((vi.imageCount(2), en.imageCount(1), en.imageCount(5), ja.imageCount(3)), ('2 ảnh', '1 image', '5 images', '画像3枚'));
    expect((commentsCounter(3, 2000), imagePosition(2, 9), imageZoom(1.5)), ('3/2000', '2/9', '150%'));
    expect((vi.commentsResolvedBy('An'), en.commentsResolvedBy('An'), ja.commentsResolvedBy('An')), ('Đã xử lý bởi An', 'Resolved by An', 'Anが解決しました'));
  });

  testWidgets('Tệp đính kèm bằng tiếng Nhật', (tester) async {
    await open(tester, '/notes/edit/n1/attachments', 'ja');
    expect(find.text('添付ファイル'), findsWidgets);
    expect(tester.takeException(), isNull);
  });

  for (final route in ['/notes/edit/n1/comments', '/notes/edit/n1/comments/new', '/notes/edit/n1/attachments', '/notes/edit/n1/images']) {
    testWidgets('ja ở $route: không tràn ở chữ 200% và giao diện tối', (tester) async {
      await open(tester, route, 'ja', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  }
}
