import 'dart:io';
import 'dart:ui' as ui;

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/features/auth/profile_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q231: ở cỡ chữ 200% màn Hồ sơ không cắt tên ngôn ngữ và không để chữ sát mép ô nhập vì chiều cao cố định.
void main() {
  setUpAll(loadTestFonts);

  Future<void> boot(WidgetTester tester, Size size, double scale, String lang, {bool dark = false}) async {
    await tester.binding.setSurfaceSize(size);
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final user = AuthUser(id: 'u1', name: 'Quân Phạm', email: 'quan@example.com', provider: AuthProviderKind.google);
    await tester.pumpWidget(ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(FakeAuthRepository(initial: user))],
      child: MaterialApp(
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
        home: const Scaffold(body: ProfilePage()),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    addTearDown(() async => tester.pumpWidget(const SizedBox()));
  }

  void within(WidgetTester tester, Finder inner, Finder outer, String what, {double pad = 0}) {
    final i = tester.getRect(inner.first), o = tester.getRect(outer.first);
    expect(i.top >= o.top + pad && i.bottom <= o.bottom - pad && i.left >= o.left && i.right <= o.right, isTrue, reason: '$what: $i không nằm gọn trong $o');
  }

  for (final size in const [Size(402, 874), Size(300, 700)]) {
    for (final lang in ['vi', 'en', 'ja']) {
      for (final dark in [false, true]) {
        testWidgets('200%, ${size.width.round()} px, $lang, ${dark ? 'tối' : 'sáng'}: đủ tên ngôn ngữ, ô nhập không cắt chữ', (tester) async {
          await boot(tester, size, 2, lang, dark: dark);
          for (final (code, name) in [('vi', 'Tiếng Việt'), ('en', 'English'), ('ja', '日本語')]) {
            final seg = find.byKey(Key('profile-lang-$code'));
            await tester.ensureVisible(seg);
            within(tester, find.descendant(of: seg, matching: find.text(name)), seg, 'tên ngôn ngữ $code');
          }
          final field = find.ancestor(of: find.byKey(const Key('profile-name')), matching: find.byType(Container)).first;
          await tester.ensureVisible(field);
          within(tester, find.byKey(const Key('profile-name')), field, 'ô tên', pad: 4);
          within(tester, find.descendant(of: find.byKey(const Key('profile-email')), matching: find.byType(Text)), find.byKey(const Key('profile-email')), 'ô email', pad: 4);
          within(tester, find.descendant(of: find.byKey(const Key('profile-tz')), matching: find.byType(Text)), find.byKey(const Key('profile-tz')), 'ô múi giờ', pad: 4);
          expect(tester.takeException(), isNull);
        });
      }
    }
  }

  testWidgets('100%: chiều cao các ô giữ nguyên', (tester) async {
    await boot(tester, const Size(402, 874), 1, 'vi');
    expect(tester.getSize(find.byKey(const Key('profile-email'))).height, 46);
    expect(tester.getSize(find.byKey(const Key('profile-tz'))).height, 46);
  });

  // Ảnh cho docs/features/large-text-profile/screenshots (chỉ khi có SHOTS_DIR).
  final dir = Platform.environment['SHOTS_DIR'];
  for (final dark in [false, true]) {
    testWidgets('ảnh 200% ${dark ? 'tối' : 'sáng'}', (tester) async {
      await boot(tester, const Size(402, 874), 2, 'vi', dark: dark);
      await Scrollable.ensureVisible(tester.element(find.byKey(const Key('profile-lang-vi'))), alignment: .3);
      await tester.pumpAndSettle();
      final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
      await tester.runAsync(() async {
        final bytes = (await (await boundary.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png))!;
        File('$dir/profile-200-${dark ? 'dark' : 'light'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes.buffer.asUint8List());
      });
    }, skip: dir == null);
  }
}
