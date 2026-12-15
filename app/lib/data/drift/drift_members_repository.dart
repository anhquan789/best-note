import '../../core/models/workspace_role.dart';
import '../errors/err_code.dart';
import '../db/app_database.dart';
import '../db/outbox_op.dart';
import '../models/member.dart';
import '../profile/profile_name.dart';
import '../repositories/members_repository.dart';
import '../sync/outbox_recorder.dart';

class DriftMembersRepository implements MembersRepository {
  DriftMembersRepository(this.db, {this.outbox});
  final AppDatabase db;
  final OutboxRecorder? outbox;

  @override
  Future<List<Member>> load() => db.members.all();

  /// TODO(M1): lời mời chờ nằm ở máy chủ (Firestore), chưa có bảng cục bộ nên trả rỗng.
  @override
  Future<List<PendingInvite>> loadPending() async => const [];

  @override
  Future<void> setRole(String id, {required WorkspaceRole expected, required WorkspaceRole to}) => db.transaction(() async {
        final cur = (await db.members.all()).where((m) => m.id == id).firstOrNull;
        if (cur == null) throw MemberException(ErrCode.memberGone.msg);
        if (cur.role != expected) throw MemberException.conflict(cur);
        await db.members.setRole(id, to);
        await outbox?.record(entity: 'member', entityId: id, kind: OutboxKind.update, payload: {'role': to.name, 'expected': expected.name}, baseRevision: -1);
      });

  @override
  Future<void> setDisplayName(String id, String name) => db.transaction(() async {
        if (await db.members.setName(id, name, profileInitial(name)) == 0) throw MemberException(ErrCode.memberGone.msg);
        await outbox?.record(entity: 'member', entityId: id, kind: OutboxKind.update, payload: {'name': name}, baseRevision: -1);
      });

  @override
  Future<void> remove(String id) => db.transaction(() async {
        if (await db.members.delete(id) == 0) throw MemberException(ErrCode.memberGone.msg);
        await outbox?.record(entity: 'member', entityId: id, kind: OutboxKind.delete, payload: const {}, baseRevision: -1);
      });
}
