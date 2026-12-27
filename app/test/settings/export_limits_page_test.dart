import 'dart:io';
import 'dart:ui' as ui;

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_widgets.dart';
import 'package:best_note/data/export/import_limits.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/features/settings/export_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../settings_prefs/support.dart' show TestOffline, TestRole;
import '../support/test_fonts.dart';

/// Q345: màn xuất nói rõ phần nào sẽ không nhập lại được, và vẫn cho xuất.
/// Ảnh cho docs: `SHOTS_DIR=../docs/features/export-import-limits/screenshots flutter test test/settings/export_limits_page_test.dart`.
const _all = [
  ImportLimitIssue(ImportLimit.notes, 10001, 10000),
  ImportLimitIssue(ImportLimit.events, 20001, 20000),
  ImportLimitIssue(ImportLimit.tasks, 20002, 20000),
  ImportLimitIssue(ImportLimit.templates, 501, 500),
  ImportLimitIssue(ImportLimit.zipEntries, 25003, 25000),
  ImportLimitIssue(ImportLimit.hugeNotes, 2, 900),
];

Future<void> _open(WidgetTester tester, {required List<ImportLimitIssue> Function(ExportInclude) issues, String lang = 'vi', Brightness brightness = Brightness.light}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1500));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    overrides: [
      currentRoleProvider.overrideWith(() => TestRole(WorkspaceRole.owner)),
      offlineProvider.overrideWith(() => TestOffline(false)),
      workspaceExportSizeProvider.overrideWithValue((include, format) async => 1024),
      workspaceImportLimitsProvider.overrideWithValue((include, format) async => issues(include)),
    ],
    child: RepaintBoundary(
      child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildTheme(brightness), locale: Locale(lang), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: const ExportPage()),
    ),
  ));
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

final _box = find.byKey(const Key('export-limits'));

void main() {
  setUpAll(loadTestFonts);

  testWidgets('không vượt gì thì không có cảnh báo', (tester) async {
    await _open(tester, issues: (_) => const []);
    expect(_box, findsNothing);
  });

  for (final lang in ['vi', 'en', 'ja']) {
    testWidgets('mỗi phần vượt một dòng, nêu số đang có và mức; vẫn bấm xuất được ($lang)', (tester) async {
      await _open(tester, issues: (_) => _all, lang: lang);
      final l = lookupAppLocalizations(Locale(lang));
      for (final line in [
        l.exportLimitNotes(10001, 10000),
        l.exportLimitEvents(20001, 20000),
        l.exportLimitTasks(20002, 20000),
        l.exportLimitTemplates(501, 500),
        l.exportLimitFiles(25003, 25000),
        l.exportLimitHuge(2, 900),
        l.exportLimitKeep,
      ]) {
        expect(find.descendant(of: _box, matching: find.textContaining(line)), findsOneWidget, reason: line);
      }
      // Số nghìn có dấu phân cách theo ngôn ngữ: "10001" và "10000" viết liền rất khó phân biệt.
      final sep = lang == 'vi' ? '.' : ',';
      expect(l.exportLimitNotes(10001, 10000), allOf(contains('10${sep}001'), contains('10${sep}000')));
      expect(tester.takeException(), isNull);
      expect(tester.widget<PillButton>(find.byKey(const Key('export-create'))).onTap, isNotNull);
    });
  }

  testWidgets('đổi lựa chọn thì kiểm lại', (tester) async {
    await _open(tester, issues: (i) => i.events ? [_all[1]] : const []);
    expect(_box, findsOneWidget);
    await tester.tap(find.byKey(const Key('export-events-switch')));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(_box, findsNothing);
  });

  final dir = Platform.environment['SHOTS_DIR'];
  for (final dark in [false, true]) {
    final m = dark ? 'dark' : 'light';
    testWidgets('ảnh $m', (tester) async {
      await _open(tester, issues: (_) => [_all[0], _all[1], _all[5]], brightness: dark ? Brightness.dark : Brightness.light);
      final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
      await tester.runAsync(() async {
        final image = await boundary.toImage(pixelRatio: 2);
        final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
        File('$dir/export-limits-$m.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes.buffer.asUint8List());
      });
    }, skip: dir == null);
  }
}
