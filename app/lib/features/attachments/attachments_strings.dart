import '../../core/utils/attachment_rules.dart';

/// Chuỗi của màn Tệp đính kèm (SCR-NOTE-ATTACH) và ảnh trong ghi chú (SCR-NOTE-IMAGE). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class AttachmentStrings {
  static const title = 'Tệp đính kèm';
  static const back = 'Quay lại';
  static const add = 'Thêm tệp';
  static const offline = 'Ngoại tuyến — tệp mới xếp hàng, tự tải lên khi có mạng';
  static const limits = 'Tối đa 25 MB mỗi tệp · PDF, Word, Excel, PowerPoint, ảnh, văn bản.';
  static const viewOnly = 'Bạn chỉ có quyền xem: xem được tệp, không thêm hay gỡ.';
  static const emptyTitle = 'Chưa có tệp đính kèm';
  static const emptyText = 'Đính kèm PDF, Word, Excel, ảnh… để cả team cùng xem (tối đa 25 MB mỗi tệp).';
  static const emptyViewOnly = 'Ghi chú này chưa có tệp đính kèm.';
  static const errorTitle = 'Chưa tải được tệp đính kèm';
  static const retry = 'Thử lại';
  static const waiting = 'Chờ mạng để tải lên';
  static const failed = 'Tải lên thất bại — ghi chú không bị ảnh hưởng';
  static const remove = 'Gỡ tệp';
  static const pickerUnavailable = 'Chọn tệp chưa khả dụng trên bản này.';
  static const noteFallback = 'Ghi chú';

  static String count(int n, String size) => n == 0 ? 'Chưa có tệp' : '$n tệp · $size';
  static String removeLabel(String name) => 'Gỡ tệp $name';
  static String retryLabel(String name) => 'Thử lại tải lên $name';

  static String problem(AttachmentProblem p, String name) => switch (p) {
        AttachmentProblem.tooLarge => 'Tệp “$name” quá lớn: tối đa 25 MB mỗi tệp.',
        AttachmentProblem.typeNotAllowed => 'Loại tệp “$name” chưa được hỗ trợ. Hãy chọn PDF, Word, Excel, PowerPoint, ảnh hoặc văn bản.',
        AttachmentProblem.empty => 'Tệp “$name” đang trống (0 byte).',
        AttachmentProblem.badName => 'Tên tệp không hợp lệ. Đổi tên rồi thử lại.',
      };
}

/// Chuỗi của màn Ảnh trong ghi chú (SCR-NOTE-IMAGE).
abstract final class ImageStrings {
  static const title = 'Ảnh trong ghi chú';
  static const library = 'Thư viện';
  static const camera = 'Chụp ảnh';
  static const offline = 'Ngoại tuyến — ảnh hiện trên máy bạn, người khác thấy sau khi tải lên';
  static const hint = 'Chạm ảnh để xem toàn màn hình · nhấn đúp hoặc chụm hai ngón để phóng.';
  static const viewOnly = 'Bạn chỉ có quyền xem: xem được ảnh nhưng không thêm hay xóa.';
  static const emptyTitle = 'Chưa có ảnh nào';
  static const emptyText = 'Thêm ảnh từ thư viện hoặc chụp mới để cả team cùng xem (tối đa 25 MB mỗi ảnh).';
  static const emptyViewOnly = 'Ghi chú này chưa có ảnh.';
  static const errorTitle = 'Chưa tải được ảnh';
  static const permTitle = 'Cần quyền truy cập máy ảnh và ảnh';
  static const permText = 'Team Notes chỉ dùng máy ảnh và thư viện khi bạn chèn ảnh vào ghi chú. Ảnh không được tải lên nếu bạn không chèn. Bật quyền trong Cài đặt hệ thống rồi quay lại — ghi chú của bạn vẫn nguyên.';
  static const later = 'Để sau';
  static const openSettings = 'Mở Cài đặt';
  static const settingsHint = 'Hãy bật quyền máy ảnh và ảnh trong Cài đặt hệ thống.';
  static const pickerUnavailable = 'Chọn ảnh chưa khả dụng trên bản này.';
  static const deleted = 'Đã xóa ảnh khỏi ghi chú';
  static const close = 'Đóng';
  static const prev = 'Ảnh trước';
  static const next = 'Ảnh sau';
  static const zoomIn = 'Phóng to';
  static const zoomOut = 'Thu nhỏ';
  static const delete = 'Xóa ảnh khỏi ghi chú';

  static String count(int n) => '$n ảnh';
  static String position(int i, int n) => '$i/$n';
  static String zoom(double z) => '${(z * 100).round()}%';
  static String open(String name) => 'Xem ảnh $name';
  static String notImage(String name) => 'Chỉ thêm được ảnh ở đây: “$name” không phải ảnh.';
}
