// coverage:ignore-file
// Chỉ khai báo giao diện (không có mã chạy lúc runtime); hành vi được kiểm bằng bộ hợp đồng chạy trên bản giả và bản Drift.
import '../meeting/meeting_notes.dart';

/// Kho gắn được cả lô tờ họp của các sự kiện VỪA TẠO trong một lượt (Q354).
abstract class BulkEventNoteImport {
  Future<void> linkImported(List<EventNoteLink> links);
}

/// Liên kết sự kiện ⇄ ghi chú (tờ họp), theo từng lần xảy ra hoặc cho cả chuỗi (`occurrenceStartUtc == null`).
abstract class EventNotesRepository {
  /// Mọi liên kết, thứ tự ổn định: theo sự kiện, tờ cả chuỗi trước rồi các lần theo thời gian.
  Future<List<EventNoteLink>> load();

  /// Gắn tờ: thay liên kết cũ của CÙNG (sự kiện, lần xảy ra — so theo thời điểm) thay vì nhân đôi.
  Future<void> link(EventNoteLink link);

  /// Xóa sự kiện: gỡ mọi liên kết của nó (giữ các ghi chú). Không có gì để gỡ thì không phải lỗi.
  Future<void> unlinkEvent(String eventId);

  /// Xóa ghi chú: gỡ mọi liên kết trỏ tới nó ở mọi sự kiện (sự kiện còn). Không có gì để gỡ thì không phải lỗi.
  Future<void> unlinkNote(String noteId);
}
