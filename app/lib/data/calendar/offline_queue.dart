import '../db/outbox_op.dart';

/// Trạng thái hiển thị của một thay đổi lịch trong hàng đợi ngoại tuyến (SCR-CAL-OFFLINE, Gói WP-08).
enum OfflineItemState { waiting, conflict, rejected }

class OfflineItem {
  const OfflineItem({required this.opId, required this.eventId, required this.title, required this.kind, required this.at, required this.state, required this.colorIndex, this.error});
  final String opId, eventId, title;
  final OutboxKind kind;
  final DateTime at;
  final OfflineItemState state;
  final int colorIndex;
  final String? error;
}

/// Các thay đổi SỰ KIỆN trong hàng đợi gửi, theo thứ tự thực hiện (cũ trước). Bỏ qua mọi loại bản ghi khác.
/// Tiêu đề lấy từ nội dung thao tác; thao tác xóa không có nội dung nên tra [titleOf] (sự kiện đã biết), không có thì [fallbackTitle].
List<OfflineItem> offlineItems(List<OutboxOp> ops, {String Function(String eventId)? titleOf, String fallbackTitle = ''}) => throw UnimplementedError();
