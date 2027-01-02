import 'package:best_note/core/utils/note_style.dart';
import 'package:best_note/core/widgets/app_icon.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mọi biểu tượng chọn được đều có trong AppIcon, không trùng, mặc định nằm trong danh sách', () {
    expect(noteIcons.toSet().length, noteIcons.length);
    for (final i in noteIcons) {
      expect(AppIcon.names, contains(i), reason: i);
    }
    expect(noteIcons, contains(defaultNoteIcon));
    expect(noteColorCount, 8);
  });

  group('normalizeNoteStyle', () {
    test('giữ nguyên giá trị hợp lệ', () {
      expect(normalizeNoteStyle(3, 'star'), const NoteStyle(colorIndex: 3, icon: 'star'));
      expect(normalizeNoteStyle(7, 'globe'), const NoteStyle(colorIndex: 7, icon: 'globe'));
    });
    test('màu ngoài khoảng về 0', () {
      expect(normalizeNoteStyle(-1, 'star').colorIndex, 0);
      expect(normalizeNoteStyle(8, 'star').colorIndex, 0);
      expect(normalizeNoteStyle(99, 'star').colorIndex, 0);
    });
    test('biểu tượng rỗng hoặc lạ về mặc định', () {
      expect(normalizeNoteStyle(1, '').icon, defaultNoteIcon);
      expect(normalizeNoteStyle(1, 'khong-co').icon, defaultNoteIcon);
    });
    test('bằng nhau theo giá trị', () {
      expect(const NoteStyle(colorIndex: 1, icon: 'tag'), const NoteStyle(colorIndex: 1, icon: 'tag'));
      expect(const NoteStyle(colorIndex: 1, icon: 'tag').hashCode, const NoteStyle(colorIndex: 1, icon: 'tag').hashCode);
      expect(const NoteStyle(colorIndex: 1, icon: 'tag') == const NoteStyle(colorIndex: 2, icon: 'tag'), isFalse);
    });
  });
}
