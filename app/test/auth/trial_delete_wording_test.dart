import 'dart:io';
import 'dart:ui' as ui;

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/features/auth/delete/delete_confirm_page.dart';
import 'package:best_note/features/auth/delete/delete_done_page.dart';
import 'package:best_note/features/auth/delete/delete_info_page.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q355: bản dùng thử (chưa nối Firebase) không có tài khoản nào bị xóa nên không được nói "đã xóa tài khoản"; bản thật giữ nguyên.
void main() {
  setUpAll(loadTestFonts);

  Future<void> show(WidgetTester tester, Widget page, {required String lang, required bool dark, required bool real}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    final overrides = [sharedPreferencesProvider.overrideWithValue(sp)];
    if (real) {
      final auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
      await auth.signUpWithEmail('lan@example.com', 'mat-khau-1');
      overrides.addAll([authRepositoryProvider.overrideWithValue(auth), docStoreProvider.overrideWithValue(InMemoryDocStore())]);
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
      testWidgets('$tag, bản thử: màn xong nói đúng (chỉ đăng xuất), không nói "đã xóa tài khoản"', (tester) async {
        await show(tester, const DeleteDonePage(), lang: lang, dark: dark, real: false);
        expect(find.text(l.authDelDoneTitle), findsNothing);
        expect(find.text(l.authDelDoneTitleTrial), findsOneWidget);
        expect(find.text(l.authDelDoneNote), findsNothing, reason: 'không hứa "đăng ký lại là tài khoản mới" khi chưa xóa gì');
        expect(find.text(l.authDelDone1), findsOneWidget);
      });
      testWidgets('$tag, bản thật: màn xong giữ nguyên', (tester) async {
        await show(tester, const DeleteDonePage(cloud: true), lang: lang, dark: dark, real: true);
        expect(find.text(l.authDelDoneTitle), findsOneWidget);
        expect(find.text(l.authDelDoneNote), findsOneWidget);
        expect(find.text(l.authDelDoneTitleTrial), findsNothing);
      });
      testWidgets('$tag, bản thử: màn "Trước khi xóa" và màn xác nhận có dòng nói rõ chưa xóa gì thật', (tester) async {
        await show(tester, const DeleteInfoPage(), lang: lang, dark: dark, real: false);
        expect(find.byKey(const Key('del-trial-banner')), findsOneWidget);
        expect(find.text(l.authDelTrialBefore), findsOneWidget, reason: 'chưa bấm gì thì nói điều SẼ xảy ra');
        expect(find.text(l.authDelDone1), findsNothing);
        await show(tester, const DeleteConfirmPage(), lang: lang, dark: dark, real: false);
        expect(find.byKey(const Key('del-trial-banner')), findsOneWidget);
        expect(find.text(l.authDelTrialBefore), findsOneWidget, reason: 'chưa bấm gì thì nói điều SẼ xảy ra');
        expect(find.text(l.authDelDone1), findsNothing);
      });
      testWidgets('$tag, bản thật: không có dòng bản thử', (tester) async {
        await show(tester, const DeleteInfoPage(), lang: lang, dark: dark, real: true);
        expect(find.byKey(const Key('del-trial-banner')), findsNothing);
        await show(tester, const DeleteConfirmPage(), lang: lang, dark: dark, real: true);
        expect(find.byKey(const Key('del-trial-banner')), findsNothing);
      });
    }
  }

  // Ảnh cho docs/features/trial-delete-wording/screenshots (chỉ khi có SHOTS_DIR).
  final dir = Platform.environment['SHOTS_DIR'];
  for (final dark in [false, true]) {
    final m = dark ? 'dark' : 'light';
    for (final (name, page, real) in [('done-trial', const DeleteDonePage(), false), ('done-real', const DeleteDonePage(cloud: true), true), ('info-trial', const DeleteInfoPage(), false)]) {
      testWidgets('ảnh $name $m', (tester) async {
        await show(tester, page, lang: 'vi', dark: dark, real: real);
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
          File('$dir/$name-$m.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes.buffer.asUint8List());
        });
      }, skip: dir == null);
    }
  }
}
