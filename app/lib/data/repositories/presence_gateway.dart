import '../presence/presence.dart';

/// Cổng hiện diện: luồng những người đang mở một ghi chú. M3/M4: bản thật dùng Firestore/RTDB presence (có hạn dùng ngắn, tự xóa khi thoát).
abstract class PresenceGateway {
  Stream<List<PresenceEntry>> watch(String noteId);
}
