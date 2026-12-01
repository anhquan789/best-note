import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:flutter_test/flutter_test.dart';

import 'db_helper.dart';

NoteTemplate tpl(String id, {String name = 'Họp tuần'}) => NoteTemplate(
      id: id,
      name: name,
      description: 'Mẫu họp 会議',
      icon: 'calendar',
      colorIndex: 2,
      custom: true,
      createdBy: 'u1',
      blocks: const [TemplateBlock(TemplateBlockKind.title, 'Họp tuần'), TemplateBlock(TemplateBlockKind.heading, 'Mục tiêu'), TemplateBlock(TemplateBlockKind.paragraph, 'Ghi chú 📝'), TemplateBlock(TemplateBlockKind.task, 'Chốt việc')],
    );

Member mem(String id, String name, WorkspaceRole role, {String? email}) => Member(id: id, name: name, initial: String.fromCharCode(name.runes.first), colorIndex: 1, email: email, role: role);

void main() {
  group('mẫu ghi chú', () {
    test('ghi rồi đọc lại đủ trường và khối theo đúng thứ tự', () async {
      final db = memoryDb();
      await db.templates.insert(tpl('m1'));
      final got = (await db.templates.all()).single;
      expect((got.id, got.name, got.description, got.icon, got.colorIndex, got.custom, got.createdBy), ('m1', 'Họp tuần', 'Mẫu họp 会議', 'calendar', 2, true, 'u1'));
      expect(got.blocks.map((b) => (b.kind, b.text)), [(TemplateBlockKind.title, 'Họp tuần'), (TemplateBlockKind.heading, 'Mục tiêu'), (TemplateBlockKind.paragraph, 'Ghi chú 📝'), (TemplateBlockKind.task, 'Chốt việc')]);
    });

    test('đổi tên, xóa; trùng id bị từ chối', () async {
      final db = memoryDb();
      await db.templates.insert(tpl('m1'));
      await expectLater(db.templates.insert(tpl('m1', name: 'Trùng')), throwsA(anything));
      await db.templates.rename('m1', 'Họp tháng');
      expect((await db.templates.all()).single.name, 'Họp tháng');
      expect(await db.templates.delete('m1'), 1);
      expect(await db.templates.delete('m1'), 0);
      expect(await db.templates.all(), isEmpty);
    });
  });

  group('thành viên', () {
    test('ghi/đọc, sắp theo vai trò (chủ → người xem) rồi theo tên; online không được lưu', () async {
      final db = memoryDb();
      await db.members.upsert(mem('u5', '佐藤 健', WorkspaceRole.viewer));
      await db.members.upsert(mem('u3', 'Minh Nguyễn', WorkspaceRole.editor, email: 'minh@example.com'));
      await db.members.upsert(mem('u1', 'Quân Phạm', WorkspaceRole.owner, email: 'quan@example.com'));
      await db.members.upsert(mem('u2', 'Hà Lê', WorkspaceRole.editor));
      final all = await db.members.all();
      expect(all.map((m) => m.id), ['u1', 'u2', 'u3', 'u5']);
      expect(all.first.email, 'quan@example.com');
      expect(all[1].email, isNull);
      expect(all.every((m) => !m.online), isTrue);
      expect(all.last.initial, '佐');
    });

    test('upsert idempotent theo id; setRole; xóa', () async {
      final db = memoryDb();
      await db.members.upsert(mem('u1', 'A', WorkspaceRole.editor));
      await db.members.upsert(mem('u1', 'A đổi tên', WorkspaceRole.editor));
      expect((await db.members.all()).length, 1);
      expect((await db.members.all()).single.name, 'A đổi tên');
      await db.members.setRole('u1', WorkspaceRole.admin);
      expect((await db.members.all()).single.role, WorkspaceRole.admin);
      await db.members.setRole('khong-co', WorkspaceRole.viewer);
      expect((await db.members.all()).length, 1);
      expect(await db.members.delete('u1'), 1);
      expect(await db.members.delete('u1'), 0);
    });
  });
}
