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

/// Q56 (nghiệm thu): đổi ngôn ngữ ở Cài đặt đổi chữ ở mọi tab chính ngay lập tức, không cần mở lại app.
void main() {
  setUpAll(loadTestFonts);

  final tabs = {
    '/notes': ('Ghi chú', 'ノート', 'Notes'),
    '/calendar': ('Lịch', 'カレンダー', 'Calendar'),
    '/settings': ('Cài đặt', '設定', 'Settings'),
    '/notifications': ('Thông báo', '通知', 'Notifications'),
  };
  for (final e in tabs.entries) {
    testWidgets('${e.key}: vi → ja → en đổi chữ ngay', (tester) async {
      await open(tester, e.key, _ready, 'vi');
      expect(find.text(e.value.$1), findsWidgets);
      final c = ProviderScope.containerOf(
        tester.element(find.byType(BestNoteApp)),
      );
      c.read(languageChoiceProvider.notifier).set(LanguageChoice.ja);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(e.value.$2), findsWidgets);
      expect(find.text(e.value.$1), findsNothing);
      c.read(languageChoiceProvider.notifier).set(LanguageChoice.en);
      await tester.pump(const Duration(milliseconds: 400));
      expect(find.text(e.value.$3), findsWidgets);
      expect(find.text(e.value.$2), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }
}
