// Màu và biểu tượng ghi chú (SCR-NOTE-STYLE, Gói WP-04). Logic thuần.

/// Số màu trong bảng màu theo token (`eventColors`, --c1..--c8).
const noteColorCount = 8;

/// Biểu tượng chọn được (khớp prototype), tên trong `AppIcon`.
const noteIcons = ['note', 'star', 'folder', 'tag', 'sparkle', 'calendar', 'checklist', 'flag', 'map_pin', 'mail', 'image', 'globe'];

/// Biểu tượng mặc định khi ghi chú chưa chọn (hoặc giá trị lạ từ máy chủ).
const defaultNoteIcon = 'note';

class NoteStyle {
  const NoteStyle({required this.colorIndex, required this.icon});
  final int colorIndex;
  final String icon;

  @override
  bool operator ==(Object other) => other is NoteStyle && other.colorIndex == colorIndex && other.icon == icon;

  @override
  int get hashCode => Object.hash(colorIndex, icon);
}

/// Đưa giá trị bất kỳ về kiểu hợp lệ: màu ngoài `0..noteColorCount-1` → 0; biểu tượng rỗng/lạ → [defaultNoteIcon].
NoteStyle normalizeNoteStyle(int colorIndex, String icon) => NoteStyle(
      colorIndex: colorIndex >= 0 && colorIndex < noteColorCount ? colorIndex : 0,
      icon: noteIcons.contains(icon) ? icon : defaultNoteIcon,
    );
