import 'package:best_note/data/settings/notes_prefs.dart';
import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:flutter_test/flutter_test.dart';

/// SCR-SET-NOTES: cài đặt trình soạn thảo, lưu theo tài khoản.
void main() {
  test('mặc định khớp prototype', () {
    final p = readNotesPrefs(const ScopedValues());
    expect((p.fontScale, p.lineHeight, p.autoChecklist, p.spell, p.openLast, p.folderId), (100, 165, true, true, false, ''));
  });

  test('đặt rồi đọc lại; đặt về mặc định thì bỏ khỏi dữ liệu lưu', () {
    var v = const ScopedValues().set(defNotesFontScale, 115).set(defNotesAutoChecklist, false).set(defNotesOpenLast, true);
    final p = readNotesPrefs(v);
    expect((p.fontScale, p.autoChecklist, p.openLast), (115, false, true));
    v = v.set(defNotesFontScale, 100);
    expect(v.raw.containsKey('account:notes_font_scale'), isFalse);
  });

  test('giá trị ngoài danh sách lựa chọn bị đưa về mặc định', () {
    final v = ScopedValues({'account:notes_font_scale': 999, 'account:notes_line_height': 3});
    final p = readNotesPrefs(v);
    expect((p.fontScale, p.lineHeight), (100, 165));
    expect(normalizeNotesFontScale(115), 115);
    expect(normalizeNotesFontScale('x'), 100);
    expect(normalizeNotesLineHeight(190), 190);
  });

  test('thư mục mặc định không còn tồn tại thì về "Không có"', () {
    final v = const ScopedValues().set(defNotesFolder, 'f9');
    expect(readNotesPrefs(v, knownFolderIds: {'f1', 'f2'}).folderId, '');
    expect(readNotesPrefs(v, knownFolderIds: {'f9'}).folderId, 'f9');
    expect(readNotesPrefs(v).folderId, 'f9', reason: 'chưa biết danh sách thư mục thì giữ nguyên');
  });

  test('thuộc phạm vi tài khoản và có trong danh sách cài đặt', () {
    for (final d in [defNotesFontScale, defNotesLineHeight, defNotesAutoChecklist, defNotesSpell, defNotesOpenLast, defNotesFolder]) {
      expect(d.scope, SettingScope.account, reason: d.id);
      expect(settingDefs, contains(d));
    }
  });

  group('checklistPreview (gõ "[]" tự thành checklist)', () {
    const text = '[] Gửi báo giá\n[x] Đặt phòng họp\nGhi chú thường\n[ ] Cách\n[X] Hoa';
    test('bật: dòng bắt đầu bằng [] / [ ] / [x] thành việc', () {
      final r = checklistPreview(text, enabled: true);
      expect(r.map((e) => (e.isTask, e.done, e.text)).toList(), [(true, false, 'Gửi báo giá'), (true, true, 'Đặt phòng họp'), (false, false, 'Ghi chú thường'), (true, false, 'Cách'), (true, true, 'Hoa')]);
    });
    test('tắt: giữ nguyên là chữ thường', () {
      final r = checklistPreview(text, enabled: false);
      expect(r.every((e) => !e.isTask), isTrue);
      expect(r.first.text, '[] Gửi báo giá');
    });
    test('rỗng thì rỗng', () => expect(checklistPreview('', enabled: true), isEmpty));
  });
}
