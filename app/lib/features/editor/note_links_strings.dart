/// Chuỗi của màn Liên kết giữa ghi chú (SCR-NOTE-BACKLINK). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class NoteLinksStrings {
  static const title = 'Liên kết giữa ghi chú';
  static const chip = 'Liên kết';
  static const back = 'Quay lại ghi chú';
  static const loadError = 'Không tải được liên kết';
  static const retry = 'Thử lại';
  static const outTitle = 'Liên kết trong ghi chú này';
  static const outEmpty = 'Ghi chú này chưa liên kết tới ghi chú nào. Thêm bằng nút bên dưới hoặc gõ [[Tên ghi chú]].';
  static const gone = 'Ghi chú không còn (đã xóa hoặc đổi tên)';
  static const add = 'Thêm liên kết';
  static const pickTitle = 'Chọn ghi chú để liên kết';
  static const pickEmpty = 'Chưa có ghi chú nào khác để liên kết.';
  static const added = 'Đã thêm liên kết vào cuối ghi chú';
  static const addFailed = 'Chưa thêm được liên kết. Thử lại sau.';
  static const viewOnly = 'Bạn chỉ có quyền xem hoặc bình luận nên không thêm được liên kết.';
  static const hint = 'Gõ [[Tên ghi chú]] trong ghi chú để liên kết. Ghi chú được nhắc sẽ hiện mục "Được nhắc ở".';
  static String backTitle(int n) => 'Được nhắc ở $n';
  static const backEmpty = 'Chưa có ghi chú nào nhắc tới ghi chú này.';
  static String open(String title) => 'Mở ghi chú $title';
  static String goneLabel(String title) => 'Liên kết tới $title: ghi chú không còn';
  static String backLabel(String title, String snippet) => 'Được nhắc ở $title: $snippet';
}
