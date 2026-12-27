import 'dart:io';
import 'dart:ui' as ui;

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/export/import_limits.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/features/settings/export_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../settings_prefs/support.dart' show TestOffline, TestRole;
import '../support/test_fonts.dart';

/// Q359: cảnh báo trần sau giải nén. Ảnh cho docs (chỉ ghi khi có SHOTS_DIR):
/// `SHOTS_DIR=../docs/features/compressed-backup/screenshots flutter test test/settings/compressed_backup_shots_test.dart`.
void main() {
  setUpAll(loadTestFonts);
  final dir = Platform.environment['SHOTS_DIR'];

  for (final dark in [false, true]) {
    final m = dark ? 'dark' : 'light';
    testWidgets('cảnh báo phần giải nén vượt trần ($m)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 1400));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(
        overrides: [
          currentRoleProvider.overrideWith(() => TestRole(WorkspaceRole.owner)),
          offlineProvider.overrideWith(() => TestOffline(false)),
          workspaceExportSizeProvider.overrideWithValue((include, format) async => 18 * 1024 * 1024),
          workspaceImportLimitsProvider.overrideWithValue((include, format) async => const [ImportLimitIssue(ImportLimit.unzipped, 112, 100)]),
        ],
        child: RepaintBoundary(
          child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildTheme(dark ? Brightness.dark : Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: const ExportPage()),
        ),
      ));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      expect(find.textContaining(lookupAppLocalizations(const Locale('vi')).exportLimitUnzipped(112, 100)), findsOneWidget);
      if (dir == null) return;
      final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File('$dir/compressed-backup-$m.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes.buffer.asUint8List());
      });
    });
  }
}
