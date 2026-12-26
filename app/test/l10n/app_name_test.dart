import 'dart:io';

import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/notif_permission_flow.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q222: tên app lấy từ một chỗ ([AppEnv.appName]) rồi truyền vào chữ; không viết cứng.
void main() {
  const names = ['Team Calendar Notes', 'Team Notes', 'TeamNotes', 'Ghi chú Team', 'チームノート', 'Best Note'];

  test('ARB không viết cứng tên app', () {
    final found = <String>[];
    for (final f in ['vi', 'en', 'ja']) {
      final lines = File('lib/l10n/app_$f.arb').readAsLinesSync();
      for (final l in lines) {
        if (names.any(l.contains)) found.add('$f: ${l.trim()}');
      }
    }
    expect(found, isEmpty);
  });

  test('mã Dart không viết cứng tên app ngoài app_env.dart và tệp sinh từ ARB', () {
    final found = [
      for (final f in Directory('lib').listSync(recursive: true).whereType<File>())
        if (f.path.endsWith('.dart') && !f.path.endsWith('app_env.dart') && !f.uri.pathSegments.last.startsWith('app_localizations'))
          for (final l in f.readAsLinesSync())
            if (!l.trimLeft().startsWith('//') && names.any((n) => l.contains("'$n") || l.contains('"$n'))) '${f.path}: ${l.trim()}',
    ];
    expect(found, isEmpty);
  });

  for (final env in [AppEnv.dev, AppEnv.staging, AppEnv.prod]) {
    for (final lang in ['vi', 'en', 'ja']) {
      testWidgets('bước mở Cài đặt hiện đúng tên ${env.appName} ($lang)', (tester) async {
        await tester.binding.setSurfaceSize(const Size(402, 874));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(ProviderScope(
          overrides: [appEnvProvider.overrideWithValue(env)],
          child: MaterialApp(theme: buildTheme(Brightness.light), locale: Locale(lang), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: const NotifDeniedPage()),
        ));
        await tester.pumpAndSettle();
        expect(find.textContaining('${env.appName} ›'), findsOneWidget);
      });
    }
  }
}
