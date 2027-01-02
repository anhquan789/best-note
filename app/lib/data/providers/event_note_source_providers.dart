import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../meeting/event_note_source.dart';
import 'calendar_providers.dart';
import 'event_notes_providers.dart';

/// Ghi chú [noteId] thuộc sự kiện/lần họp nào (null nếu là ghi chú thường). Tự cập nhật khi sự kiện đổi (tên, giờ, người dự).
final eventNoteSourceProvider = Provider.autoDispose.family<EventNoteSource?, String>(
  (ref, noteId) {
    final data = ref.watch(calendarProvider).asData?.value;
    final events = data?.events;
    final links = ref.watch(eventNotesProvider).asData?.value;
    if (events == null || links == null) return null;
    final source = eventNoteSource(noteId, events, links, viewerTz: ref.watch(viewerTzProvider));
    if (source == null && data!.local) ref.watch(farNoteEventProvider(noteId)); // sự kiện ở xa: tìm trong máy, có thì danh sách tự thêm vào (Q299)
    return source;
  },
  dependencies: [calendarProvider, eventNotesProvider, farNoteEventProvider, viewerTzProvider],
);
