import 'dart:convert';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_folders_repository.dart';
import 'package:best_note/data/drift/drift_members_repository.dart';
import 'package:best_note/data/drift/drift_note_documents_repository.dart';
import 'package:best_note/data/drift/drift_trash_repository.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/repositories/members_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';

class _BrokenRecorder extends OutboxRecorder {
  _BrokenRecorder(super.db) : super(now: () => t0, newOpId: () => 'x');
  @override
  Future<void> record({required String entity, required String entityId, required OutboxKind kind, required Map<String, Object?> payload, required int baseRevision, Map<String, Object?>? baseDoc}) async =>
      throw StateError('không xếp hàng được');
}

void main() {
  final now = DateTime.utc(2026, 11, 20, 8);
  var seq = 0;
  late AppDatabase db;
  late OutboxRecorder rec;
  setUp(() {
    seq = 0;
    db = memoryDb();
    rec = OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${seq++}', localOnly: const {});
  });

  Future<List<OutboxOp>> pending() => db.outbox.byStatus(OutboxStatus.pending);
  Map<String, Object?> body(OutboxOp o) => jsonDecode(o.payload) as Map<String, Object?>;
  Future<int> rev(String id) async => (await db.notes.byId(id))!.doc.revision;

  DriftTrashRepository trash({OutboxRecorder? outbox}) => DriftTrashRepository(db, now: () => now, actorId: () => 'u9', outbox: outbox ?? rec);

  group('Thùng rác', () {
    Future<void> trashed(String id, {int revision = 3}) async {
      await db.notes.insert(note(id, revision: revision));
      await db.notes.softDelete(id, by: 'u1', at: t0);
    }

    test('khôi phục: ghi chú ra khỏi thùng rác, revision +1 (khớp máy chủ), xếp update với revision cũ làm cơ sở', () async {
      await trashed('n1', revision: 3);
      await trash().restore('n1');
      expect((await db.notes.byId('n1'))!.deletedAt, isNull);
      expect(await rev('n1'), 4);
      final o = (await pending()).single;
      expect((o.entity, o.entityId, o.kind, o.baseRevision), ('note', 'n1', OutboxKind.update, 3));
      expect(body(o), {'deletedAt': null});
    });

    test('hoàn tác khôi phục: vào lại thùng rác lúc `now` bởi người đang dùng, revision +1, payload có thời điểm và người xóa', () async {
      await db.notes.insert(note('n1', revision: 4));
      await trash().undoRestore('n1');
      final n = (await db.notes.byId('n1'))!;
      expect((n.deletedAt, n.deletedBy), (now, 'u9'));
      expect(n.doc.revision, 5);
      final o = (await pending()).single;
      expect((o.kind, o.baseRevision), (OutboxKind.update, 4));
      expect(body(o), {'deletedAt': '2026-11-20T08:00:00.000Z', 'deletedBy': 'u9'});
    });

    test('xóa vĩnh viễn: xếp delete với revision hiện có làm cơ sở', () async {
      await trashed('n1', revision: 6);
      await trash().purge('n1');
      expect(await db.notes.byId('n1'), isNull);
      final o = (await pending()).single;
      expect((o.entity, o.kind, o.baseRevision), ('note', OutboxKind.delete, 6));
    });

    test('khôi phục / xóa vĩnh viễn ghi chú không ở thùng rác hoặc không tồn tại: không đổi gì, không tăng revision, không xếp hàng', () async {
      await db.notes.insert(note('n1', revision: 2));
      final r = trash();
      await r.restore('n1');
      await r.purge('n1');
      await r.restore('khong-co');
      await r.purge('khong-co');
      expect(await rev('n1'), 2);
      expect((await db.outbox.counts()).total, 0);
    });

    test('hoàn tác khôi phục ghi chú đang ở thùng rác (bấm hai lần): không đổi, không xếp thêm', () async {
      await trashed('n1', revision: 3);
      await trash().undoRestore('n1');
      expect(await rev('n1'), 3);
      expect((await db.outbox.counts()).total, 0);
    });

    test('xếp hàng lỗi thì khôi phục cũng không xảy ra (cùng một giao dịch)', () async {
      await trashed('n1', revision: 3);
      await expectLater(trash(outbox: _BrokenRecorder(db)).restore('n1'), throwsStateError);
      expect((await db.notes.byId('n1'))!.deletedAt, isNotNull);
      expect(await rev('n1'), 3);
    });
  });

  group('Xóa thư mục tác động tới ghi chú: revision +1 cho mọi ghi chú trong thư mục (máy chủ làm đúng như vậy)', () {
    DriftFoldersRepository folders() => DriftFoldersRepository(db, now: () => now, actorId: () => 'u9', newId: () => 'f-new', outbox: rec);

    Future<void> seed() async {
      await db.folders.insert(folder('f1'));
      await db.notes.insert(note('trong', folderId: 'f1', revision: 2));
      await db.notes.insert(note('ngoai', revision: 2));
    }

    test('chuyển ghi chú vào thùng rác: ghi chú trong thư mục +1 và vào thùng rác, ghi chú ngoài thư mục không đổi', () async {
      await seed();
      await folders().delete('f1', notesToTrash: true);
      expect(await rev('trong'), 3);
      expect((await db.notes.byId('trong'))!.deletedAt, now);
      expect(await rev('ngoai'), 2);
    });

    test('giữ ghi chú: ra "không thư mục", revision +1, còn hoạt động', () async {
      await seed();
      await folders().delete('f1', notesToTrash: false);
      final n = (await db.notes.byId('trong'))!;
      expect((n.doc.folderId, n.doc.revision, n.deletedAt), ('', 3, null));
      expect(await rev('ngoai'), 2);
    });

    test('đầu-cuối: sau khi xóa thư mục và đồng bộ, lưu tiếp ghi chú KHÔNG bị xung đột giả (revision cục bộ khớp máy chủ)', () async {
      final notes = DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'auto', outbox: rec);
      await db.folders.insert(folder('f1'));
      final v1 = await notes.create(const NoteDocument(id: 'n1', title: 't', folderId: 'f1', blocks: []));
      final g = FakeRemoteGateway();
      final e = SyncEngine(db: db, gateway: g, now: () => now, jitter: () => 1);
      await e.syncOnce();
      await folders().delete('f1', notesToTrash: false);
      // máy chủ áp dụng xóa thư mục: ghi chú +1 (đúng giao thức)
      g.setServer('note', 'n1', revision: g.revisionOf('note', 'n1') + 1, payload: '{}');
      await e.syncOnce();
      final cur = await notes.load('n1');
      await notes.save(cur.copyWith(title: 'Sau khi xóa thư mục'));
      final r = await e.syncOnce();
      expect((r.pushed, r.conflicts), (1, 0));
      expect(cur.revision, v1.revision + 1);
    });
  });

  group('Thành viên', () {
    DriftMembersRepository members() => DriftMembersRepository(db, outbox: rec);
    Future<void> seed() => db.members.upsert(const Member(id: 'u2', name: 'Linh', initial: 'L', colorIndex: 0, role: WorkspaceRole.editor));

    test('đổi vai trò xếp update (base -1) mang vai trò mong đợi và vai trò mới', () async {
      await seed();
      await members().setRole('u2', expected: WorkspaceRole.editor, to: WorkspaceRole.admin);
      final o = (await pending()).single;
      expect((o.entity, o.entityId, o.kind, o.baseRevision), ('member', 'u2', OutboxKind.update, -1));
      expect(body(o), {'role': 'admin', 'expected': 'editor'});
    });

    test('xung đột vai trò hoặc thành viên không còn: ném lỗi và không xếp gì', () async {
      await seed();
      await expectLater(members().setRole('u2', expected: WorkspaceRole.viewer, to: WorkspaceRole.admin), throwsA(isA<MemberException>()));
      await expectLater(members().setRole('khong-co', expected: WorkspaceRole.viewer, to: WorkspaceRole.admin), throwsA(isA<MemberException>()));
      expect((await db.outbox.counts()).total, 0);
    });

    test('xếp hàng lỗi thì vai trò cũng không đổi', () async {
      await seed();
      await expectLater(DriftMembersRepository(db, outbox: _BrokenRecorder(db)).setRole('u2', expected: WorkspaceRole.editor, to: WorkspaceRole.admin), throwsStateError);
      expect((await db.members.all()).single.role, WorkspaceRole.editor);
    });
  });

  test('đầu-cuối: ghi chú đã đồng bộ → khôi phục từ thùng rác → lưu tiếp: revision cục bộ luôn khớp máy chủ, không xung đột giả', () async {
    final notes = DriftNoteDocumentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'auto', outbox: rec);
    await notes.create(const NoteDocument(id: 'n1', title: 't', blocks: []));
    final g = FakeRemoteGateway();
    final e = SyncEngine(db: db, gateway: g, now: () => now, jitter: () => 1);
    await e.syncOnce();
    await db.notes.softDelete('n1', by: 'u1', at: t0); // (đã được xóa mềm ở nơi khác và đã tải về)
    g.setServer('note', 'n1', revision: 1, payload: '{}');
    await trash().restore('n1');
    final cur = await notes.load('n1');
    await notes.save(cur.copyWith(title: 'Sau khôi phục'));
    final r = await e.syncOnce();
    // Khôi phục và lưu tiếp là hai lần sửa liên tiếp chưa gửi: gộp thành MỘT thao tác gánh hai lần tăng revision (Q155), máy chủ vẫn lên đúng 3.
    expect((r.pushed, r.conflicts, r.rejected), (1, 0, 0));
    expect(g.revisionOf('note', 'n1'), 3);
    expect((await notes.load('n1')).revision, 3);
  });
}
