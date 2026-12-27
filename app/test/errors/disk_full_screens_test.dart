import 'dart:convert';
import 'dart:typed_data';

import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:best_note/features/settings/import_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/disk_full.dart';
import '../support/leave_harness.dart' show Owner;
import '../support/test_fonts.dart';

/// Q361: nhập bản sao lưu lúc máy hết chỗ thật: màn nói hết chỗ, không nhập nửa vời, dọn chỗ rồi bấm lại là được.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);

  testWidgets('nhập tệp: hết chỗ', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final l = lookupAppLocalizations(const Locale('vi'));
    final bytes = Uint8List.fromList(utf8.encode('# Ghi chú lớn\n\n${'chữ ' * 20000}'));
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(Owner.new),
      importPickerProvider.overrideWithValue(() async => (name: 'a.md', bytes: bytes)),
    ]);
    addTearDown(c.dispose);
    final db = c.read(appDatabaseProvider);
    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 40)));
        await tester.pump(const Duration(milliseconds: 200));
      }
    }

    Future<int> count() async => (await tester.runAsync(() async => (await db.notes.listActive()).length))!;
    expect(await count(), 0);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: const Scaffold(body: ImportPage()))));
    await tester.tap(find.byKey(const Key('import-pick')));
    await settle();
    await tester.runAsync(() => fillDisk(db));
    await tester.tap(find.byKey(const Key('import-confirm')));
    await settle();
    expect(find.text(l.dbFailFull), findsOneWidget);
    expect(await count(), 0);
    await tester.runAsync(() => freeDisk(db));
    await tester.tap(find.byKey(const Key('import-confirm')));
    await settle();
    expect(await count(), 1);
  });
}
