import 'package:best_note/core/state/app_state.dart' show clockProvider;
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/workspace_notice_host.dart';
import 'package:best_note/data/providers/workspace_guard_providers.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

/// Q189 phần 2a: ảnh thông báo "bạn không còn ở không gian vừa mở" (sáng/tối) cho tài liệu tính năng.
void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });
  for (final dark in [false, true]) {
    testWidgets('thông báo mất không gian (${dark ? 'tối' : 'sáng'})', (tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final c = ProviderContainer(overrides: [clockProvider.overrideWithValue(() => DateTime(2026, 12, 30, 10))]);
      addTearDown(c.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildTheme(dark ? Brightness.dark : Brightness.light),
          locale: const Locale('vi'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (context, child) => WorkspaceNoticeHost(child: child!),
          home: const Scaffold(body: Center(child: Text('Không gian cá nhân'))),
        ),
      ));
      c.read(workspaceNoticeProvider.notifier).set('Studio Hoa Mai');
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/workspace_lost_notice_${dark ? 'dark' : 'light'}.png'));
    });
  }
}
