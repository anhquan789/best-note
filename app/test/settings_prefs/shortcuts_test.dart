import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/settings/shortcuts.dart';
import 'package:flutter_test/flutter_test.dart';

/// SCR-SET-SHORTCUTS: phím tắt iPad.
void main() {
  test('không có hai phím tắt trùng tổ hợp', () {
    final seen = <String>{};
    for (final d in shortcutDefs) {
      expect(seen.add('${d.key}|${d.shift}'), isTrue, reason: 'trùng ${d.id}');
    }
  });

  test('mã định danh không trùng và mọi phím tắt đều dùng ⌘', () {
    expect({for (final d in shortcutDefs) d.id}.length, shortcutDefs.length);
    expect(shortcutLabel(shortcutDefs.first).startsWith('⌘'), isTrue);
  });

  test('có đủ các phím tắt của prototype', () {
    final ids = shortcutDefs.map((d) => d.id).toSet();
    expect(ids, containsAll(['new', 'quick', 'search', 'today', 'prev', 'next', 'viewDay', 'viewWeek', 'viewMonth', 'newEvent', 'bold', 'italic', 'underline', 'undo', 'redo', 'settings', 'back']));
  });

  test('nhãn hiển thị', () {
    expect(shortcutLabel(shortcutFor('new')!), '⌘N');
    expect(shortcutLabel(shortcutFor('quick')!), '⌘⇧N');
    expect(shortcutLabel(shortcutFor('prev')!), '⌘←');
    expect(shortcutLabel(shortcutFor('settings')!), '⌘,');
  });

  group('matchShortcut', () {
    test('⌘N tạo ghi chú, ⌘⇧N ghi chú nhanh', () {
      expect(matchShortcut(key: 'n', meta: true, shift: false)!.id, 'new');
      expect(matchShortcut(key: 'N', meta: true, shift: true)!.id, 'quick');
    });
    test('thiếu ⌘ thì không khớp; phím không có thì null', () {
      expect(matchShortcut(key: 'n', meta: false, shift: false), isNull);
      expect(matchShortcut(key: 'q', meta: true, shift: false), isNull);
    });
    test('⇧ thừa thì không khớp phím tắt không dùng ⇧', () => expect(matchShortcut(key: 'f', meta: true, shift: true), isNull));
  });

  group('quyền', () {
    test('Người xem/bình luận không chạy được phím tắt sửa', () {
      for (final r in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
        expect(canRunShortcut(shortcutFor('new')!, r), isFalse, reason: '$r');
        expect(canRunShortcut(shortcutFor('bold')!, r), isFalse);
        expect(canRunShortcut(shortcutFor('search')!, r), isTrue);
        expect(canRunShortcut(shortcutFor('today')!, r), isTrue);
      }
    });
    test('Người chỉnh sửa chạy được tất cả', () {
      for (final d in shortcutDefs) {
        expect(canRunShortcut(d, WorkspaceRole.editor), isTrue, reason: d.id);
      }
    });
  });

  test('nhóm theo thứ tự: Ghi chú, Lịch, Khi soạn, Chung và đủ mọi phím tắt', () {
    final g = shortcutGroups();
    expect(g.map((e) => e.group).toList(), [ShortcutGroup.notes, ShortcutGroup.calendar, ShortcutGroup.editing, ShortcutGroup.general]);
    expect(g.expand((e) => e.items).length, shortcutDefs.length);
  });
}
