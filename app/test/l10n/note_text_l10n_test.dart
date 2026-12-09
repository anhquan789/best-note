import 'dart:ui';

import 'package:best_note/data/notes/note_views.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/note_text_l10n.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final vi = lookupAppLocalizations(const Locale('vi')),
      en = lookupAppLocalizations(const Locale('en')),
      ja = lookupAppLocalizations(const Locale('ja'));

  test(
    'nhãn thời gian của ghi chú: chỉ "Hôm qua" và thứ đổi theo ngôn ngữ',
    () {
      for (final t in ['14:05', '05/11', '05/11/2025']) {
        expect(
          (vi.noteTimeText(t), en.noteTimeText(t), ja.noteTimeText(t)),
          (t, t, t),
        );
      }
      expect(
        (
          vi.noteTimeText('Hôm qua'),
          en.noteTimeText('Hôm qua'),
          ja.noteTimeText('Hôm qua'),
        ),
        ('Hôm qua', 'Yesterday', '昨日'),
      );
      const wd = ['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'];
      expect([for (final w in wd) vi.noteTimeText(w)], wd);
      expect(
        [for (final w in wd) en.noteTimeText(w)],
        ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
      );
      expect(
        [for (final w in wd) ja.noteTimeText(w)],
        ['月', '火', '水', '木', '金', '土', '日'],
      );
    },
  );

  test('tên thư mục thông minh gợi ý đổi theo ngôn ngữ, thư mục của người dùng giữ nguyên', () {
    const todo = SmartFolder(
      id: 'sf-todo',
      name: 'Việc cần làm',
      icon: 'checklist',
      rules: [ChecklistRule()],
    );
    const week = SmartFolder(
      id: 'sf-week',
      name: 'Mới sửa tuần này',
      icon: 'clock',
      rules: [EditedWithinRule(7)],
    );
    const mine = SmartFolder(
      id: 'sf-1',
      name: 'Khách hàng Nhật',
      icon: 'folder',
      rules: [ChecklistRule()],
    );
    expect(
      (
        vi.smartFolderName(todo),
        en.smartFolderName(todo),
        ja.smartFolderName(todo),
      ),
      ('Việc cần làm', 'Tasks to do', 'やること'),
    );
    expect(
      (
        vi.smartFolderName(week),
        en.smartFolderName(week),
        ja.smartFolderName(week),
      ),
      ('Mới sửa tuần này', 'Edited this week', '今週編集'),
    );
    expect(ja.smartFolderName(mine), 'Khách hàng Nhật');
    expect(
      en.smartFolderName(
        const SmartFolder(
          id: 'sf-todo',
          name: 'Việc tôi đổi tên',
          icon: 'checklist',
          rules: [ChecklistRule()],
        ),
      ),
      'Việc tôi đổi tên',
    );
  });
}
