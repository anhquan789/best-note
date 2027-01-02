import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/auth/legal_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

Future<void> open(WidgetTester tester, AppEnv env) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    overrides: [appEnvProvider.overrideWithValue(env)],
    child: MaterialApp(theme: buildTheme(Brightness.light), home: const LegalPage(initialTab: 'support')),
  ));
  await tester.pump(const Duration(milliseconds: 500));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('dev/staging: trang Hỗ trợ hiện email thử của flavor và nút gửi email', (tester) async {
    for (final env in [AppEnv.dev, AppEnv.staging]) {
      await open(tester, env);
      expect(find.text(env.supportEmail!), findsOneWidget, reason: env.flavor.name);
      expect(find.text('Sao chép email'), findsOneWidget);
    }
  });

  testWidgets('prod chưa có email thật: không hiện địa chỉ giữ chỗ, không có nút gửi email; vẫn sao chép được phiên bản', (tester) async {
    await open(tester, AppEnv.prod);
    expect(find.textContaining('teamnotes.example'), findsNothing);
    expect(find.text('Sao chép email'), findsNothing);
    expect(find.textContaining('Sao chép phiên bản'), findsOneWidget);
  });

  testWidgets('prod chưa có email thật: không bảo người dùng gửi email (Q372)', (tester) async {
    await open(tester, AppEnv.prod);
    final l = lookupAppLocalizations(const Locale('vi'));
    expect(find.text(l.authLegalS1Text), findsNothing);
    expect(find.text(l.authLegalS1TextNoEmail), findsOneWidget);
    await open(tester, AppEnv.dev);
    expect(find.text(l.authLegalS1Text), findsOneWidget);
  });
}
