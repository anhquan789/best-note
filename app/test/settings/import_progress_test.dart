import 'dart:async';
import 'dart:typed_data';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/import/note_importer.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/features/settings/export_page.dart';
import 'package:best_note/features/settings/import_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../settings_prefs/support.dart' show TestOffline, TestRole;
import '../support/test_fonts.dart';

/// Q330: nhập lâu thì thấy tiến độ và dừng được; màn xuất nói rõ thứ gì không nhập lại được.
final _vi = lookupAppLocalizations(const Locale('vi'));

/// Lượt nhập giả đứng ở 3/10 cho tới khi test cho chạy tiếp (việc dừng thật đã thử ở tầng dữ liệu).
class _Importer implements NoteImporter {
  final gate = Completer<void>();

  /// Mỗi bước hoàn tất thì báo thêm một mục (trên 1.000).
  List<Completer<void>> steps = const [];

  @override
  Future<int> newFolderCount(ImportPreview preview) async => 0;

  @override
  Future<ImportResult> run(ImportPreview preview, {Set<String> members = const {}, void Function(int done, int total)? onProgress, bool Function()? isCancelled}) async {
    onProgress?.call(3, 10);
    for (final step in steps) {
      await step.future;
      onProgress?.call(300 + steps.indexOf(step), 1000);
    }
    await gate.future;
    if (isCancelled?.call() ?? false) throw const ImportCancelled();
    return const ImportResult(noteIds: ['a'], createdTagIds: []);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError('${invocation.memberName}');
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Widget _app(Widget home) => MaterialApp(theme: buildTheme(Brightness.light), locale: const Locale('vi'), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: home);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);

  testWidgets('đang nhập thì thấy tiến độ, bấm Dừng thì báo chưa có gì được nhập và còn nhập lại được', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final importer = _Importer();
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(() => TestRole(WorkspaceRole.owner)),
      noteImporterProvider.overrideWithValue(importer),
      importPickerProvider.overrideWithValue(() async => (name: 'a.md', bytes: Uint8List.fromList('# A\n\nb\n'.codeUnits))),
    ]);
    addTearDown(c.dispose);
    c.listen(membersProvider, (_, _) {});
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: _app(const Scaffold(body: ImportPage()))));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('import-pick')));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('import-confirm')));
    await _settle(tester);
    expect(find.text(_vi.importProgress(3, 10)), findsOneWidget);
    await tester.tap(find.byKey(const Key('import-stop')));
    await tester.pump();
    importer.gate.complete();
    await _settle(tester);
    expect(find.text(_vi.importStopped), findsOneWidget);
    expect(find.text(_vi.importProgress(3, 10)), findsNothing);
    expect(find.byKey(const Key('import-confirm')), findsOneWidget, reason: 'bản xem trước còn đó để nhập lại');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('trình đọc màn hình chỉ nghe tiến độ theo từng phần mười, không phải từng mục', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final semantics = tester.ensureSemantics();
    final importer = _Importer()..steps = [for (var i = 0; i < 9; i++) Completer<void>()];
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(() => TestRole(WorkspaceRole.owner)),
      noteImporterProvider.overrideWithValue(importer),
      importPickerProvider.overrideWithValue(() async => (name: 'a.md', bytes: Uint8List.fromList('# A\n\nb\n'.codeUnits))),
    ]);
    addTearDown(c.dispose);
    c.listen(membersProvider, (_, _) {});
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: _app(const Scaffold(body: ImportPage()))));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('import-pick')));
    await _settle(tester);
    await tester.tap(find.byKey(const Key('import-confirm')));
    await _settle(tester);
    final heard = <String>{};
    for (final step in importer.steps) {
      step.complete();
      await _settle(tester);
      heard.add(tester.getSemantics(find.byKey(const Key('import-progress'))).label);
    }
    expect(heard, {_vi.importProgress(300, 1000)});
    importer.gate.complete();
    await _settle(tester);
    semantics.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  for (final (bytes, tooBig) in [(1000, false), (maxImportBytes + 1, true)]) {
    testWidgets('màn xuất nói rõ phần nào không nhập lại được (bản $bytes byte)', (tester) async {
      tester.view.physicalSize = const Size(402, 1600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(ProviderScope(
        overrides: [
          offlineProvider.overrideWith(() => TestOffline(false)),
          currentRoleProvider.overrideWith(() => TestRole(WorkspaceRole.owner)),
          releaseModeProvider.overrideWithValue(false),
          workspaceExportSizeProvider.overrideWithValue((ExportInclude i, ExportFormat f) async => bytes),
        ],
        child: _app(const ExportPage()),
      ));
      await _settle(tester);
      expect(find.text(_vi.settingsPrefsExportReimport), findsOneWidget);
      expect(find.text(_vi.settingsPrefsExportTooBig(maxImportBytes ~/ (1024 * 1024))), tooBig ? findsOneWidget : findsNothing);
    });
  }
}
