import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _S extends SessionNotifier {
  _S(this.s);
  final SessionState s;
  @override
  SessionState build() => s;
}

const _out = SessionState();
const _in = SessionState(signedIn: true);
const _consented = SessionState(signedIn: true, consented: true);
const _ready = SessionState(signedIn: true, consented: true, workspaceChosen: true);

Future<void> open(WidgetTester tester, String route, SessionState session, String lang, {double scale = 1, bool dark = false}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({'pref.language': lang, if (dark) 'pref.themeMode': 'dark', if (scale != 1) 'pref.textScale': (scale * 100).round()});
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(overrides: [sharedPreferencesProvider.overrideWithValue(sp), sessionProvider.overrideWith(() => _S(session))], child: const BestNoteApp()));
  await tester.pump(const Duration(seconds: 1));
  ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider).go(route);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Q56 đợt 6 (Xác thực: chào mừng, đăng nhập, đồng ý, giới thiệu, chọn không gian, hết phiên, hồ sơ, pháp lý, xóa tài khoản).
void main() {
  setUpAll(loadTestFonts);

  test('ba ngôn ngữ đều có chữ riêng, số nhiều và từ xác nhận đổi theo ngôn ngữ', () {
    final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));
    expect((vi.authDelOwnerRemain(2), en.authDelOwnerRemain(1), en.authDelOwnerRemain(2), ja.authDelOwnerRemain(2)), ('Còn 2 việc cần xử lý', '1 task left to handle', '2 tasks left to handle', '対応が必要なもの：2件'));
    expect((vi.authDelConfirmWord, en.authDelConfirmWord, ja.authDelConfirmWord), ('XÓA', 'DELETE', '削除'));
    expect(en.authLoginAgreePost, '.');
    expect(ja.authLoginAgreePre + ja.authLegalTabTerms + ja.authLoginAnd + ja.authLoginPrivacyLink + ja.authLoginAgreePost, '続行すると、利用規約とプライバシーポリシーに同意したことになります。');
  });

  final cases = <(String, SessionState, String)>[
    ('/welcome', _out, 'Best Note Dev へようこそ'),
    ('/login', _out, 'ようこそ'),
    ('/legal', _out, '法務とサポート'),
    ('/session-expired', _out, 'セッションの有効期限が切れました'),
    ('/session-expired?state=deleted', _out, 'アカウントは存在しません'),
    ('/consent', _in, 'Best Note Dev の改善にご協力いただけますか？'),
    ('/intro', _consented, 'チームでノートを共有'),
    ('/choose', _consented, 'どのように始めますか？'),
    ('/settings/profile', _ready, 'プロフィール'),
    ('/delete/info', _ready, '削除する前にご確認ください'),
    ('/delete/owner', _ready, 'ワークスペースの対応'),
    ('/delete/confirm', _ready, '削除の確認'),
    ('/delete/done', _ready, 'ログアウトしました（試用版）'), // không có ?cloud=1: bản thử (Q355)
    ('/delete/done?cloud=1', _ready, 'アカウントを削除しました'),
  ];
  for (final (route, session, text) in cases) {
    testWidgets('ja ở $route: đúng chữ', (tester) async {
      await open(tester, route, session, 'ja');
      expect(find.text(text), findsWidgets);
      expect(tester.takeException(), isNull);
    });
    testWidgets('ja ở $route: không tràn ở chữ 200% và giao diện tối', (tester) async {
      await open(tester, route, session, 'ja', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  }
}
