import 'dart:io';
import 'dart:ui' show Locale;

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/rules/workspace_rules.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/error_l10n.dart';
import 'package:flutter_test/flutter_test.dart';

Member _m(String id, WorkspaceRole r) => Member(id: id, name: id, initial: 'A', colorIndex: 0, role: r);

/// Q61 lát 5: lời nhắc kiểm tên sự kiện/việc và thông báo của quy tắc không gian lấy chữ từ ARB, không còn chuỗi Việt cứng.
void main() {
  final vi = lookupAppLocalizations(const Locale('vi')), en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));

  test('tên sự kiện: rỗng và quá dài đều dịch được theo ngôn ngữ', () {
    final empty = validateEventTitle('   ')!;
    expect(empty, vi.errEventTitleEmpty);
    expect(empty, 'Nhập tên sự kiện trước khi lưu.', reason: 'tiếng Việt giữ nguyên bản gốc');
    expect(en.errMsg(empty), en.errEventTitleEmpty);
    expect(ja.errMsg(empty), ja.errEventTitleEmpty);
    expect(en.errMsg(empty), isNot(empty));
    final long = validateEventTitle('a' * (maxEventTitle + 3))!;
    expect(long, 'Tên tối đa $maxEventTitle ký tự, đang dư 3');
    expect(en.errMsg(long), en.wsfNameTooLong(maxEventTitle, 3));
    expect(ja.errMsg(long), ja.wsfNameTooLong(maxEventTitle, 3));
    expect(validateEventTitle('Họp'), isNull);
  });

  test('tên việc: rỗng và quá dài đều dịch được theo ngôn ngữ', () {
    final empty = validateTaskTitle('')!;
    expect(empty, 'Nhập tên việc trước khi thêm.');
    expect(en.errMsg(empty), en.errTaskTitleEmpty);
    expect(ja.errMsg(empty), ja.errTaskTitleEmpty);
    final long = validateTaskTitle('a' * (maxTaskTitle + 1))!;
    expect(long, 'Tên tối đa $maxTaskTitle ký tự, đang dư 1');
    expect(en.errMsg(long), en.wsfNameTooLong(maxTaskTitle, 1));
    expect(validateTaskTitle('Gửi báo giá'), isNull);
  });

  test('mọi thông báo của quy tắc không gian có bản en/ja khác bản vi', () {
    final team = [_m('u1', WorkspaceRole.owner), _m('u2', WorkspaceRole.admin), _m('u3', WorkspaceRole.editor), _m('u5', WorkspaceRole.viewer)];
    final results = <RuleResult>[
      checkTransferOwnership(team, actorId: 'u2', targetId: 'u3'),
      checkTransferOwnership(team, actorId: 'u1', targetId: 'u1'),
      checkTransferOwnership(team, actorId: 'u1', targetId: 'x'),
      checkLeave(team, memberId: 'x'),
      checkLeave(team, memberId: 'u1'),
      checkLeave([_m('u1', WorkspaceRole.owner)], memberId: 'u1'),
      checkRemoveMember(team, actorId: 'u1', targetId: 'x'),
      checkRemoveMember(team, actorId: 'u1', targetId: 'u1'),
      checkRemoveMember(team, actorId: 'x', targetId: 'u3'),
      checkRemoveMember(team, actorId: 'u5', targetId: 'u3'),
      checkDeleteWorkspace(role: WorkspaceRole.admin, workspaceName: 'A', typedName: 'A'),
      checkDeleteWorkspace(role: WorkspaceRole.owner, workspaceName: 'A', typedName: 'B'),
    ];
    final msgs = [for (final r in results) (r as RuleError).message];
    expect(msgs.toSet().length, greaterThanOrEqualTo(10));
    for (final m in msgs) {
      expect(vi.errMsg(m), m);
      expect(en.errMsg(m), isNot(m), reason: m);
      expect(ja.errMsg(m), isNot(m), reason: m);
    }
  });

  test('ba tệp không còn chuỗi có dấu ngoài chú thích', () {
    final diacritic = RegExp(r"'[^'\n]*[àáảãạăắằẳẵặâấầẩẫậèéẻẽẹêếềểễệìíỉĩịòóỏõọôốồổỗộơớờởỡợùúủũụưứừửữựỳýỷỹỵđ][^'\n]*'", caseSensitive: false);
    for (final p in ['lib/data/rules/workspace_rules.dart', 'lib/data/providers/calendar_providers.dart', 'lib/data/providers/tasks_providers.dart']) {
      final code = [for (final l in File(p).readAsLinesSync()) if (!l.trimLeft().startsWith('//')) l.replaceAll(RegExp(r'//.*'), '')].join('\n');
      expect(diacritic.hasMatch(code), isFalse, reason: p);
    }
  });
}
