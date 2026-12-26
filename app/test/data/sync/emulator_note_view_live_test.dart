@Tags(['emulator'])
library;

import 'dart:async';

import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/note_view_providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device;

/// Q285: máy B đang mở ghi chú, máy A sửa; kéo về xong thì bản đang mở đổi theo (Emulator, Rules thật).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('bản đang xem ở máy B đổi theo sau khi kéo về', () async {
    final u = 'live${DateTime.now().microsecondsSinceEpoch}';
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final note = await a.create('Chung', text: 'bản đầu');
    await a.sync();
    await b.pull.pull();
    final c = ProviderContainer(overrides: [useLocalDataProvider.overrideWithValue(true), appDatabaseProvider.overrideWithValue(b.db)]);
    addTearDown(c.dispose);
    final seen = <String>[];
    c.listen(noteViewDocProvider(note.id), (_, n) {
      if (n.hasValue) seen.add(n.value!.blocks.single.text);
    }, fireImmediately: true);
    await c.read(noteViewDocProvider(note.id).future);
    final cur = (await a.db.notes.byId(note.id))!.doc;
    await a.notes.save(cur.copyWith(blocks: [cur.blocks.single.copyWith(text: 'bản sửa ở máy A')]));
    await a.sync();
    await b.pull.pull();
    c.read(localWriteTickProvider.notifier).bump();
    await Future<void>.delayed(const Duration(milliseconds: 100));
    expect(seen.last, 'bản sửa ở máy A');
  }, skip: emulatorSkipReason);
}
