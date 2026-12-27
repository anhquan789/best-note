import '../../core/utils/zoned_time.dart';
import '../../core/state/prefs.dart';
import '../../core/state/now.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../errors/err_code.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/calendar_dates.dart';
import '../../core/utils/ids.dart';
import '../../core/utils/text_fold.dart';
import '../repositories/note_documents_repository.dart';
import '../meeting/nearest_occurrence.dart';
import '../meeting/event_note_series.dart';
import '../meeting/meeting_notes.dart';
import '../models/calendar_event.dart';
import '../models/note_document.dart';
import '../repositories/calendar_repository.dart' show CalendarException;
import 'database_providers.dart' show inLocalTransaction, localWriteTickProvider;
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
    return seriesSessions(event, links, viewerTz: tz, nowUtc: utcFromWall(viewerWall(ref.watch(clockProvider)(), ref.watch(profileTzProvider)), tz));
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

/// Ghi nhiều bước của ghi chú gắn sự kiện trong một giao dịch. Hỏng ở bất kỳ bước nào, kể cả lúc hoàn tất (hết chỗ), thì màn hình đọc lại
/// dữ liệu thật (các bước trước đã hiện lên rồi mới bị hoàn lại) và lỗi luôn là [CalendarException] để nơi gọi báo được.
Future<T> noteLinkTransaction<T>(Ref ref, Future<T> Function() body) async {
  final release = _holdLinkState(ref);
  try {
    return await inLocalTransaction(ref, body);
  } catch (e) {
    ref.invalidate(eventNotesProvider);
    ref.read(localWriteTickProvider.notifier).bump(); // lịch đọc lại lặng lẽ, không nháy
    throw e is CalendarException ? e : CalendarException(failCode(e, ErrCode.noteLinkFailed).msg);
  } finally {
    release();
  }
}

/// Lịch và liên kết tự hủy khi không màn nào xem: giữ sống trong lúc ghi, để người dùng rời trang giữa chừng thì việc ghi vẫn xong.
void Function() _holdLinkState(Ref ref) {
  final calendar = ref.listen(calendarProvider, (_, _) {}), links = ref.listen(eventNotesProvider, (_, _) {});
  return () {
    calendar.close();
    links.close();
  };
}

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
      final release = _holdLinkState(ref);
      try {
        previous = await docs.load(prevId);
      } catch (_) {
        previous = null; // không đọc được buổi trước thì vẫn tạo tờ mới, chỉ không mang việc sang
      } finally {
        release();
      }
    }
    final record = buildMeetingNote(base, occurrenceStartUtc: occurrence, previous: previous, newId: newUuid, now: ref.read(clockProvider)(), actorId: ref.read(meIdProvider));
    return noteLinkTransaction(ref, () async {
      final NoteDocument saved;
      try {
        saved = await docs.create(record.doc.copyWith(revision: 0));
      } catch (e) {
        throw CalendarException(failCode(e, ErrCode.noteSaveRetryOnline).msg);
      }
      try {
        await ref.read(eventNotesProvider.notifier).link(EventNoteLink(eventId: eventId, occurrenceStartUtc: occurrence, noteId: saved.id));
      } catch (e) {
        try {
          await docs.discard(saved.id);
        } catch (_) {}
        throw e is CalendarException ? e : CalendarException(failCode(e, ErrCode.noteLinkFailed).msg);
      }
      return saved.id;
    });
  },
  dependencies: [calendarProvider, eventNotesProvider],
);

/// Ghi chú của sự kiện đã xóa: giữ làm ghi chú độc lập (gỡ liên kết cũ, không động tới nội dung).
final keepNoteStandaloneProvider = Provider<Future<void> Function(String noteId)>(
  (ref) => (noteId) => ref.read(eventNotesProvider.notifier).unlinkNote(noteId),
  dependencies: [eventNotesProvider],
);

/// Số lần dựng danh sách gắn lại (để test khẳng định gõ tìm không dựng lại).
@visibleForTesting
int attachCandidateBuilds = 0;

/// Các sự kiện trong máy chưa có ghi chú (sự kiện lặp: chưa có tờ cả chuỗi), gần hôm nay trước, kèm ngày và tên đã bỏ dấu để tìm;
/// null khi chưa đọc xong. Tính một lần cho mỗi bộ dữ liệu vì trải chuỗi lặp tốn thời gian (Q302).
final attachCandidatesProvider = Provider.autoDispose<List<({CalendarEvent event, DateTime day, String folded})>?>(
  (ref) {
    final events = ref.watch(searchableEventsProvider).asData?.value;
    if (events == null) return null;
    attachCandidateBuilds++;
    final links = ref.watch(eventNotesProvider).asData?.value ?? const <EventNoteLink>[];
    final tz = ref.watch(viewerTzProvider);
    final today = dayOf(viewerWall(ref.watch(clockProvider)(), ref.watch(profileTzProvider)));
    return [
      for (final e in events)
        if (e.isRecurring ? seriesNoteFor(links, e.id) == null : e.noteId.isEmpty) (event: e, day: occurrenceDay(nearestOccurrence(e, today, tz), tz), folded: foldText(e.title).text),
    ]..sort((a, b) {
        final c = a.day.difference(today).abs().compareTo(b.day.difference(today).abs());
        return c != 0 ? c : a.event.title.compareTo(b.event.title);
      });
  },
  dependencies: [searchableEventsProvider, eventNotesProvider, viewerTzProvider],
);

/// Gắn ghi chú của sự kiện đã xóa vào [eventId] khác: sự kiện lặp → tờ của cả chuỗi; không lặp → tờ đơn của sự kiện. Mỗi sự kiện/chuỗi chỉ một tờ nên bị từ chối nếu đã có.
typedef AttachNoteToEvent = Future<void> Function(String noteId, String eventId);

final attachNoteToEventProvider = Provider<AttachNoteToEvent>(
  (ref) => (noteId, eventId) async {
    if (!ref.read(currentRoleProvider).canEdit) throw CalendarException(ErrCode.noPermAttachNote.msg);
    final base = await ref.read(calendarProvider.notifier).require(eventId);
    if (base == null) throw CalendarException(ErrCode.eventNotFound.msg);
    final links = ref.read(eventNotesProvider).asData?.value ?? const <EventNoteLink>[];
    final taken = base.isRecurring ? seriesNoteFor(links, eventId) != null : base.noteId.isNotEmpty;
    if (taken) throw CalendarException(ErrCode.eventHasNote.msg);
    // Gỡ rồi gắn là một việc: không gắn được thì liên kết cũ phải còn (Q327).
    await noteLinkTransaction(ref, () async {
      await ref.read(eventNotesProvider.notifier).unlinkNote(noteId);
      if (base.isRecurring) {
        await ref.read(eventNotesProvider.notifier).link(EventNoteLink(eventId: eventId, occurrenceStartUtc: null, noteId: noteId));
      } else {
        await ref.read(calendarProvider.notifier).edit(base.copyWith(noteId: noteId));
      }
    });
  },
  dependencies: [calendarProvider, eventNotesProvider],
);

/// Nội dung một ghi chú để xem cạnh ghi chú đang mở (SCR-EVN-PREVIOUS); lỗi đọc được báo qua AsyncError.
final noteDocumentProvider = FutureProvider.autoDispose.family<NoteDocument, String>(
  (ref, id) => ref.read(noteDocumentsRepositoryProvider).load(id),
  retry: (_, _) => null,
  dependencies: [noteDocumentsRepositoryProvider],
);

/// Tạo "tờ họp" cho cả sự kiện [eventId] (sự kiện lặp: ghi chú của cả chuỗi) và gắn vào sự kiện; trả mã ghi chú. Hai lần ghi nằm trong một giao dịch.
final createEventNoteProvider = Provider<Future<String> Function(String eventId)>(
  (ref) => (eventId) async {
    if (!ref.read(currentRoleProvider).canEdit) throw CalendarException(ErrCode.noPermMeetingNote.msg);
    final base = ref.read(calendarProvider).asData?.value.eventById(eventId);
    if (base == null) throw CalendarException(ErrCode.eventNotFoundDeleted.msg);
    final docs = ref.read(noteDocumentsRepositoryProvider);
    final record = buildMeetingNote(base, occurrenceStartUtc: null, newId: newUuid, now: ref.read(clockProvider)(), actorId: ref.read(meIdProvider));
    return noteLinkTransaction(ref, () async {
      final NoteDocument saved;
      try {
        saved = await docs.create(record.doc.copyWith(revision: 0));
      } on DocumentException catch (e) {
        throw CalendarException(e.message); // giữ đúng câu của kho ghi chú
      }
      try {
        await ref.read(calendarProvider.notifier).edit(base.copyWith(noteId: saved.id));
      } catch (_) {
        // Bản giả không có giao dịch: bỏ ghi chú vừa tạo để không còn ghi chú mồ côi.
        try {
          await docs.discard(saved.id);
        } catch (_) {}
        rethrow;
      }
      return saved.id;
    });
  },
  dependencies: [calendarProvider, eventNotesProvider],
);
