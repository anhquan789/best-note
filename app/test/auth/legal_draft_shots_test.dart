import 'dart:io';
import 'dart:ui' as ui;

import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/auth/legal_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Ảnh cho docs/features/legal-draft-wording/screenshots (chỉ khi có SHOTS_DIR), kèm kiểm: ghi chú bản nháp hiện đúng và không có mã nội bộ.
void main() {
  setUpAll(loadTestFonts);
  final dir = Platform.environment['SHOTS_DIR'];
  for (final lang in ['vi', 'en', 'ja']) {
    for (final dark in [false, true]) {
      final l = lookupAppLocalizations(Locale(lang));
      testWidgets('điều khoản $lang ${dark ? 'tối' : 'sáng'}: ghi chú bản nháp, không mã T701/T702', (tester) async {
        await tester.binding.setSurfaceSize(const Size(402, 874));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(ProviderScope(
          overrides: [appEnvProvider.overrideWithValue(AppEnv.prod)],
          child: MaterialApp(
            theme: buildTheme(dark ? Brightness.dark : Brightness.light),
            locale: Locale(lang),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            home: const LegalPage(),
          ),
        ));
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text(l.authLegalDraftNote), findsOneWidget);
        expect(find.textContaining('T701'), findsNothing);
        // Xóa tài khoản qua web chưa mở (Q366): điều khoản không được hứa.
        expect(l.authLegalP4Text, isNot(anyOf(contains('trang web'), contains('website'), contains('Webサイト'))));
        if (dir == null) return;
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 2);
          final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
          File('$dir/legal-$lang-${dark ? 'dark' : 'light'}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes.buffer.asUint8List());
        });
      });
    }
  }
}
