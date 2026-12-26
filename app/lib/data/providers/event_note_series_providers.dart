import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/err_code.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/ids.dart';
import '../../core/utils/zoned_time.dart';
import '../meeting/event_note_series.dart';
import '../meeting/meeting_notes.dart';
import '../models/note_document.dart';
import '../repositories/calendar_repository.dart' show CalendarException;
import 'calendar_providers.dart';
import 'editor_providers.dart';
import 'event_notes_providers.dart';
import 'members_providers.dart';

/// Các lần họp của chuỗi [eventId] (SCR-EVN-SERIES, SCR-MEET-SERIES); null khi lịch chưa tải hoặc không có sự kiện đó.
final seriesSessionsProvider = Provider.autoDispose.family<List<SeriesSession>?, String>(
  (ref, eventId) {
    final event = ref.watch(calendarProvider).asData?.value.eventById(eventId);
    final links = ref.watch(eventNotesProvider).asData?.value;
    if (event == null || links == null) return null;
    final tz = ref.watch(viewerTzProvider);
    return seriesSessions(event, links, viewerTz: tz, nowUtc: utcFromWall(ref.watch(clockProvider)(), tz));
  },
  dependencies: [calendarProvider, eventNotesProvider, viewerTzProvider],
);

/// Ghi chú gắn sự kiện còn, đã mất sự kiện (SCR-EVN-DELETED) hay không gắn gì.
final eventNoteLinkStateProvider = Provider.autoDispose.family<EventNoteLinkState, String>(
  (ref, noteId) {
    final data = ref.watch(calendarProvider).asData?.value;
    final events = data?.events;
    final links = ref.watch(eventNotesProvider).asData?.value;
    if (events == null || links == null) return EventNoteLinkState.none;
    final state = eventNoteLinkState(noteId, events, links);
    if (state != EventNoteLinkState.deleted || !data!.local) return state;
    // Không có trong danh sách đang nạp chưa phải là đã xóa: chỉ báo khi trong máy cũng không còn (Q299).
    return ref.watch(farNoteEventProvider(noteId)).value == false ? state : EventNoteLinkState.none;
  },
  dependencies: [calendarProvider, eventNotesProvider, farNoteEventProvider],
);

/// Tạo ghi chú cho MỘT lần họp [occurrence] của sự kiện [eventId] (mang việc chưa xong của buổi trước sang) và gắn vào đúng lần đó; trả mã ghi chú.
/// Lỗi lúc gắn thì bỏ ghi chú vừa tạo (không để ghi chú mồ côi). Cần quyền sửa.
typedef CreateSessionNote = Future<String> Function(String eventId, DateTime occurrence);

final createSessionNoteProvider = Provider<CreateSessionNote>(
  (ref) => (eventId, occurrence) async {
    if (!ref.read(currentRoleProvider).canEdit) throw CalendarException(ErrCode.noPermMeetingNote.msg);
    final base = ref.read(calendarProvider).asData?.value.eventById(eventId);
    if (base == null) throw CalendarException(ErrCode.eventNotFoundDeleted.msg);
    final docs = ref.read(noteDocumentsRepositoryProvider);
    final links = ref.read(eventNotesProvider).asData?.value ?? const <EventNoteLink>[];
    if (noteForOccurrence(links, eventId, occurrence) != null) throw CalendarException(ErrCode.occurrenceHasNote.msg);
    NoteDocument? previous;
    final prevId = previousOccurrenceNote(links, eventId, occurrence);
    if (prevId != null) {
      try {
        previous = await docs.load(prevId);
      } catch (_) {
        previous = null; // không đọc được buổi trước thì vẫn tạo tờ mới, chỉ không mang việc sang
      }
    }
    final record = buildMeetingNote(base, occurrenceStartUtc: occurrence, previous: previous, newId: newUuid, now: ref.read(clockProvider)(), actorId: ref.read(meIdProvider));
    final NoteDocument saved;
    try {
      saved = await docs.create(record.doc.copyWith(revision: 0));
    } catch (_) {
      throw CalendarException(ErrCode.noteSaveRetryOnline.msg);
    }
    try {
      await ref.read(eventNotesProvider.notifier).link(EventNoteLink(eventId: eventId, occurrenceStartUtc: occurrence, noteId: saved.id));
    } catch (e) {
      try {
        await docs.discard(saved.id);
      } catch (_) {}
      throw e is CalendarException ? e : CalendarException(ErrCode.noteLinkFailed.msg);
    }
    return saved.id;
  },
  dependencies: [calendarProvider, eventNotesProvider],
);

/// Ghi chú của sự kiện đã xóa: giữ làm ghi chú độc lập (gỡ liên kết cũ, không động tới nội dung).
final keepNoteStandaloneProvider = Provider<Future<void> Function(String noteId)>(
  (ref) => (noteId) => ref.read(eventNotesProvider.notifier).unlinkNote(noteId),
  dependencies: [eventNotesProvider],
);

/// Gắn ghi chú của sự kiện đã xóa vào [eventId] khác: sự kiện lặp → tờ của cả chuỗi; không lặp → tờ đơn của sự kiện. Mỗi sự kiện/chuỗi chỉ một tờ nên bị từ chối nếu đã có.
typedef AttachNoteToEvent = Future<void> Function(String noteId, String eventId);

final attachNoteToEventProvider = Provider<AttachNoteToEvent>(
  (ref) => (noteId, eventId) async {
    if (!ref.read(currentRoleProvider).canEdit) throw CalendarException(ErrCode.noPermAttachNote.msg);
    final base = ref.read(calendarProvider).asData?.value.eventById(eventId);
    if (base == null) throw CalendarException(ErrCode.eventNotFound.msg);
    final links = ref.read(eventNotesProvider).asData?.value ?? const <EventNoteLink>[];
    final taken = base.isRecurring ? seriesNoteFor(links, eventId) != null : base.noteId.isNotEmpty;
    if (taken) throw CalendarException(ErrCode.eventHasNote.msg);
    await ref.read(eventNotesProvider.notifier).unlinkNote(noteId);
    if (base.isRecurring) {
      await ref.read(eventNotesProvider.notifier).link(EventNoteLink(eventId: eventId, occurrenceStartUtc: null, noteId: noteId));
    } else {
      await ref.read(calendarProvider.notifier).edit(base.copyWith(noteId: noteId));
    }
  },
  dependencies: [calendarProvider, eventNotesProvider],
);

/// Nội dung một ghi chú để xem cạnh ghi chú đang mở (SCR-EVN-PREVIOUS); lỗi đọc được báo qua AsyncError.
final noteDocumentProvider = FutureProvider.autoDispose.family<NoteDocument, String>(
  (ref, id) => ref.read(noteDocumentsRepositoryProvider).load(id),
  retry: (_, _) => null,
  dependencies: [noteDocumentsRepositoryProvider],
);
