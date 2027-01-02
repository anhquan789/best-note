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
import 'package:best_note/data/repositories/members_repository.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/share/share_links.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/data/sync/workspace_hub.dart';
import 'package:best_note/data/workspace/cloud_invites.dart';
import 'package:best_note/data/workspace/cloud_workspace_repositories.dart';
import 'package:best_note/data/workspace/leave_shared.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/emulator_doc_store.dart';
import '../../support/emulator_functions_gateway.dart';

/// Q191 (R3-DESIGN lát T1): hành trình đầu cuối của hai người dùng với Cloud Functions và Security Rules thật trên Emulator.
/// Tạo không gian → mời → tham gia → cùng sửa một ghi chú → đổi vai thành người xem (ghi bị từ chối, bản ở máy còn) → đuổi (máy kia gỡ dữ liệu nhóm,
/// giữ dữ liệu cá nhân) → chuyển quyền → hẹn xóa rồi hoàn tác → xóa tài khoản (rời mọi không gian chung).
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  final skip = functionsEmulatorSkipReason;
  final t0 = DateTime.utc(2026, 5, 1, 9);

  test('hành trình R3 của hai người dùng', () async {
    final run = DateTime.now().microsecondsSinceEpoch;
    final a = 'ja$run', b = 'jb$run'; // a: chủ; b: người được mời
    var seq = 0;
    final dbs = <String, AppDatabase>{};
    AppDatabase dbOf(String uid) => dbs.putIfAbsent(uid, () {
          final d = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_$uid');
          addTearDown(d.close);
          return d;
        });
    Future<WorkspaceSyncReport> sync(String uid) => WorkspaceSyncHub(base: dbOf(uid), store: EmulatorDocStore(asUid: uid), uid: uid, now: () => t0, jitter: () => 0.5).syncAll();
    CloudWorkspaceAdminRepository admin(String uid, {String? name}) => CloudWorkspaceAdminRepository(
          local: LocalWorkspaceAdminRepository(const LocalWorkspaceStore(null)),
          store: EmulatorDocStore(asUid: uid),
          functions: EmulatorFunctionsGateway(uid: uid, name: name),
          uid: uid,
          wipe: (_) async {},
          now: DateTime.now,
        );
    CloudMembersRepository members(String uid, String wid) => CloudMembersRepository(
          store: EmulatorDocStore(asUid: uid),
          functions: EmulatorFunctionsGateway(uid: uid),
          wid: wid,
          local: _NoMembers(),
        );
    Matcher adminError(WorkspaceAdminError e) => throwsA(isA<WorkspaceAdminException>().having((x) => x.error, 'error', e));
    AppDatabase view(String uid, String wid) => AppDatabase.view(dbOf(uid), wid);
    NoteRecord record(String uid, NoteDocument d) => NoteRecord(doc: d, updatedAt: t0, pinned: false, colorIndex: 0, icon: '', authorId: uid, tagIds: const []);
    Future<void> write(String uid, String wid, NoteDocument doc, OutboxKind kind, int base) async {
      final v = view(uid, wid);
      await v.notes.upsert(record(uid, doc));
      await OutboxRecorder(v, now: () => t0, newOpId: () => 'op${++seq}').record(entity: 'note', entityId: doc.id, kind: kind, payload: documentPayload(doc), baseRevision: base);
    }

    Future<List<String>> titles(String uid, String wid) async => [for (final n in await view(uid, wid).notes.listActive()) n.doc.title]..sort();
    NoteDocument note(String id, String title, int rev) => NoteDocument(id: id, title: title, folderId: '', revision: rev, blocks: const []);

    // 1. Tạo không gian chung; chủ ghi một ghi chú; mỗi người cũng có ghi chú cá nhân của mình.
    final wid = await admin(a, name: 'Lan').create('Nhóm hành trình');
    await write(a, 'p_$a', note('cn-a', 'Cá nhân của chủ', 1), OutboxKind.create, 0);
    await write(b, 'p_$b', note('cn-b', 'Cá nhân của khách', 1), OutboxKind.create, 0);
    await write(a, wid, note('n1', 'Ghi chú chung', 1), OutboxKind.create, 0);
    expect((await sync(a)).failed, isEmpty);

    // 2. Mời bằng mã rồi tham gia (người mời xem trước, tham gia, máy kéo ghi chú chung về).
    final links = CloudShareLinkGateway(store: EmulatorDocStore(asUid: a), functions: EmulatorFunctionsGateway(uid: a), wid: wid, now: DateTime.now);
    final issued = await links.issue(kind: LinkKind.invite, targetId: 'workspace', role: WorkspaceRole.editor, ttl: const Duration(days: 7));
    final invitee = CloudInviteRepository(local: FakeWorkspaceRepository(), functions: EmulatorFunctionsGateway(uid: b, name: 'Bình'), onJoined: () => sync(b));
    expect((await invitee.loadInvite(issued.token, signedIn: true)).status, InviteStatus.valid);
    await invitee.acceptInvite(issued.token);
    expect(await titles(b, wid), ['Ghi chú chung']);
    expect((await admin(b).loadAll()).map((w) => (w.id, w.role)), [(wid, WorkspaceRole.editor)]);

    // 3. Cùng sửa một ghi chú: người biên tập sửa tiêu đề, chủ kéo về thấy; chủ thêm ghi chú thứ hai, người kia thấy.
    await write(b, wid, note('n1', 'Ghi chú chung (Bình sửa)', 2), OutboxKind.update, 1);
    expect((await sync(b)).failed, isEmpty);
    expect((await view(b, wid).outbox.byStatus(OutboxStatus.rejected)), isEmpty);
    await sync(a);
    expect(await titles(a, wid), ['Ghi chú chung (Bình sửa)']);
    await write(a, wid, note('n2', 'Thêm của chủ', 1), OutboxKind.create, 0);
    await sync(a);
    await sync(b);
    expect(await titles(b, wid), ['Ghi chú chung (Bình sửa)', 'Thêm của chủ']);

    // 4. Đổi vai thành người xem: ghi bị Rules từ chối, bản ở máy còn giữ, người xem vẫn đọc được.
    await members(a, wid).setRole(b, expected: WorkspaceRole.editor, to: WorkspaceRole.viewer);
    await write(b, wid, note('n3', 'Người xem cố ghi', 1), OutboxKind.create, 0);
    await sync(b);
    expect((await view(b, wid).outbox.byStatus(OutboxStatus.rejected)).map((o) => o.entityId), ['n3']);
    expect((await titles(b, wid)), contains('Người xem cố ghi'), reason: 'bản ở máy còn giữ để người dùng quyết');
    expect(await EmulatorDocStore().get('workspaces/$wid/notes/n3'), isNull);
    expect((await admin(b).loadAll()).single.role, WorkspaceRole.viewer);

    // 5. Đuổi: máy người kia gỡ dữ liệu nhóm nhưng giữ dữ liệu cá nhân; máy chủ không bị ảnh hưởng.
    await members(a, wid).remove(b);
    final gone = await sync(b);
    expect(gone.purged, [wid]);
    expect(await titles(b, wid), isEmpty);
    expect(await titles(b, 'p_$b'), ['Cá nhân của khách']);
    expect(await admin(b).loadAll(), isEmpty);
    expect(await titles(a, wid), containsAll(['Ghi chú chung (Bình sửa)', 'Thêm của chủ']));
    expect(await titles(a, 'p_$a'), ['Cá nhân của chủ']);

    // 6. Mời lại, chuyển quyền chủ cho người kia; chủ cũ phải chuyển trước khi rời.
    final again = await links.issue(kind: LinkKind.invite, targetId: 'workspace', role: WorkspaceRole.admin, ttl: const Duration(days: 1));
    await invitee.acceptInvite(again.token);
    await expectLater(admin(a).leave(wid, wipeLocal: false), adminError(WorkspaceAdminError.ownerMustTransfer));
    await admin(a).transferOwnership(wid, b);
    expect((await admin(b).loadAll()).single.role, WorkspaceRole.owner);
    expect((await admin(a).loadAll()).single.role, WorkspaceRole.admin);

    // 7. Hẹn xóa (gõ sai tên thì bị từ chối), người không đủ quyền bị chặn, rồi hoàn tác trong hạn.
    await expectLater(admin(a).scheduleDelete(wid, typedName: 'Nhóm hành trình'), adminError(WorkspaceAdminError.forbidden));
    await expectLater(admin(b).scheduleDelete(wid, typedName: 'sai'), adminError(WorkspaceAdminError.nameMismatch));
    final plan = await admin(b).scheduleDelete(wid, typedName: 'Nhóm hành trình');
    expect((await admin(a).loadAll()).single.deletionUndoUntilUtc, plan.undoUntilUtc);
    await admin(b).undoDelete(wid);
    expect((await admin(a).loadAll()).single.deletionUndoUntilUtc, isNull);

    // 8. Xóa tài khoản: chủ mới còn làm chủ nên phải chuyển/hẹn xóa trước; chủ cũ (nay là quản trị) rời được mọi không gian chung.
    Future<void> deleteAccountStep(String uid) => leaveSharedWorkspaces(store: EmulatorDocStore(asUid: uid), functions: EmulatorFunctionsGateway(uid: uid), uid: uid);
    await expectLater(deleteAccountStep(b), adminError(WorkspaceAdminError.ownerMustTransfer), reason: 'còn làm chủ không gian chưa hẹn xóa');
    await deleteAccountStep(a);
    expect(await admin(a).loadAll(), isEmpty);
    expect((await members(b, wid).load()).map((m) => m.id), [b]);
  }, skip: skip);
}

class _NoMembers implements MembersRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => throw UnimplementedError();
}
