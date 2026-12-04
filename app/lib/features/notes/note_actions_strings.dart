/// Chuỗi của bảng thao tác ghi chú (SCR-NOTE-ACTIONS). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class NoteActionStrings {
  static const pin = 'Ghim';
  static const unpin = 'Bỏ ghim';
  static const pinSub = 'Chỉ bạn thấy ghim này';
  static const moveFolder = 'Di chuyển vào thư mục';
  static const noFolder = 'Không thư mục';
  static const addTags = 'Gắn thẻ';
  static const noTags = 'Chưa có thẻ';
  static const duplicate = 'Nhân đôi';
  static const duplicateSub = 'Tạo bản sao để sửa riêng';
  static const delete = 'Xóa';
  static const deleteSub = 'Vào thùng rác, hoàn tác được';
  static const lockedHint = 'Bạn chỉ có quyền xem nên Di chuyển, Gắn thẻ, Nhân đôi và Xóa bị khóa. Ghim vẫn dùng được.';
  static const tagsTitle = 'Gắn thẻ';
  static const folderTitle = 'Di chuyển vào thư mục';
  static const done = 'Xong';
  static const undo = 'Hoàn tác';

  static const toastPinned = 'Đã ghim — chỉ bạn thấy';
  static const toastUnpinned = 'Đã bỏ ghim';
  static const toastPinLimit = 'Đã ghim đủ 5 ghi chú. Bỏ ghim một ghi chú để ghim thêm.';
  static const toastOutOfFolder = 'Đã chuyển ra ngoài thư mục';
  static String toastMoved(String folder) => 'Đã chuyển vào “$folder”';
  static const toastTags = 'Đã cập nhật thẻ';
  static const toastDuplicated = 'Đã nhân đôi ghi chú';
  static const toastTrashed = 'Đã chuyển vào thùng rác';
  static const toastFailed = 'Chưa thực hiện được. Thử lại sau.';

  static String semanticsMore(String title) => 'Thao tác ghi chú: $title';
  static String semanticsLocked(String label) => '$label (bị khóa vì chỉ có quyền xem)';
}
