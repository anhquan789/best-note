import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart' show WorkspaceRolePermissions;
import 'package:best_note/data/meeting/note_access.dart';
import 'package:best_note/data/models/member.dart';
import 'package:flutter_test/flutter_test.dart';

Member m(String id, String name, WorkspaceRole role) => Member(id: id, name: name, initial: name.substring(0, 1), colorIndex: 0, role: role);

/// SCR-EVN-ACCESS: quyền theo vai trò, không theo việc được mời vào sự kiện.
void main() {
  group('accessFor', () {
    test('chủ sở hữu, quản trị viên, người chỉnh sửa: xem, bình luận, sửa', () {
      for (final r in [WorkspaceRole.owner, WorkspaceRole.admin, WorkspaceRole.editor]) {
        expect(accessFor(r), const NoteAccess(view: true, comment: true, edit: true), reason: '$r');
      }
    });
    test('người bình luận: xem và bình luận, không sửa', () => expect(accessFor(WorkspaceRole.commenter), const NoteAccess(view: true, comment: true, edit: false)));
    test('người xem: chỉ xem', () => expect(accessFor(WorkspaceRole.viewer), const NoteAccess(view: true, comment: false, edit: false)));
    test('người ngoài không gian: không có quyền nào', () => expect(noAccess, const NoteAccess(view: false, comment: false, edit: false)));
    test('khớp với quyền của app (canEdit/canComment) cho mọi vai trò', () {
      for (final r in WorkspaceRole.values) {
        expect(accessFor(r).edit, r.canEdit, reason: '$r');
        expect(accessFor(r).comment, r.canComment, reason: '$r');
        expect(accessFor(r).view, isTrue, reason: '$r');
      }
    });
    test('so sánh theo giá trị', () {
      const a = NoteAccess(view: true, comment: false, edit: false);
      expect(a, const NoteAccess(view: true, comment: false, edit: false));
      expect(a.hashCode, const NoteAccess(view: true, comment: false, edit: false).hashCode);
      expect(a == const NoteAccess(view: true, comment: true, edit: false), isFalse);
    });
  });

  group('accessRows', () {
    final members = [
      m('v', 'Hà Lê', WorkspaceRole.viewer),
      m('e', 'Đặng Minh', WorkspaceRole.editor),
      m('o', 'Quân Phạm', WorkspaceRole.owner),
      m('c', 'An Trần', WorkspaceRole.commenter),
      m('a', 'Bình Vũ', WorkspaceRole.admin),
      m('e2', 'Chi Lý', WorkspaceRole.editor),
    ];

    test('mình lên đầu, rồi vai trò mạnh trước, cùng vai trò theo tên bỏ dấu', () {
      final r = accessRows(members, attendeeIds: const {}, meId: 'e2');
      expect(r.map((x) => x.member.id).toList(), ['e2', 'o', 'a', 'e', 'c', 'v']);
      expect(r.first.isMe, isTrue);
      expect(r.skip(1).every((x) => !x.isMe), isTrue);
    });
    test('đánh dấu ai có trong sự kiện nhưng KHÔNG đổi quyền theo đó', () {
      final r = accessRows(members, attendeeIds: {'v', 'o'}, meId: 'o');
      final v = r.firstWhere((x) => x.member.id == 'v'), e = r.firstWhere((x) => x.member.id == 'e');
      expect((v.inEvent, v.access.edit), (true, false), reason: 'được mời vào sự kiện vẫn không sửa được');
      expect((e.inEvent, e.access.edit), (false, true), reason: 'không được mời vẫn sửa được vì là người chỉnh sửa');
    });
    test('danh sách rỗng thì rỗng; không đổi danh sách gốc', () {
      expect(accessRows(const [], attendeeIds: const {}, meId: 'x'), isEmpty);
      final ids = members.map((x) => x.id).toList();
      accessRows(members, attendeeIds: const {}, meId: 'o');
      expect(members.map((x) => x.id).toList(), ids);
    });
  });
}
