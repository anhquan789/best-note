import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/drift/drift_members_repository.dart';
import 'package:best_note/data/drift/drift_tasks_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/repositories/members_repository.dart';
import 'package:flutter_test/flutter_test.dart';

import '../db/db_helper.dart';
import 'tasks_contract.dart';

Member _m(String id, String name, WorkspaceRole role) => Member(id: id, name: name, initial: name[0], colorIndex: 0, email: '$id@x.vn', role: role);

void main() {
  tasksContract('Drift', () => DriftTasksRepository(memoryDb(), timeZone: () => 'Asia/Ho_Chi_Minh'));

  group('Drift Members', () {
    late dynamic db;
    late DriftMembersRepository repo;
    setUp(() async {
      db = memoryDb();
      repo = DriftMembersRepository(db);
      await db.members.upsert(_m('u1', 'Quân', WorkspaceRole.owner));
      await db.members.upsert(_m('u2', 'Linh', WorkspaceRole.editor));
    });

    test('load: chủ sở hữu trước, kèm email, không đánh dấu online', () async {
      final items = await repo.load();
      expect(items.map((m) => m.id), ['u1', 'u2']);
      expect(items.first.email, 'u1@x.vn');
      expect(items.every((m) => !m.online), isTrue);
    });

    test('danh sách lời mời chờ rỗng khi chưa có nguồn lời mời cục bộ', () async {
      expect(await repo.loadPending(), isEmpty);
    });

    test('setRole đúng vai trò mong đợi thì ghi', () async {
      await repo.setRole('u2', expected: WorkspaceRole.editor, to: WorkspaceRole.viewer);
      expect((await repo.load()).last.role, WorkspaceRole.viewer);
    });

    test('setRole sai vai trò mong đợi ném xung đột kèm bản mới, không ghi', () async {
      try {
        await repo.setRole('u2', expected: WorkspaceRole.admin, to: WorkspaceRole.viewer);
        fail('phải ném xung đột');
      } on MemberException catch (e) {
        expect(e.isConflict, isTrue);
        expect(e.remote!.role, WorkspaceRole.editor);
      }
      expect((await repo.load()).last.role, WorkspaceRole.editor);
    });

    test('setRole cho thành viên không còn ném lỗi thường', () async {
      try {
        await repo.setRole('khong-co', expected: WorkspaceRole.editor, to: WorkspaceRole.viewer);
        fail('phải ném lỗi');
      } on MemberException catch (e) {
        expect(e.isConflict, isFalse);
      }
    });
  });
}
