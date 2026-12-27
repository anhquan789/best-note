import 'dart:io';
import 'dart:ui' as ui;

import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/features/auth/choose_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q360: bản dùng thử (release, chưa nối Firebase, phiên cục bộ) không được báo xong việc không xảy ra. Bảng rà ở docs/features/trial-build-truth/README.md.
void main() {
  setUpAll(loadTestFonts);

  Future<void> show(WidgetTester tester, Widget page, {required String lang, required bool dark, required bool trial}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final overrides = [sharedPreferencesProvider.overrideWithValue(sp), releaseModeProvider.overrideWithValue(trial)];
    if (!trial) {
      final auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
      await auth.signUpWithEmail('lan@example.com', 'mat-khau-1');
      overrides.add(authRepositoryProvider.overrideWithValue(auth));
    }
    await tester.pumpWidget(ProviderScope(
      overrides: overrides,
      child: MaterialApp(
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: page,
      ),
    ));
    await tester.pump(const Duration(milliseconds: 700));
  }

  for (final lang in ['vi', 'en', 'ja']) {
    for (final dark in [false, true]) {
      final l = lookupAppLocalizations(Locale(lang));
      final tag = '$lang ${dark ? 'tối' : 'sáng'}';
      testWidgets('$tag, bản thử: màn "Bắt đầu thế nào?" không nói "đăng nhập thành công" và không hứa lời mời chạy được', (tester) async {
        await show(tester, const ChoosePage(), lang: lang, dark: dark, trial: true);
        expect(find.text(l.authChooseSignedIn), findsNothing);
        expect(find.text(l.authChooseSignedInTrial), findsOneWidget);
        expect(find.text(l.authChooseJoinHint), findsNothing);
        expect(find.text(l.authChooseJoinHintTrial), findsOneWidget);
      });
      testWidgets('$tag, bản thật: màn "Bắt đầu thế nào?" giữ nguyên', (tester) async {
        await show(tester, const ChoosePage(), lang: lang, dark: dark, trial: false);
        expect(find.text(l.authChooseSignedIn), findsOneWidget);
        expect(find.text(l.authChooseJoinHint), findsOneWidget);
        expect(find.text(l.authChooseSignedInTrial), findsNothing);
      });
    }
  }

  // Ảnh cho docs/features/trial-build-truth/screenshots (chỉ khi có SHOTS_DIR).
  final dir = Platform.environment['SHOTS_DIR'];
  for (final dark in [false, true]) {
    for (final trial in [true, false]) {
      final name = 'choose-${trial ? 'trial' : 'real'}-${dark ? 'dark' : 'light'}';
      testWidgets('ảnh $name', (tester) async {
        await show(tester, const ChoosePage(), lang: 'vi', dark: dark, trial: trial);
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
          File('$dir/$name.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes.buffer.asUint8List());
        });
      }, skip: dir == null);
    }
  }
}
