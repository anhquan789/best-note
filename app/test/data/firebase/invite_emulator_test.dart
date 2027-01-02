@Tags(['emulator'])
library;

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_workspace_repository.dart';
import 'package:best_note/data/local/local_workspace_admin_repository.dart';
import 'package:best_note/data/local/local_workspace_store.dart';
import 'package:best_note/data/models/invite.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/share/share_links.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:best_note/data/workspace/cloud_invites.dart';
import 'package:best_note/data/workspace/cloud_workspace_repositories.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import '../../support/emulator_functions_gateway.dart';

/// Q188: hai người dùng với Cloud Functions và Rules thật: mời → xem → tham gia → không gian và ghi chú được kéo về; thu hồi thì như mã sai.
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final skip = functionsEmulatorSkipReason;
  final t0 = DateTime.utc(2026, 5, 1, 9);

  test('mời bằng mã rồi tham gia; mã đã thu hồi và mã sai cho cùng một kết quả', () async {
    final run = DateTime.now().microsecondsSinceEpoch;
    final o = 'io$run', b = 'ib$run';
    final dbs = <String, AppDatabase>{};
    AppDatabase dbOf(String uid) => dbs.putIfAbsent(uid, () {
          final d = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_$uid');
          addTearDown(d.close);
          return d;
        });
    Future<void> sync(String uid) async {
      final report = await WorkspaceSyncHub(base: dbOf(uid), store: EmulatorDocStore(asUid: uid), uid: uid, now: () => t0, jitter: () => 0.5).syncAll();
      expect(report.failed, isEmpty);
    }

    final owner = CloudWorkspaceAdminRepository(
      local: LocalWorkspaceAdminRepository(const LocalWorkspaceStore(null)),
      store: EmulatorDocStore(asUid: o),
      functions: EmulatorFunctionsGateway(uid: o, name: 'Lan'),
      uid: o,
      wipe: (_) async {},
      now: DateTime.now,
    );
    final wid = await owner.create('Nhóm mời');
    final view = AppDatabase.view(dbOf(o), wid);
    final doc = NoteDocument(id: 'n$run', title: 'Chào mừng', folderId: '', revision: 1, blocks: const []);
    await view.notes.insert(NoteRecord(doc: doc, updatedAt: t0, pinned: false, colorIndex: 0, icon: '', authorId: o, tagIds: const []));
    await OutboxRecorder(view, now: () => t0, newOpId: () => 'op$run').record(entity: 'note', entityId: doc.id, kind: OutboxKind.create, payload: documentPayload(doc), baseRevision: 0);
    await sync(o);

    final links = CloudShareLinkGateway(store: EmulatorDocStore(asUid: o), functions: EmulatorFunctionsGateway(uid: o), wid: wid, now: DateTime.now);
    final issued = await links.issue(kind: LinkKind.invite, targetId: 'workspace', role: WorkspaceRole.editor, ttl: const Duration(days: 7));
    expect((await links.list()).single.id, issued.record.id);

    CloudInviteRepository invitee(String uid) => CloudInviteRepository(local: FakeWorkspaceRepository(), functions: EmulatorFunctionsGateway(uid: uid), onJoined: () => sync(uid));
    final preview = await invitee(b).loadInvite(issued.token, signedIn: true);
    expect((preview.status, preview.workspaceName, preview.role), (InviteStatus.valid, 'Nhóm mời', WorkspaceRole.editor));
    await invitee(b).acceptInvite(issued.token);
    expect((await AppDatabase.view(dbOf(b), wid).notes.byId(doc.id))?.doc.title, 'Chào mừng');

    final revoked = await links.issue(kind: LinkKind.invite, targetId: 'workspace', role: WorkspaceRole.viewer, ttl: const Duration(days: 1));
    await links.revoke(revoked.record.id);
    for (final token in [revoked.token, '$wid.saihoantoan', 'khong-phai-ma']) {
      expect((await invitee('ic$run').loadInvite(token, signedIn: true)).status, InviteStatus.notFound);
    }
  }, skip: skip);
}
