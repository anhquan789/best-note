import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../meeting/text_to_event.dart';
import '../models/calendar_event.dart';
import '../models/note_document.dart';
import '../repositories/note_documents_repository.dart';
import 'calendar_providers.dart';
import 'editor_providers.dart';

/// Lỗi hiển thị được của chế độ họp.
class MeetingModeException implements Exception {
  const MeetingModeException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Sửa tài liệu ghi chú họp bằng [edit] rồi lưu; trả bản đã lưu.
typedef MeetingNoteEdit = Future<NoteDocument> Function(String noteId, NoteDocument Function(NoteDocument) edit);

final meetingNoteEditProvider = Provider<MeetingNoteEdit>((ref) => (noteId, edit) async {
  if (!ref.read(currentRoleProvider).canEdit) throw const MeetingModeException('Bạn không có quyền ghi vào ghi chú họp');
  final repo = ref.read(noteDocumentsRepositoryProvider);
  try {
    var current = await repo.load(noteId);
    // Xung đột: nạp bản của nơi khác rồi áp lại thay đổi (một lần), không lưu đè.
    for (var attempt = 0; attempt < 2; attempt++) {
      final next = edit(current);
      if (identical(next, current)) return current;
      try {
        return await repo.save(next);
      } on DocumentException catch (e) {
        if (!e.isConflict) rethrow;
        current = e.remote!;
      }
    }
    throw const MeetingModeException('Ghi chú vừa được sửa ở nơi khác. Hãy thử lại.');
  } on MeetingModeException {
    rethrow;
  } catch (_) {
    throw const MeetingModeException('Không lưu được. Thử lại khi có mạng.');
  }
});

/// Tạo sự kiện từ cụm ngày giờ nhận ra trong ghi chú (SCR-NOTE-TOEVENT).
typedef EventFromHit = Future<CalendarEvent> Function({required String title, required DateHit hit, required int minute, required Duration length, required int colorIndex});

final eventFromHitProvider = Provider<EventFromHit>((ref) => ({required title, required hit, required minute, required length, required colorIndex}) async {
  // calendarProvider tự hủy khi không ai xem: giữ sống trong lúc nạp và tạo.
  final keep = ref.listen(calendarProvider, (_, _) {});
  try {
    await ref.read(calendarProvider.future);
    final tz = ref.read(viewerTzProvider);
    final start = hitStartUtc(hit, tz, minute: minute);
    return await ref.read(calendarProvider.notifier).createTimed(title: title.trim(), startUtc: start, endUtc: start.add(length), tz: tz, colorIndex: colorIndex);
  } finally {
    keep.close();
  }
}, dependencies: [calendarProvider]);
