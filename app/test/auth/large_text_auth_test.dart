import 'dart:io';
import 'dart:ui' as ui;

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/auth/choose_page.dart';
import 'package:best_note/features/auth/delete/delete_info_page.dart';
import 'package:best_note/features/auth/legal_page.dart';
import 'package:best_note/features/auth/welcome_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q342: ở cỡ chữ 200% các màn legal, welcome, delete-info, choose không cắt chữ vì chiều cao cố định.
/// Phát hiện: đoạn chữ bị khung ép thấp hơn chiều cao chữ cần (`maxIntrinsicHeight` > chiều cao thật) là chữ bị cắt/tràn.
void main() {
  setUpAll(loadTestFonts);

  final pages = <String, Widget Function()>{
    'legal': () => const LegalPage(),
    'welcome': () => const WelcomePage(),
    'delete-info': () => const DeleteInfoPage(),
    'choose': () => const ChoosePage(),
  };

  List<String> clipped(WidgetTester tester) {
    final out = <String>[];
    void visit(RenderObject o) {
      if (o is RenderParagraph && o.attached && o.hasSize) {
        final need = o.getMaxIntrinsicHeight(o.size.width);
        if (need > o.size.height + 1) out.add('"${o.text.toPlainText().replaceAll('\n', ' ')}": cần ${need.toStringAsFixed(1)} có ${o.size.height.toStringAsFixed(1)}');
      }
      o.visitChildren(visit);
    }

    visit(tester.binding.renderViews.first);
    return out;
  }

  for (final entry in pages.entries) {
    for (final size in const [Size(402, 2600), Size(300, 2600)]) {
      for (final lang in ['vi', 'en', 'ja']) {
        for (final dark in [false, true]) {
          testWidgets('${entry.key}: 200%, ${size.width.round()} px, $lang, ${dark ? 'tối' : 'sáng'}: không cắt chữ', (tester) async {
            await tester.binding.setSurfaceSize(size);
            addTearDown(() => tester.binding.setSurfaceSize(null));
            final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => entry.value())]);
            addTearDown(router.dispose);
            await tester.pumpWidget(ProviderScope(
              child: MaterialApp.router(
                theme: buildTheme(dark ? Brightness.dark : Brightness.light),
                locale: Locale(lang),
                localizationsDelegates: AppLocalizations.localizationsDelegates,
                supportedLocales: AppLocalizations.supportedLocales,
                routerConfig: router,
                builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)), child: c!),
              ),
            ));
            await tester.pump(const Duration(seconds: 1));
            await tester.pump(const Duration(seconds: 1));
            expect(clipped(tester), isEmpty);
          });
        }
      }
    }
  }

  // Ảnh trước/sau cho docs/features/large-text-auth/screenshots (chỉ khi có SHOTS_DIR; SHOTS_PREFIX = before|after).
  final dir = Platform.environment['SHOTS_DIR'], prefix = Platform.environment['SHOTS_PREFIX'] ?? 'after';
  for (final name in ['legal', 'choose']) {
    for (final dark in [false, true]) {
      testWidgets('ảnh $name ${dark ? 'tối' : 'sáng'}', (tester) async {
        await tester.binding.setSurfaceSize(const Size(300, 640));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final router = GoRouter(routes: [GoRoute(path: '/', builder: (_, _) => pages[name]!())]);
        addTearDown(router.dispose);
        await tester.pumpWidget(ProviderScope(
          child: MaterialApp.router(
            theme: buildTheme(dark ? Brightness.dark : Brightness.light),
            locale: const Locale('vi'),
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: router,
            builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: const TextScaler.linear(2)), child: c!),
          ),
        ));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
        await tester.runAsync(() async {
          final bytes = (await (await boundary.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png))!;
          File('$dir/$name-200-$prefix-${dark ? 'dark' : 'light'}.png')
            ..createSync(recursive: true)
            ..writeAsBytesSync(bytes.buffer.asUint8List());
        });
      }, skip: dir == null);
    }
  }
}
