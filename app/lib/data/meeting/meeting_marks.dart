// Dấu ghi chú họp trên lịch và bộ lọc có/chưa có ghi chú (SCR-MEET-MARKS, Gói WP-10). Logic thuần.
import '../models/calendar_event.dart';
import 'meeting_notes.dart';

/// [hasNote] đã có ghi chú; [missed] đã họp xong mà chưa ghi; [upcoming] chưa/đang họp và chưa có ghi chú.
enum MeetingMark { hasNote, missed, upcoming }

enum MeetingFilter { all, withNote, withoutNote }

/// Một cuộc họp (một lần xảy ra của sự kiện có giờ) trên lịch của người xem.
class MeetingEntry {
  const MeetingEntry({required this.event, required this.day, required this.noteId, required this.mark, this.openTasks = 0, this.preview = ''});

  /// Bản của đúng lần xảy ra (`isOccurrence` với sự kiện lặp).
  final CalendarEvent event;

  /// Ngày bắt đầu trên lịch của người xem (giờ tường, 00:00).
  final DateTime day;
  final String? noteId;
  final MeetingMark mark;

  /// Số việc chưa xong gắn với ghi chú; 0 nếu không có ghi chú.
  final int openTasks;

  /// Trích đoạn đầu của ghi chú (rỗng nếu không có).
  final String preview;
}

class MeetingCounts {
  const MeetingCounts({required this.all, required this.withNote, required this.withoutNote});
  final int all, withNote, withoutNote;
}

/// Các cuộc họp (sự kiện CÓ GIỜ, kể cả từng lần của sự kiện lặp, bỏ các lần đã loại) bắt đầu trong các ngày [fromDay]..[toDay] (bao gồm,
/// lịch của người xem [tz]), theo thứ tự thời gian rồi theo mã. Sự kiện cả ngày không phải cuộc họp.
/// Ghi chú của một lần xảy ra: sự kiện lặp → liên kết đúng lần đó (ghi chú cả chuỗi KHÔNG đánh dấu từng lần); không lặp → `noteId` của sự kiện.
/// Đã họp xong = giờ kết thúc ≤ [nowUtc].
List<MeetingEntry> meetingEntries({
  required CalendarData data,
  required String tz,
  required List<EventNoteLink> links,
  required DateTime nowUtc,
  required DateTime fromDay,
  required DateTime toDay,
  Map<String, int> openTasksByNote = const {},
  Map<String, String> previewByNote = const {},
}) {
  final first = DateTime(fromDay.year, fromDay.month, fromDay.day), last = DateTime(toDay.year, toDay.month, toDay.day);
  if (last.isBefore(first)) return const [];
  final out = <MeetingEntry>[];
  for (final base in data.events) {
    if (base.allDay) continue;
    for (final e in base.occurrencesBetween(first, last, viewerTz: tz)) {
      final day = e.daySpan(tz).$1;
      if (day.isBefore(first) || day.isAfter(last)) continue;
      final noteId = base.isRecurring ? noteForOccurrence(links, base.id, e.startUtc!) : (base.noteId.isEmpty ? null : base.noteId);
      final MeetingMark mark;
      if (noteId != null) {
        mark = MeetingMark.hasNote;
      } else {
        mark = e.endUtc!.isAfter(nowUtc) ? MeetingMark.upcoming : MeetingMark.missed;
      }
      out.add(MeetingEntry(event: e, day: day, noteId: noteId, mark: mark, openTasks: noteId == null ? 0 : (openTasksByNote[noteId] ?? 0), preview: noteId == null ? '' : (previewByNote[noteId] ?? '')));
    }
  }
  out.sort((a, b) {
    final c = a.event.startUtc!.compareTo(b.event.startUtc!);
    return c != 0 ? c : a.event.id.compareTo(b.event.id);
  });
  return out;
}

/// Bộ lọc: [MeetingFilter.withNote] = có ghi chú; [MeetingFilter.withoutNote] = ĐÃ họp mà chưa ghi (cuộc họp sắp tới không tính).
List<MeetingEntry> applyMeetingFilter(List<MeetingEntry> all, MeetingFilter f) => switch (f) {
      MeetingFilter.all => List.of(all),
      MeetingFilter.withNote => [for (final e in all) if (e.mark == MeetingMark.hasNote) e],
      MeetingFilter.withoutNote => [for (final e in all) if (e.mark == MeetingMark.missed) e],
    };

MeetingCounts meetingCounts(List<MeetingEntry> all) => MeetingCounts(
      all: all.length,
      withNote: all.where((e) => e.mark == MeetingMark.hasNote).length,
      withoutNote: all.where((e) => e.mark == MeetingMark.missed).length,
    );
