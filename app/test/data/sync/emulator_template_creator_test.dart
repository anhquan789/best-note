@Tags(['emulator'])
library;

import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import 'pull_engine_test.dart' show Device;

/// Q281: máy thứ hai thấy đúng uid của người tạo mẫu (Emulator, Rules thật).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('mẫu tạo bằng repository thật của app: hai máy đều thấy createdBy = uid', () async {
    final u = 'tpl${DateTime.now().microsecondsSinceEpoch}';
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentUserIdProvider.overrideWithValue(u),
      appDatabaseProvider.overrideWithValue(a.db),
      outboxRecorderProvider.overrideWithValue(a.rec),
    ]);
    addTearDown(c.dispose);
    final t = await c.read(templatesRepositoryProvider).create('Mẫu họp', const [TemplateBlock(TemplateBlockKind.paragraph, 'x')]);
    final r = await a.sync();
    expect((r.pushed, r.rejected, r.stoppedOffline), (1, 0, false), reason: '${r.error}');
    await b.pull.pull();
    for (final d in [a, b]) {
      expect((await d.db.templates.byId(t.id))!.createdBy, u, reason: d.name);
    }
  }, skip: emulatorSkipReason);
}
