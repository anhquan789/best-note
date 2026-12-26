import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/features/editor/note_checkdue_strings.dart';
import 'package:best_note/features/editor/note_format_strings.dart';
import 'package:best_note/features/editor/note_versions_strings.dart';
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

/// Q56 đợt 9 (Trình soạn thảo, phần 1: lịch sử phiên bản, kiểu chữ/bảng, checklist có hạn, xuất).
void main() {
  setUpAll(loadTestFonts);

  test('chuỗi ghép đổi theo ngôn ngữ', () {
    final vi = lookupAppLocalizations(const Locale('vi')),
        en = lookupAppLocalizations(const Locale('en')),
        ja = lookupAppLocalizations(const Locale('ja'));
    String sum(AppLocalizations l) =>
        NoteVersionsStrings(l)
            .summary(added: 2, removed: 1, changed: 0, title: true);
    expect(
      (sum(vi), sum(en), sum(ja)),
      (
        'đổi tiêu đề, thêm 2, xóa 1',
        'title changed, 2 added, 1 removed',
        'タイトルを変更、2件追加、1件削除',
      ),
    );
    expect(
      NoteVersionsStrings(ja)
          .rowLabel(when: 'a', author: 'b', current: true, summary: 'c'),
      '現在のバージョン、a、b、c',
    );
    expect(
      (
        NoteFormatStrings(en).tableLabel(3, 4),
        NoteFormatStrings(ja).cellLabel(2, 5),
        NoteFormatStrings(en).highlightLabel(2),
      ),
      ('Table with 3 rows and 4 columns', '2行目、5列目', 'Highlight Green'),
    );
    expect(
      (
        NoteCheckDueStrings(en).remindLabel(0),
        NoteCheckDueStrings(en).remindLabel(60),
        NoteCheckDueStrings(ja).remindLabel(15),
        NoteCheckDueStrings(en).total(1),
        NoteCheckDueStrings(en).total(3),
      ),
      (
        'remind at the due time',
        'remind 1 hour before',
        '15分前にリマインド',
        '1 task',
        '3 tasks',
      ),
    );
    expect(
      NoteCheckDueStrings(en)
          .rowLabel(title: 't', due: 'd', state: 's', remind: 'r'),
      't, due d, s, r',
    );
  });

  final routes = [
    '/notes/edit/n1/versions',
    '/notes/edit/n1/versions/n1-v2',
    '/notes/edit/n1/versions/n1-v2/restore',
    '/notes/edit/n1/versions/compare',
    '/notes/edit/n1/versions/scrub',
    '/notes/edit/n1/export',
    '/notes/edit/n1/checkdue',
  ];
  for (final route in routes) {
    for (final lang in ['ja', 'en']) {
      testWidgets(
        '$lang ở $route: không tràn ở 200% sáng/tối, không còn chữ Việt của màn',
        (tester) async {
          await open(tester, route, _ready, lang);
          expect(tester.takeException(), isNull);
          await open(tester, route, _ready, lang, scale: 2, dark: true);
          expect(tester.takeException(), isNull);
          final texts = tester
              .widgetList<Text>(find.byType(Text))
              .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
              .join('\n');
          expect(
            RegExp(
              r'Lịch sử|Quay lại|Thử lại|Phiên bản|Khôi phục|Xuất|Việc có hạn|So sánh',
            ).hasMatch(texts),
            isFalse,
            reason: texts,
          );
        },
      );
    }
  }
}
