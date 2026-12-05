/// Chuỗi của màn Màu và biểu tượng ghi chú (SCR-NOTE-STYLE). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class NoteStyleStrings {
  static const title = 'Màu và biểu tượng';
  static const back = 'Quay lại';
  static const colorSection = 'Màu';
  static const iconSection = 'Biểu tượng';
  static const reset = 'Đặt lại';
  static const apply = 'Áp dụng';
  static const hint = 'Màu và biểu tượng hiện ở danh sách và thẻ ghi chú. Màu hiển thị đúng ở giao diện sáng và tối.';
  static const applied = 'Đã cập nhật màu và biểu tượng';
  static const failed = 'Không lưu được. Thử lại sau.';
  static const notFoundTitle = 'Không tìm thấy ghi chú';
  static const notFoundText = 'Ghi chú có thể đã bị xóa hoặc chuyển vào thùng rác.';
  static const loadError = 'Không mở được ghi chú';
  static const retry = 'Thử lại';
  static const noPermission = 'Chỉ người chỉnh sửa trở lên mới đổi được màu và biểu tượng.';
  static const colorNames = ['Xanh dương', 'Xanh lá', 'Cam', 'Hồng', 'Tím', 'Vàng', 'Đỏ', 'Xám'];
  static String colorLabel(int i) => 'Màu ${colorNames[i % colorNames.length]}';
  static const iconNames = {
    'note': 'Ghi chú',
    'star': 'Ngôi sao',
    'folder': 'Thư mục',
    'tag': 'Thẻ',
    'sparkle': 'Lấp lánh',
    'calendar': 'Lịch',
    'checklist': 'Danh sách việc',
    'flag': 'Cờ',
    'map_pin': 'Địa điểm',
    'mail': 'Thư',
    'image': 'Ảnh',
    'globe': 'Địa cầu',
  };
  static String iconLabel(String name) => 'Biểu tượng ${iconNames[name] ?? name}';
}
