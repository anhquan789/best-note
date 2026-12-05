import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../meeting/text_to_event.dart';
import '../models/calendar_event.dart';
import '../models/note_document.dart';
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

final meetingNoteEditProvider = Provider<MeetingNoteEdit>((ref) => (noteId, edit) => throw UnimplementedError());

/// Tạo sự kiện từ cụm ngày giờ nhận ra trong ghi chú (SCR-NOTE-TOEVENT).
typedef EventFromHit = Future<CalendarEvent> Function({required String title, required DateHit hit, required int minute, required Duration length, required int colorIndex});

final eventFromHitProvider = Provider<EventFromHit>((ref) => ({required title, required hit, required minute, required length, required colorIndex}) => throw UnimplementedError());
