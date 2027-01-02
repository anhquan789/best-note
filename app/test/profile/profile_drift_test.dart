import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_members_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/repositories/members_repository.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';

/// Q138: ghi tên hiển thị của mình ở kho cục bộ (offline-first): đổi dòng thành viên và xếp thao tác vào outbox.
void main() {
  late dynamic db;
  late DriftMembersRepository repo;
  setUp(() async {
    db = memoryDb();
    repo = DriftMembersRepository(db, outbox: OutboxRecorder(db, now: () => DateTime.utc(2026, 12, 1), newOpId: () => 'op-1', localOnly: const {}));
    await db.members.upsert(const Member(id: 'u1', name: 'Quân Phạm', initial: 'Q', colorIndex: 0, role: WorkspaceRole.owner));
  });

  test('đổi tên và chữ cái đầu, xếp một thao tác cập nhật vào outbox', () async {
    await repo.setDisplayName('u1', 'Hà Lê');
    final me = (await repo.load()).single;
    expect((me.name, me.initial), ('Hà Lê', 'H'));
    final ops = await db.outbox.byStatus(OutboxStatus.pending) as List<OutboxOp>;
    expect((ops.single.entity, ops.single.entityId, ops.single.kind), ('member', 'u1', OutboxKind.update));
    expect(ops.single.payload, contains('Hà Lê'));
  });

  test('không có người đó: ném lỗi và không xếp thao tác', () async {
    await expectLater(repo.setDisplayName('khong-co', 'X'), throwsA(isA<MemberException>()));
    expect(await db.outbox.byStatus(OutboxStatus.pending), isEmpty);
  });
}
