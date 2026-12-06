import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/repositories/note_actions_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // SCR-NOTE-ACTIONS: ghim dùng được ở mọi vai trò; di chuyển/gắn thẻ/nhân đôi/xóa cần quyền sửa.
  for (final r in WorkspaceRole.values) {
    final p = NoteActionPermissions(r);
    final edit = r == WorkspaceRole.owner || r == WorkspaceRole.admin || r == WorkspaceRole.editor;
    test('vai trò ${r.name}: ghim luôn được, thao tác sửa ${edit ? "được" : "bị khóa"}', () {
      expect(p.canPin, isTrue);
      expect(p.canMove, edit);
      expect(p.canTag, edit);
      expect(p.canDuplicate, edit);
      expect(p.canDelete, edit);
    });
  }
}
