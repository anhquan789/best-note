@Tags(['emulator'])
library;

import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_templates_repository.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import '../db/db_helper.dart';
import 'pull_engine_test.dart' show Device;

/// Q380, Rules thật: ghi một phần của thư mục và mẫu được chấp nhận, và sửa thư mục đã xóa không làm nó sống lại.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  test('sửa một phần thư mục, mẫu qua Rules thật; thư mục đã xóa vẫn xóa', () async {
    final u = 'part${DateTime.now().microsecondsSinceEpoch}';
    final store = EmulatorDocStore(asUid: u);
    await FirestoreRemoteGateway(store: store, uid: u).ensurePersonalWorkspace('Nhà');
    final a = Device('A', store, uid: u), b = Device('B', store, uid: u);
    var seq = 0;
    String id() => '$u-${seq++}';
    DriftFoldersRepository folders(Device d) => DriftFoldersRepository(d.db, now: () => t0, actorId: () => u, newId: id, outbox: OutboxRecorder(d.db, now: () => t0, newOpId: id));
    DriftTemplatesRepository templates(Device d) => DriftTemplatesRepository(d.db, newId: id, outbox: OutboxRecorder(d.db, now: () => t0, newOpId: id));

    Future<void> send(Device d) async {
      final r = await d.sync();
      expect((r.conflicts, r.rejected), (0, 0), reason: '${r.error}');
      expect((await d.db.outbox.counts()).pending, 0, reason: '${r.error}');
    }

    final folder = (await folders(a).create('Việc', 1)).id;
    final template = (await templates(a).create('Họp tuần', const [])).id;
    await send(a);
    await b.pull.pull();

    await folders(a).update(folder, name: 'Việc', colorIndex: 4);
    await send(a);
    await folders(b).update(folder, name: 'Họp', colorIndex: 1);
    final t = (await b.db.templates.all()).firstWhere((x) => x.id == template);
    await templates(b).restyle(template, description: 'Mới', icon: t.icon, colorIndex: t.colorIndex);
    await send(b);
    final doc = (await store.get('workspaces/p_$u/folders/$folder'))!;
    expect([doc['name'], doc['colorIndex'], doc['purged']], ['Họp', 4, false]);
    expect((await store.get('workspaces/p_$u/templates/$template'))!['description'], 'Mới');

    await a.pull.pull();
    await folders(a).delete(folder, notesToTrash: false);
    await send(a);
    await folders(b).update(folder, name: 'Họp', colorIndex: 6);
    await send(b);
    expect((await store.get('workspaces/p_$u/folders/$folder'))!['purged'], true);
    await b.pull.pull();
    expect(await b.db.folders.all(), isEmpty);
  }, skip: emulatorSkipReason);
}
