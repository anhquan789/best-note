import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/export/import_limits.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/features/settings/export_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/db/db_helper.dart';
import '../settings_prefs/support.dart' show TestOffline, TestRole;
import '../support/test_fonts.dart';

/// Q352: thư viện lớn thì dựng gói ở isolate khác; đổi lựa chọn liên tiếp thì chỉ hiện kết quả của lựa chọn cuối.
void main() {
  setUpAll(loadTestFonts);

  for (final (name, notes, chars, offloaded) in [('ít ghi chú ngắn: làm tại chỗ', 3, 10, 0), ('nhiều ghi chú', 600, 10, 2), ('ít ghi chú rất dài', 3, 100 * 1024, 2)]) {
    test(name, () async {
      SharedPreferences.setMockInitialValues({});
      final db = memoryDb();
      for (var i = 0; i < notes; i++) {
        await db.notes.insert(note('n$i', blocks: [DocBlock(id: 'b$i', kind: DocBlockKind.paragraph, text: 'a' * chars)]));
      }
      var calls = 0;
      final c = ProviderContainer(overrides: [
        appDatabaseProvider.overrideWithValue(db),
        clockProvider.overrideWithValue(() => t0),
        sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
        exportOffloadProvider.overrideWithValue(<M, R>(R Function(M) job, M message) async {
          calls++;
          return job(message);
        }),
      ]);
      addTearDown(c.dispose);
      const include = ExportInclude();
      await (c.read(workspaceExportSizeProvider)(include, ExportFormat.both), c.read(workspaceImportLimitsProvider)(include, ExportFormat.both)).wait;
      await c.read(workspaceArchiveRunnerProvider)(include, ExportFormat.both);
      expect(calls, offloaded, reason: 'một lần cho ước tính và giới hạn, một lần cho tạo tệp');
    });
  }

  testWidgets('đổi lựa chọn liên tiếp: đang tính thì không hiện số cũ, kết quả cũ về muộn cũng bị bỏ', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final sizes = <Completer<int>>[];
    final limits = <Completer<List<ImportLimitIssue>>>[];
    await tester.pumpWidget(ProviderScope(
      overrides: [
        currentRoleProvider.overrideWith(() => TestRole(WorkspaceRole.owner)),
        offlineProvider.overrideWith(() => TestOffline(false)),
        workspaceExportSizeProvider.overrideWithValue((i, f) => (sizes..add(Completer<int>())).last.future),
        workspaceImportLimitsProvider.overrideWithValue((i, f) => (limits..add(Completer())).last.future),
      ],
      child: MaterialApp(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: const ExportPage()),
    ));
    String value() => tester.widget<Text>(find.byKey(const Key('export-estimate-value'))).data!;
    Future<void> tap(String key) async {
      await tester.tap(find.byKey(Key(key)));
      await tester.pump();
      await tester.pump();
    }

    sizes[0].complete(1024);
    limits[0].complete(const [ImportLimitIssue(ImportLimit.notes, 10001, 10000)]);
    await tester.pump();
    expect(value(), '~ 1,0 KB');
    expect(find.byKey(const Key('export-limits')), findsOneWidget);

    await tap('export-fmt-json');
    expect(value(), '…', reason: 'số của lựa chọn cũ không được đứng lại');
    expect(find.byKey(const Key('export-limits')), findsNothing);
    await tap('export-fmt-both');
    sizes[2].complete(3 * 1024);
    limits[2].complete(const []);
    await tester.pump();
    sizes[1].complete(2 * 1024);
    limits[1].complete(const [ImportLimitIssue(ImportLimit.notes, 10001, 10000)]);
    await tester.pump();
    expect(value(), '~ 3,0 KB');
    expect(find.byKey(const Key('export-limits')), findsNothing);
    await tester.pump(const Duration(seconds: 1)); // hẹn giờ của hiệu ứng bấm
  });
}
