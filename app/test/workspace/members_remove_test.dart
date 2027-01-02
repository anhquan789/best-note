import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_members_repository.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/repositories/members_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _FailingRemove extends FakeMembersRepository {
  @override
  Future<void> remove(String id) async => throw Exception('mạng');
}

Future<ProviderContainer> boot(WorkspaceRole role, {MembersRepository? repo}) async {
  final c = ProviderContainer(overrides: [
    membersRepositoryProvider.overrideWithValue(repo ?? FakeMembersRepository()),
    currentRoleProvider.overrideWith(() => _Role(role)),
  ]);
  addTearDown(c.dispose);
  await c.read(membersProvider.future);
  return c;
}

/// SCR-WS-MEMBER-DETAIL: xóa thành viên.
void main() {
  group('FakeMembersRepository.remove', () {
    test('xóa thành viên: biến mất khỏi danh sách', () async {
      final r = FakeMembersRepository();
      await r.remove('u3');
      expect((await r.load()).map((m) => m.id), isNot(contains('u3')));
    });
    test('thành viên không còn: ném lỗi thường', () async {
      final r = FakeMembersRepository();
      await expectLater(r.remove('khong-co'), throwsA(isA<MemberException>()));
    });
  });

  group('MembersNotifier.remove', () {
    test('chủ sở hữu xóa editor: danh sách bỏ người đó, trả lại thành viên đã xóa', () async {
      final c = await boot(WorkspaceRole.owner);
      final gone = await c.read(membersProvider.notifier).remove('u3');
      expect(gone.id, 'u3');
      expect(c.read(membersProvider).requireValue.map((m) => m.id), isNot(contains('u3')));
      expect(c.read(membersProvider).requireValue, hasLength(5));
    });
    test('quản trị viên không xóa được quản trị viên khác, chủ sở hữu hay chính mình', () async {
      final c = await boot(WorkspaceRole.admin);
      for (final id in ['u2', 'u1']) {
        await expectLater(c.read(membersProvider.notifier).remove(id), throwsA(isA<MemberException>()), reason: id);
      }
      expect(c.read(membersProvider).requireValue, hasLength(6));
    });
    test('editor không xóa được ai', () async {
      final c = await boot(WorkspaceRole.editor);
      await expectLater(c.read(membersProvider.notifier).remove('u4'), throwsA(isA<MemberException>()));
      expect(c.read(membersProvider).requireValue, hasLength(6));
    });
    test('chủ sở hữu không tự xóa mình', () async {
      final c = await boot(WorkspaceRole.owner);
      await expectLater(c.read(membersProvider.notifier).remove('u1'), throwsA(isA<MemberException>()));
    });
    test('thành viên không còn trong danh sách: ném lỗi', () async {
      final c = await boot(WorkspaceRole.owner);
      await expectLater(c.read(membersProvider.notifier).remove('khong-co'), throwsA(isA<MemberException>()));
    });
    test('lưu lỗi thì hoàn lại danh sách và báo lỗi mạng', () async {
      final c = await boot(WorkspaceRole.owner, repo: _FailingRemove());
      await expectLater(c.read(membersProvider.notifier).remove('u3'), throwsA(isA<MemberException>()));
      expect(c.read(membersProvider).requireValue.map((m) => m.id), contains('u3'));
    });
  });

  group('DriftMembersRepository.remove', () {
    late dynamic db;
    late DriftMembersRepository repo;
    setUp(() async {
      db = memoryDb();
      final rec = OutboxRecorder(db, now: () => DateTime.utc(2026, 12, 1), newOpId: () => 'op-1', localOnly: const {});
      repo = DriftMembersRepository(db, outbox: rec);
      for (final (id, r) in [('u1', WorkspaceRole.owner), ('u2', WorkspaceRole.editor)]) {
        await db.members.upsert(Member(id: id, name: id, initial: 'X', colorIndex: 0, role: r));
      }
    });
    test('xóa dòng và xếp thao tác xóa vào outbox', () async {
      await repo.remove('u2');
      expect((await repo.load()).map((m) => m.id), ['u1']);
      final ops = await db.outbox.byStatus(OutboxStatus.pending) as List<OutboxOp>;
      expect(ops.single.entity, 'member');
      expect(ops.single.entityId, 'u2');
      expect(ops.single.kind, OutboxKind.delete);
    });
    test('không còn thì ném lỗi và không xếp thao tác', () async {
      await expectLater(repo.remove('khong-co'), throwsA(isA<MemberException>()));
      expect(await db.outbox.byStatus(OutboxStatus.pending), isEmpty);
    });
    test('không có outbox thì vẫn xóa', () async {
      final plain = DriftMembersRepository(db);
      await plain.remove('u2');
      expect(await plain.load(), hasLength(1));
    });
  });
}
