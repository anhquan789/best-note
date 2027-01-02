import 'dart:convert';
import 'dart:io';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:flutter_test/flutter_test.dart';

Member m(String id, WorkspaceRole r) => Member(id: id, name: id, initial: id[0].toUpperCase(), colorIndex: 0, role: r);
WorkspaceSummary ws(String id, {WorkspaceRole role = WorkspaceRole.editor, int unread = 0, bool removed = false}) => WorkspaceSummary(id: id, name: id, initial: 'X', colorIndex: 0, role: role, unread: unread, removed: removed);

Set<String> yesRoles(PermRow r, {bool conditional = true}) => {
      for (final role in WorkspaceRole.values)
        if (permCell(r, role) == PermCell.yes || (conditional && permCell(r, role) == PermCell.conditional)) role.name,
    };

/// SCR-WS-ROLES / SCR-WS-SETTINGS / SCR-WS-MEMBER-DETAIL / SCR-WS-SWITCHER: quy tắc thuần.
void main() {
  final matrix = jsonDecode(File('../firebase/permissions.json').readAsStringSync()) as Map<String, dynamic>;
  final caps = matrix['capabilities'] as Map<String, dynamic>;

  group('ma trận vai trò khớp firebase/permissions.json', () {
    test('mỗi dòng có khả năng thì tập vai trò (có điều kiện tính là có) đúng bằng tập trong permissions.json', () {
      final withCap = permRows.where((r) => r.capability != null).toList();
      expect(withCap, isNotEmpty);
      for (final r in withCap) {
        expect(caps.containsKey(r.capability), isTrue, reason: '${r.id}: khả năng "${r.capability}" không có trong permissions.json');
        expect(yesRoles(r), (caps[r.capability] as List).cast<String>().toSet(), reason: r.id);
      }
    });
    test('có đủ các dòng xem, bình luận, sửa, quản lý thành viên, đổi tên/màu', () {
      final caps2 = permRows.map((r) => r.capability).toSet();
      expect(caps2, containsAll(['member', 'canComment', 'canEdit', 'canAdmin']));
    });
    test('quản lý thành viên: chủ sở hữu có, quản trị viên có điều kiện (không đụng chủ/quản trị viên), còn lại không', () {
      final r = permRows.firstWhere((r) => r.id == 'manage');
      expect(permCell(r, WorkspaceRole.owner), PermCell.yes);
      expect(permCell(r, WorkspaceRole.admin), PermCell.conditional);
      for (final x in [WorkspaceRole.editor, WorkspaceRole.commenter, WorkspaceRole.viewer]) {
        expect(permCell(r, x), PermCell.no);
      }
    });
    test('chuyển quyền và xóa không gian: chỉ chủ sở hữu', () {
      for (final id in ['transfer', 'delete']) {
        final r = permRows.firstWhere((r) => r.id == id);
        expect(r.capability, isNull, reason: 'không có trong permissions.json (chỉ Cloud Functions làm)');
        expect(yesRoles(r), {'owner'}, reason: id);
      }
    });
    test('vai trò cao có đủ quyền của vai trò thấp (không dòng nào "có" ở vai trò thấp mà "không" ở vai trò cao)', () {
      for (final r in permRows) {
        for (final low in WorkspaceRole.values) {
          if (permCell(r, low) == PermCell.no) continue;
          for (final high in WorkspaceRole.values.where((x) => x.index < low.index)) {
            expect(permCell(r, high), isNot(PermCell.no), reason: '${r.id}: ${high.name} phải có nếu ${low.name} có');
          }
        }
      }
    });
    test('mã dòng không trùng', () => expect(permRows.map((r) => r.id).toSet().length, permRows.length));
  });

  group('quyền thao tác không gian', () {
    test('đổi tên/màu: owner và admin', () {
      expect([for (final r in WorkspaceRole.values) canEditWorkspaceInfo(r)], [true, true, false, false, false]);
    });
    test('chuyển quyền và xóa: chỉ owner', () {
      expect([for (final r in WorkspaceRole.values) canTransferOwnership(r)], [true, false, false, false, false]);
      expect([for (final r in WorkspaceRole.values) canDeleteWorkspace(r)], [true, false, false, false, false]);
    });
  });

  group('xóa thành viên', () {
    final all = [m('o', WorkspaceRole.owner), m('a', WorkspaceRole.admin), m('e', WorkspaceRole.editor), m('c', WorkspaceRole.commenter), m('v', WorkspaceRole.viewer)];
    Member t(String id) => all.firstWhere((x) => x.id == id);

    test('đếm chủ sở hữu và phát hiện không gian không có chủ', () {
      expect(ownerCount(all), 1);
      expect(hasNoOwner(all), isFalse);
      expect(hasNoOwner([m('a', WorkspaceRole.admin)]), isTrue);
      expect(hasNoOwner(const []), isTrue);
    });
    test('chủ sở hữu xóa được admin, editor, commenter, viewer', () {
      for (final id in ['a', 'e', 'c', 'v']) {
        expect(canRemoveMember(WorkspaceRole.owner, 'o', t(id), all), isTrue, reason: id);
      }
    });
    test('không ai xóa được chủ sở hữu (kể cả chủ sở hữu cuối) qua đây', () {
      for (final actor in WorkspaceRole.values) {
        expect(canRemoveMember(actor, 'x', t('o'), all), isFalse, reason: actor.name);
      }
    });
    test('không tự xóa mình (dùng "Rời khỏi")', () {
      expect(canRemoveMember(WorkspaceRole.admin, 'a', t('a'), all), isFalse);
      expect(canRemoveMember(WorkspaceRole.editor, 'e', t('e'), all), isFalse);
    });
    test('quản trị viên chỉ xóa editor, commenter, viewer; không xóa admin khác', () {
      final two = [...all, m('a2', WorkspaceRole.admin)];
      expect(canRemoveMember(WorkspaceRole.admin, 'a', two.firstWhere((x) => x.id == 'a2'), two), isFalse);
      for (final id in ['e', 'c', 'v']) {
        expect(canRemoveMember(WorkspaceRole.admin, 'a', t(id), all), isTrue, reason: id);
      }
    });
    test('editor, commenter, viewer không xóa được ai', () {
      for (final actor in [WorkspaceRole.editor, WorkspaceRole.commenter, WorkspaceRole.viewer]) {
        for (final id in ['a', 'e', 'c', 'v', 'o']) {
          expect(canRemoveMember(actor, 'zz', t(id), all), isFalse, reason: '${actor.name} → $id');
        }
      }
    });
  });

  group('chuyển nhanh không gian', () {
    test('một không gian: trạng thái single; nhiều: many (không tính nơi đã bị gỡ)', () {
      expect(switcherState([ws('a')]), SwitcherState.single);
      expect(switcherState([ws('a'), ws('b', removed: true)]), SwitcherState.single);
      expect(switcherState([ws('a'), ws('b')]), SwitcherState.many);
    });
    test('switchable bỏ nơi đã bị gỡ; removedFrom trả đúng nơi bị gỡ', () {
      final all = [ws('a'), ws('b', removed: true), ws('c')];
      expect(switchable(all).map((w) => w.id), ['a', 'c']);
      expect(removedFrom(all).map((w) => w.id), ['b']);
    });
    test('tổng chưa đọc ở nơi khác không tính nơi đang mở và nơi đã bị gỡ', () {
      final all = [ws('a', unread: 5), ws('b', unread: 3), ws('c', unread: 2, removed: true), ws('d', unread: 1)];
      expect(totalUnreadElsewhere(all, 'a'), 4);
      expect(totalUnreadElsewhere(all, 'b'), 6);
    });
  });
}
