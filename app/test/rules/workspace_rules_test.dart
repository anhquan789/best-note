import 'dart:math';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/rules/workspace_rules.dart';
import 'package:flutter_test/flutter_test.dart';

Member m(String id, WorkspaceRole role) => Member(id: id, name: 'Tên $id', initial: id[0].toUpperCase(), colorIndex: 0, role: role);

List<Member> team() => [m('u1', WorkspaceRole.owner), m('u2', WorkspaceRole.admin), m('u3', WorkspaceRole.editor), m('u4', WorkspaceRole.commenter), m('u5', WorkspaceRole.viewer)];

int owners(List<Member> l) => l.where((x) => x.role == WorkspaceRole.owner).length;
Map<String, WorkspaceRole> roles(List<Member> l) => {for (final x in l) x.id: x.role};

void main() {
  group('chuyển quyền chủ sở hữu: kiểm tra', () {
    test('chủ sở hữu chuyển cho một thành viên khác: hợp lệ với mọi vai trò nhận', () {
      for (final target in ['u2', 'u3', 'u4', 'u5']) {
        expect(checkTransferOwnership(team(), actorId: 'u1', targetId: target), isA<RuleOk>(), reason: target);
      }
    });

    test('người không phải chủ sở hữu không chuyển được (kể cả quản trị viên)', () {
      for (final actor in ['u2', 'u3', 'u4', 'u5']) {
        final r = checkTransferOwnership(team(), actorId: actor, targetId: 'u3');
        expect(r, isA<RuleError>(), reason: actor);
        expect((r as RuleError).code, RuleCode.notOwner);
      }
    });

    test('người nhận phải là thành viên hiện có; không tự chuyển cho chính mình', () {
      expect((checkTransferOwnership(team(), actorId: 'u1', targetId: 'khong-co') as RuleError).code, RuleCode.targetNotMember);
      expect((checkTransferOwnership(team(), actorId: 'u1', targetId: 'u1') as RuleError).code, RuleCode.targetIsSelf);
    });

    test('người thực hiện không có trong danh sách: từ chối (không phải thành viên)', () {
      expect((checkTransferOwnership(team(), actorId: 'la', targetId: 'u2') as RuleError).code, RuleCode.notOwner);
    });

    test('thông báo lỗi bằng tiếng Việt, không rỗng', () {
      final r = checkTransferOwnership(team(), actorId: 'u2', targetId: 'u3') as RuleError;
      expect(r.message, isNotEmpty);
    });
  });

  group('chuyển quyền chủ sở hữu: kết quả', () {
    test('người nhận thành chủ sở hữu, chủ cũ thành quản trị viên, người khác giữ nguyên, thứ tự giữ nguyên', () {
      final before = team();
      final after = applyOwnershipTransfer(before, fromId: 'u1', toId: 'u4');
      expect(roles(after), {'u1': WorkspaceRole.admin, 'u2': WorkspaceRole.admin, 'u3': WorkspaceRole.editor, 'u4': WorkspaceRole.owner, 'u5': WorkspaceRole.viewer});
      expect(after.map((x) => x.id), before.map((x) => x.id));
      expect(owners(after), 1);
    });

    test('không sửa danh sách gốc (bất biến) và giữ nguyên thông tin khác của thành viên', () {
      final before = team();
      final snapshot = roles(before);
      final after = applyOwnershipTransfer(before, fromId: 'u1', toId: 'u2');
      expect(roles(before), snapshot);
      expect(after.first.name, before.first.name);
      expect(after.first.email, before.first.email);
    });

    test('đầu vào không hợp lệ thì không đổi gì (trả về danh sách giống cũ)', () {
      expect(roles(applyOwnershipTransfer(team(), fromId: 'u2', toId: 'u3')), roles(team()));
      expect(roles(applyOwnershipTransfer(team(), fromId: 'u1', toId: 'khong-co')), roles(team()));
    });

    test('bất biến qua 500 lần chuyển ngẫu nhiên (seed cố định): luôn đúng MỘT chủ sở hữu, số thành viên không đổi', () {
      final rng = Random(7);
      var l = team();
      for (var i = 0; i < 500; i++) {
        final owner = l.firstWhere((x) => x.role == WorkspaceRole.owner).id;
        final target = l[rng.nextInt(l.length)].id;
        if (checkTransferOwnership(l, actorId: owner, targetId: target) is RuleOk) l = applyOwnershipTransfer(l, fromId: owner, toId: target);
        expect(owners(l), 1);
        expect(l.length, 5);
      }
    });

    test('kiểm tra bất biến: không có chủ hoặc nhiều hơn một chủ bị báo là hỏng', () {
      expect(findOwnershipIssue(team()), isNull);
      expect(findOwnershipIssue([m('a', WorkspaceRole.admin)]), RuleCode.noOwner);
      expect(findOwnershipIssue([m('a', WorkspaceRole.owner), m('b', WorkspaceRole.owner)]), RuleCode.multipleOwners);
      expect(findOwnershipIssue(const []), RuleCode.noOwner);
    });
  });

  group('rời không gian', () {
    test('thành viên thường (mọi vai trò trừ chủ) rời được', () {
      for (final id in ['u2', 'u3', 'u4', 'u5']) {
        expect(checkLeave(team(), memberId: id), isA<RuleOk>(), reason: id);
      }
    });

    test('chủ sở hữu phải chuyển quyền trước khi rời', () {
      expect((checkLeave(team(), memberId: 'u1') as RuleError).code, RuleCode.ownerMustTransfer);
    });

    test('chủ sở hữu là thành viên DUY NHẤT: không rời được, chỉ có thể xóa không gian', () {
      expect((checkLeave([m('u1', WorkspaceRole.owner)], memberId: 'u1') as RuleError).code, RuleCode.onlyMemberDeleteInstead);
    });

    test('người không phải thành viên không rời được', () {
      expect((checkLeave(team(), memberId: 'la') as RuleError).code, RuleCode.targetNotMember);
    });

    test('sau khi rời: bỏ đúng người đó, vẫn đúng một chủ sở hữu', () {
      final after = applyLeave(team(), memberId: 'u3');
      expect(after.map((x) => x.id), ['u1', 'u2', 'u4', 'u5']);
      expect(owners(after), 1);
      expect(applyLeave(team(), memberId: 'u1').length, 5, reason: 'chủ sở hữu không bị bỏ nếu chưa chuyển quyền');
    });
  });

  group('xóa thành viên', () {
    // (người thực hiện, người bị xóa, được phép?)
    final cases = <(String, String, bool)>[
      ('u1', 'u2', true), ('u1', 'u3', true), ('u1', 'u5', true),
      ('u2', 'u3', true), ('u2', 'u4', true), ('u2', 'u5', true),
      ('u2', 'u1', false), // quản trị viên không đụng chủ sở hữu
      ('u2', 'u2', false), // tự xóa mình = rời, không phải xóa
      ('u1', 'u1', false),
      ('u3', 'u4', false), ('u4', 'u5', false), ('u5', 'u3', false), // chỉnh sửa/bình luận/xem không xóa ai
    ];
    for (final (actor, target, ok) in cases) {
      test('$actor xóa $target → ${ok ? 'được' : 'không'}', () {
        expect(checkRemoveMember(team(), actorId: actor, targetId: target) is RuleOk, ok);
      });
    }

    test('quản trị viên không xóa được quản trị viên khác', () {
      final l = [...team(), m('u6', WorkspaceRole.admin)];
      expect((checkRemoveMember(l, actorId: 'u2', targetId: 'u6') as RuleError).code, RuleCode.insufficientRole);
    });

    test('người bị xóa không có trong danh sách', () {
      expect((checkRemoveMember(team(), actorId: 'u1', targetId: 'khong-co') as RuleError).code, RuleCode.targetNotMember);
    });
  });

  group('xóa không gian: phải gõ lại đúng tên', () {
    test('chỉ chủ sở hữu được xóa', () {
      for (final role in WorkspaceRole.values.where((r) => r != WorkspaceRole.owner)) {
        expect((checkDeleteWorkspace(role: role, workspaceName: 'Studio Hoa Mai', typedName: 'Studio Hoa Mai') as RuleError).code, RuleCode.notOwner, reason: role.name);
      }
    });

    final cases = <(String, String, bool)>[
      ('Studio Hoa Mai', 'Studio Hoa Mai', true),
      ('Studio Hoa Mai', '  Studio Hoa Mai  ', true),
      ('Studio Hoa Mai', 'Studio   Hoa  Mai', true),
      ('Studio Hoa Mai', 'studio hoa mai', false),
      ('Studio Hoa Mai', 'Studio Hoa', false),
      ('Studio Hoa Mai', '', false),
      ('Studio Hoa Mai', '   ', false),
      ('Hoa Mai 🌸', 'Hoa Mai 🌸', true),
      ('花の工房', '花の工房', true),
      ('花の工房', '花の', false),
      ('Quán Hoa', 'Quán Hoa', true),
    ];
    for (final (name, typed, ok) in cases) {
      test('tên "$name", gõ "$typed" → ${ok ? 'đúng' : 'sai'}', () {
        final r = checkDeleteWorkspace(role: WorkspaceRole.owner, workspaceName: name, typedName: typed);
        expect(r is RuleOk, ok);
        if (!ok) expect((r as RuleError).code, RuleCode.nameMismatch);
      });
    }

    test('không gian tên rỗng (dữ liệu hỏng): không bao giờ khớp, tránh xóa nhầm khi người dùng chưa gõ gì', () {
      expect(checkDeleteWorkspace(role: WorkspaceRole.owner, workspaceName: '', typedName: '') is RuleError, isTrue);
    });
  });
}
