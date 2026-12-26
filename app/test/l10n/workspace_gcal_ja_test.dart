import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/features/gcal/gcal_strings.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/role_l10n.dart';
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

const _ready = SessionState(
  signedIn: true,
  consented: true,
  workspaceChosen: true,
);

Future<void> open(
  WidgetTester tester,
  String route,
  SessionState session,
  String lang, {
  double scale = 1,
  bool dark = false,
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  SharedPreferences.setMockInitialValues({
    'pref.language': lang,
    if (dark) 'pref.themeMode': 'dark',
    if (scale != 1) 'pref.textScale': (scale * 100).round(),
  });
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(sp),
        sessionProvider.overrideWith(() => _S(session)),
      ],
      child: const BestNoteApp(),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
  ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)))
      .read(routerProvider)
      .go(route);
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

/// Q56 đợt 8 (Lịch Google và luồng vào không gian làm việc: tạo, tham gia).
void main() {
  setUpAll(loadTestFonts);

  test(
    'Lịch Google và vai trò đổi theo ngôn ngữ; ngày và tham số đúng thứ tự',
    () {
      final vi = lookupAppLocalizations(const Locale('vi')),
          en = lookupAppLocalizations(const Locale('en')),
          ja = lookupAppLocalizations(const Locale('ja'));
      final d = DateTime(2026, 12, 7);
      expect(
        (
          GcalStrings(vi).dayLabel(d),
          GcalStrings(en).dayLabel(d),
          GcalStrings(ja).dayLabel(d),
        ),
        ('Thứ hai, 7/12', 'Monday, 7/12', '12/7（月曜日）'),
      );
      expect(
        (GcalStrings(en).connectedSince(d), GcalStrings(ja).connectedSince(d)),
        ('Connected since 7/12/2026 · read-only', '2026/12/7から接続 · 読み取り専用'),
      );
      expect(
        (
          GcalStrings(ja).selectedCount(2, 5),
          GcalStrings(en).steps.length,
          GcalStrings(ja).consequences.length,
        ),
        ('2/5件のカレンダーを表示中', 3, 4),
      );
      expect(
        (
          en.roleDescription(WorkspaceRole.viewer),
          ja.roleDescription(WorkspaceRole.viewer),
        ),
        ('Read-only.', '閲覧のみ。'),
      );
      expect(ja.roleAbilities(WorkspaceRole.editor).$1.length, 2);
      expect(
        (en.wsfMemberCount(1), en.wsfMemberCount(4), ja.wsfMemberCount(4)),
        ('1 member', '4 members', 'メンバー4人'),
      );
      expect(
        en.wsfNameTooLong(40, 3),
        'Name can be at most 40 characters, 3 over',
      );
    },
  );

  final cases = <(String, SessionState, String?)>[
    ('/workspace/create', _ready, 'ワークスペースを作成'),
    ('/workspace/create?state=limit', _ready, null),
    ('/join/valid', _ready, null),
    ('/join/commenter', _ready, null),
    ('/join/expired', _ready, 'リンクの有効期限が切れました'),
    ('/join/revoked', _ready, null),
    ('/join/invalid', _ready, null),
    ('/join/member', _ready, null),
    ('/join/wrong', _ready, null),
    ('/settings/gcal', _ready, null),
    ('/settings/gcal/disconnect', _ready, null),
    ('/calendar/google', _ready, null),
  ];
  for (final (route, session, text) in cases) {
    for (final lang in ['ja', 'en']) {
      testWidgets(
        '$lang ở $route: đúng chữ, không tràn ở 200% sáng/tối, không còn chữ Việt',
        (tester) async {
          await open(tester, route, session, lang);
          if (text != null && lang == 'ja') {
            expect(find.text(text), findsWidgets);
          }
          expect(tester.takeException(), isNull);
          await open(tester, route, session, lang, scale: 2, dark: true);
          expect(tester.takeException(), isNull);
          final texts = tester
              .widgetList<Text>(find.byType(Text))
              .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
              .join('\n');
          expect(
            RegExp(
              r'Lịch Google|Quay lại|Thử lại|Tạo không gian|lời mời|Chủ sở hữu|Người xem',
            ).hasMatch(texts),
            isFalse,
            reason: texts,
          );
        },
      );
    }
  }
}
