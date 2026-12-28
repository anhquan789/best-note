import 'dart:convert';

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
List<OfflineItem> offlineItems(List<OutboxOp> ops, {String Function(String eventId)? titleOf, int? Function(String eventId)? colorOf, String fallbackTitle = ''}) {
  final events = [for (final o in ops) if (o.entity == 'event') o]..sort((a, b) => a.seq.compareTo(b.seq));
  return [
    for (final o in events)
      () {
        Map<String, Object?> p = const {};
        try {
          final d = jsonDecode(o.payload);
          if (d is Map<String, Object?>) p = d;
        } catch (_) {
          // Nội dung hỏng: vẫn hiện thao tác với tiêu đề dự phòng.
        }
        final fromPayload = p['title'];
        final known = (fromPayload is String && fromPayload.isNotEmpty) ? fromPayload : (titleOf?.call(o.entityId) ?? '');
        final color = p['colorIndex'] ?? colorOf?.call(o.entityId); // thao tác sửa chỉ mang trường đã đổi
        return OfflineItem(
          opId: o.opId,
          eventId: o.entityId,
          title: known.isEmpty ? fallbackTitle : known,
          kind: o.kind,
          at: o.createdAt,
          state: switch (o.status) { OutboxStatus.pending => OfflineItemState.waiting, OutboxStatus.conflict => OfflineItemState.conflict, OutboxStatus.rejected => OfflineItemState.rejected },
          colorIndex: color is int ? color : 0,
          error: o.status == OutboxStatus.rejected ? o.lastError : null,
        );
      }(),
  ];
}
