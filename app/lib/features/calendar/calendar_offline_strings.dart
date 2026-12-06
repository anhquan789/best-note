import '../../data/db/outbox_op.dart';
import '../../data/calendar/offline_queue.dart';

/// Chuỗi của màn Lịch khi ngoại tuyến (SCR-CAL-OFFLINE). TODO(i18n): chuyển sang ARB cùng bước i18n.
abstract final class CalendarOfflineStrings {
  static const title = 'Lịch khi ngoại tuyến';
  static const back = 'Quay lại';
  static const queue = 'Hàng đợi đồng bộ';
  static const deletedFallback = 'Sự kiện đã xóa';
  static const offlineHint = 'Hiện ngay trên lịch của bạn, gửi lên khi có mạng.';
  static const syncingHint = 'Bạn cứ dùng lịch bình thường.';
  static const okHint = 'Mọi thay đổi lịch đã được gửi.';
  static const empty = 'Không có thay đổi lịch nào đang chờ.';
  static const create = 'Tạo sự kiện (ngoại tuyến)';
  static const waitNetwork = 'Chờ có mạng';
  static const sending = 'Đang gửi…';
  static const syncNow = 'Đồng bộ ngay';
  static const viewOnly = 'Bạn chỉ có quyền xem nên không tạo được sự kiện khi ngoại tuyến.';
  static const foot = 'Thay đổi lưu trên máy, không mất khi tắt và mở lại app. Nếu người khác đã xóa sự kiện bạn sửa, app báo rõ và giữ nội dung của bạn.';
  static const syncing = 'Đang đồng bộ…';
  static const allSynced = 'Đã đồng bộ xong';

  static String offlinePill(int n) => 'Ngoại tuyến · $n thay đổi chờ đồng bộ';
  static String pendingPill(int n) => '$n thay đổi chờ đồng bộ';

  static String cache(DateTime from, DateTime to) {
    final range = from.year == to.year ? 'tháng ${from.month} – tháng ${to.month}/${to.year}' : 'tháng ${from.month}/${from.year} – tháng ${to.month}/${to.year}';
    return 'Dữ liệu đã tải trên máy: $range. Ngoài khoảng này báo “chưa có dữ liệu”.';
  }

  static String kind(OutboxKind k, String hm) {
    final label = switch (k) { OutboxKind.create => 'Tạo mới', OutboxKind.update => 'Đã sửa', OutboxKind.delete => 'Đã xóa' };
    return '$label · $hm';
  }

  static String state(OfflineItemState s) => switch (s) { OfflineItemState.waiting => 'Chờ đồng bộ', OfflineItemState.conflict => 'Cần gộp', OfflineItemState.rejected => 'Bị từ chối' };

  static String rejected(String? error) => 'Không áp dụng được${error == null || error.isEmpty ? '' : ': $error'}. Nội dung bạn nhập vẫn được giữ để xem hoặc sao chép.';
}
