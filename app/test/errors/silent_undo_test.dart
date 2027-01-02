import 'dart:async';
import 'dart:io';

import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/fake/fake_note_actions_repository.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/migration/local_data_migrator.dart';
import 'package:best_note/data/migration/local_migration_store.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/local_migration_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/repositories/note_actions_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/features/notes/pinned_page.dart';
import 'package:best_note/features/settings/local_data_page.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/leave_harness.dart';
import '../support/test_fonts.dart';

/// Q356: hoàn tác hỏng mà trước đây không nói gì.
class _Ledger extends InMemoryLocalMigrationStore {
  Object? broken;
  Completer<void>? gate;
  @override
  Future<List<String>> readLedger() async {
    await gate?.future;
    if (broken case final e?) throw e;
    return super.readLedger();
  }
}

class _Actions extends FakeNoteActionsRepository {
  _Actions(super.store);
  var broken = false;
  @override
  Future<void> pin(String id) async {
    if (broken) throw const NoteActionException(NoteActionError.pinLimit);
    return super.pin(id);
  }
}

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);

  testWidgets('trang ghim: Hoàn tác bỏ ghim mà đã đủ chỗ ghim thì nói rõ', (tester) async {
    final store = FakeNotesStore();
    final repo = _Actions(store);
    await openPage(tester, (_) => const PinnedPage(), [fakeNotesStoreProvider.overrideWithValue(store), noteActionsRepositoryProvider.overrideWithValue(repo)]);
    await press(tester, find.bySemanticsLabel(RegExp('^Bỏ ghim ')).first);
    repo.broken = true;
    await press(tester, find.widgetWithText(SnackBarAction, vi.noteActUndo));
    expect(tester.takeException(), isNull);
    expect(find.text(vi.noteActToastPinLimit), findsOneWidget);
  });

  Future<(_Ledger, Future<void> Function())> openLocalData(WidgetTester tester) async {
    final t0 = DateTime.utc(2026, 5, 1, 9);
    final source = AppDatabase(NativeDatabase.memory());
    final target = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(source.close);
    addTearDown(target.close);
    final ledger = _Ledger();
    var op = 0;
    final migrator = LocalDataMigrator(source: source, target: target, uid: 'u1', outbox: OutboxRecorder(target, now: () => t0, newOpId: () => 'op${++op}'), isLocked: (_) => false, store: ledger, batchSize: 10, pauseWhen: () async => false, now: () => t0);
    await tester.runAsync(() async {
      await source.notes.insert(NoteRecord(doc: const NoteDocument(id: 'n1', title: 'T', folderId: '', revision: 3, blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'x')]), updatedAt: t0, pinned: false, colorIndex: 0, icon: '', authorId: 'local', tagIds: const []));
      await migrator.run();
    });
    SharedPreferences.setMockInitialValues({});
    final sp = (await tester.runAsync(SharedPreferences.getInstance))!;
    await openPage(tester, (_) => const LocalDataPage(), [sharedPreferencesProvider.overrideWithValue(sp), localMigratorProvider.overrideWith((ref) async => migrator)]);
    Future<void> settle() async {
      for (var i = 0; i < 15; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    await settle();
    return (ledger, settle);
  }

  for (final (error, text) in [(StateError('hỏng'), vi.dbWriteFailed), (Exception('SqliteException(13): database or disk is full'), vi.dbFailFull), (const FileSystemException('ghi', 'x', OSError('No space left on device', 28)), vi.dbFailFull)]) {
    testWidgets('dữ liệu trên máy: hoàn tác hỏng ($error) thì nói đúng lý do, nút hoàn tác vẫn còn', (tester) async {
      final (ledger, settle) = await openLocalData(tester);
      await press(tester, find.byKey(const Key('local-data-undo')));
      ledger.broken = error;
      await press(tester, find.byKey(const Key('local-data-undo-confirm')));
      await settle();
      expect(tester.takeException(), isNull);
      expect(find.text(text), findsOneWidget);
      expect(find.byKey(const Key('local-data-undo')), findsOneWidget);
    });
  }

  testWidgets('dữ liệu trên máy: đang hoàn tác thì bấm lại không mở thêm lượt nữa', (tester) async {
    final (ledger, settle) = await openLocalData(tester);
    await press(tester, find.byKey(const Key('local-data-undo')));
    final gate = ledger.gate = Completer<void>();
    await press(tester, find.byKey(const Key('local-data-undo-confirm')));
    await press(tester, find.byKey(const Key('local-data-undo')));
    expect(find.byKey(const Key('local-data-undo-confirm')), findsNothing);
    gate.complete();
    await settle();
    expect(find.byKey(const Key('local-data-undo-result')), findsOneWidget);
  });
}
