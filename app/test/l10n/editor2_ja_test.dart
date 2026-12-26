import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/features/editor/editor_strings.dart';
import 'package:best_note/features/editor/event_note_strings.dart';
import 'package:best_note/features/editor/meeting_mode_strings.dart';
import 'package:best_note/features/editor/note_view_strings.dart';
import 'package:best_note/features/editor/presence_strings.dart';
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

/// Q56 đợt 10 (Trình soạn thảo, phần 2: chế độ họp, ghi chú thuộc sự kiện, khóa, tìm, gập, liên kết, đang xem, màn soạn).
void main() {
  setUpAll(loadTestFonts);

  test('chuỗi ghép đổi theo ngôn ngữ', () {
    final vi = lookupAppLocalizations(const Locale('vi')),
        en = lookupAppLocalizations(const Locale('en')),
        ja = lookupAppLocalizations(const Locale('ja'));
    expect(
      (
        MeetingModeStrings(vi).minutes(90),
        MeetingModeStrings(en).minutes(90),
        MeetingModeStrings(ja).minutes(120),
        MeetingModeStrings(en).minutes(60),
      ),
      ('90 phút', '90 min', '2時間', '1 hour'),
    );
    expect(
      (
        MeetingModeStrings(en).counts(1, 3),
        MeetingModeStrings(ja).counts(2, 1),
      ),
      ('1 decision · 3 tasks recorded', '決定事項2件 · タスク1件を記録'),
    );
    expect(
      (
        EventNoteStrings(en).attendees(0),
        EventNoteStrings(en).attendees(1),
        EventNoteStrings(ja).attendees(3),
      ),
      ('No one invited', '1 person invited', '3人を招待'),
    );
    expect(
      (
        NoteViewStrings(en).countLabel(0, 4),
        NoteViewStrings(ja).countLabel(1, 4),
        NoteViewStrings(en).sectionLabel('A', true),
        NoteViewStrings(ja).sectionLabel('A', false),
      ),
      ('Result 1 of 4', '4件中2件目', 'Collapse section A', 'セクション「A」を展開'),
    );
    expect(
      (
        EditorStrings(en).words(1),
        EditorStrings(en).words(5),
        EditorStrings(ja).commentsChip(0),
        EditorStrings(en).commentsChip(2),
      ),
      ('1 word', '5 words', 'コメント', 'Comments · 2'),
    );
    expect(PresenceStrings(ja).barMany(3), contains('+3'));
  });

  final routes = [
    '/notes/edit/n2',
    '/notes/edit/n2/find',
    '/notes/edit/n2/collapse',
    '/notes/edit/n2/links',
    '/notes/edit/n2/lock',
    '/notes/edit/n2/meeting',
    '/notes/edit/n2/toevent',
    '/notes/edit/n2/access',
    '/notes/presence/n2',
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
              r'Chế độ họp|Quay lại|Thử lại|Khóa ghi chú|Tìm trong|Liên kết|Đang xem|Mục lục|Ai xem và sửa|Ngoại tuyến',
            ).hasMatch(texts),
            isFalse,
            reason: texts,
          );
        },
      );
    }
  }
}
