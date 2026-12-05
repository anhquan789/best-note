/// Chuỗi của bảng thao tác ghi chú (SCR-NOTE-ACTIONS). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class NoteActionStrings {
  static const pin = 'Ghim';
  static const unpin = 'Bỏ ghim';
  static const pinSub = 'Chỉ bạn thấy ghim này';
  static const moveFolder = 'Di chuyển vào thư mục';
  static const noFolder = 'Không thư mục';
  static const addTags = 'Gắn thẻ';
  static const noTags = 'Chưa có thẻ';
  static const lockedPreview = 'Ghi chú đã khóa';
  static String lockedLabel(String title) => '$title, đã khóa';
  static const style = 'Màu và biểu tượng';
  static const styleSub = 'Hiện ở danh sách và thẻ ghi chú';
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

/// Chuỗi của màn Ghim và Gần đây (SCR-NOTE-PINNED).
abstract final class PinnedStrings {
  static const title = 'Ghim và Gần đây';
  static const back = 'Quay lại';
  static const pinned = 'Đã ghim';
  static const recent = 'Mở gần đây';
  static const all = 'Tất cả ghi chú';
  static const nonePinned = 'Chưa ghim ghi chú nào.';
  static const hint = 'Chạm biểu tượng ghim trên thẻ để ghim hoặc bỏ ghim. Ghim tối đa 5 ghi chú.';
  static const emptyTitle = 'Chưa có ghi chú nào gần đây';
  static const emptyText = 'Các ghi chú bạn mở sẽ hiện ở đây để quay lại nhanh.';
  static const emptyAction = 'Về danh sách';
  static const toastPinned = 'Đã ghim';
  static const errorTitle = 'Chưa tải được ghi chú';
  static const retry = 'Thử lại';
  static String pinLabel(bool on, String title) => '${on ? 'Bỏ ghim' : 'Ghim'} $title';
  static String openLabel(String title) => 'Mở ghi chú $title';
}

/// Chuỗi của Ghi chú nhanh (SCR-NOTE-QUICK).
abstract final class QuickStrings {
  static const title = 'Ghi chú nhanh';
  static const close = 'Đóng';
  static const closeKept = 'Đã giữ nội dung cho lần sau';
  static const expand = 'Mở rộng';
  static const offline = 'Ngoại tuyến — lưu trên máy, đồng bộ khi có mạng';
  static const hint = 'Gõ ý tưởng, địa chỉ, lời nhắc…';
  static const field = 'Nội dung ghi chú nhanh';
  static const folderChip = 'Ghi chú nhanh';
  static const saving = 'Đang lưu…';
  static const saved = 'Đã lưu tự động';
  static const task = '☐ Công việc';
  static const time = 'Giờ';
  static const date = 'Ngày';
  static const bullet = '• Gạch đầu dòng';
  static const clear = 'Xóa nội dung';
  static const cleared = 'Đã xóa nội dung';
  static const save = 'Lưu';
  static const saveFailed = 'Chưa lưu được. Nội dung vẫn được giữ.';
  static const doneTitle = 'Đã lưu';
  static const doneToast = 'Đã lưu ghi chú nhanh';
  static const syncLater = 'Sẽ đồng bộ khi có mạng.';
  static const again = 'Ghi thêm';
  static const openNote = 'Mở ghi chú để sửa tiếp';
  static const finish = 'Xong';
  static const blockedTitle = 'Không gian này chỉ cho xem';
  static const blockedText = 'Bạn chỉ có quyền xem nên chưa thể ghi nhanh. Hãy nhờ quản trị viên cấp quyền sửa.';
  static const backToList = 'Về danh sách';
  static String stats(int chars, int words) => '$chars ký tự · $words từ';
  static String savedIn(String first) => '“$first”';
}
