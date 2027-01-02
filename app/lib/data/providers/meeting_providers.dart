import '../../core/utils/zoned_time.dart';
import '../../core/state/prefs.dart';
import '../../core/state/now.dart';
import 'event_note_series_providers.dart' show noteLinkTransaction;
import 'note_lock_providers.dart';
import '../../core/state/today.dart';
import '../errors/err_code.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/guards.dart';
import '../../core/state/app_state.dart';
import '../../core/utils/ids.dart';
import '../meeting/meeting_marks.dart';
import '../meeting/meeting_notes.dart';
import '../meeting/meeting_search.dart';
import '../meeting/meeting_tasks.dart';
import '../models/note.dart';
import '../models/note_document.dart';
import '../repositories/calendar_repository.dart' show CalendarException;
import 'calendar_providers.dart';
import 'editor_providers.dart';
import 'event_notes_providers.dart';
import 'members_providers.dart';
import 'notes_providers.dart';
import 'tasks_providers.dart';

/// Số ngày trước/sau hôm nay của danh sách "Họp và ghi chú".
const meetingWindowDays = 14;

/// Các cuộc họp trong [meetingWindowDays] ngày quanh hôm nay kèm dấu ghi chú, số việc mở và trích đoạn ghi chú
/// (SCR-MEET-MARKS). Loading/lỗi theo dữ liệu lịch; liên kết/việc/ghi chú chưa tải thì coi như chưa có.
final meetingEntriesProvider = Provider.autoDispose<AsyncValue<List<MeetingEntry>>>(
  (ref) {
    final cal = ref.watch(calendarProvider);
    final data = cal.asData?.value;
    if (data == null) return cal.hasError ? AsyncError(cal.error!, cal.stackTrace ?? StackTrace.empty) : const AsyncLoading();
    final tz = ref.watch(viewerTzProvider);
    ref.watch(dayProvider); // sang ngày mới thì tính lại
    final now = viewerWall(ref.read(clockProvider)(), ref.watch(profileTzProvider));
    final today = DateTime(now.year, now.month, now.day);
    final links = ref.watch(eventNotesProvider).asData?.value ?? const <EventNoteLink>[];
    final open = <String, int>{};
    for (final t in ref.watch(tasksProvider).asData?.value.tasks ?? const []) {
      if (t.noteId.isNotEmpty && !t.done) open[t.noteId] = (open[t.noteId] ?? 0) + 1;
    }
    final preview = <String, String>{for (final n in ref.watch(notesProvider).asData?.value.notes ?? const <NoteItem>[]) n.id: n.preview};
    return AsyncData(meetingEntries(
      data: data,
      tz: tz,
      links: links,
      nowUtc: utcFromWall(now, tz),
      fromDay: DateTime(today.year, today.month, today.day - meetingWindowDays),
      toDay: DateTime(today.year, today.month, today.day + meetingWindowDays),
      openTasksByNote: open,
      previewByNote: preview,
    ));
  },
  dependencies: [calendarProvider, eventNotesProvider, tasksProvider, notesProvider, viewerTzProvider],
);

/// Ghi nhanh một cuộc họp: tạo ghi chú họp (khung chuẩn, nội dung vào mục "Ghi chú") và gắn vào đúng lần họp; trả mã ghi chú.
/// Ném `CalendarException` khi không có quyền sửa hoặc nội dung trống; lỗi lúc gắn thì bỏ ghi chú vừa tạo (không để ghi chú mồ côi).
typedef MeetingQuickNote = Future<String> Function(MeetingEntry entry, String text);

final meetingQuickNoteProvider = Provider<MeetingQuickNote>(
  (ref) => (entry, text) async {
    if (!ref.read(currentRoleProvider).canEdit) throw CalendarException(ErrCode.noPermMeetingNotes.msg);
    if (text.trim().isEmpty) throw CalendarException(ErrCode.writeOneLine.msg);
    final base = ref.read(calendarProvider).asData?.value.eventById(entry.event.id);
    if (base == null) throw CalendarException(ErrCode.eventNotFoundDeleted.msg);
    final occurrence = base.isRecurring ? entry.event.startUtc : null;
    final record = buildMeetingNote(base, occurrenceStartUtc: occurrence, newId: newUuid, now: ref.read(clockProvider)(), actorId: ref.read(meIdProvider));
    // Nội dung vào đoạn ngay sau đề mục "Ghi chú".
    final blocks = [...record.doc.blocks];
    final at = blocks.indexWhere((b) => b.kind == DocBlockKind.heading && b.text == 'Ghi chú');
    if (at >= 0 && at + 1 < blocks.length) blocks[at + 1] = blocks[at + 1].copyWith(text: text.trim());
    final docs = ref.read(noteDocumentsRepositoryProvider);
    return noteLinkTransaction(ref, () async {
      final NoteDocument saved;
      try {
        saved = await docs.create(record.doc.copyWith(blocks: blocks, revision: 0));
      } catch (e) {
        throw CalendarException(failCode(e, ErrCode.noteSaveRetryOnline).msg);
      }
      try {
        if (occurrence != null) {
          await ref.read(eventNotesProvider.notifier).link(EventNoteLink(eventId: base.id, occurrenceStartUtc: occurrence, noteId: saved.id));
        } else {
          await ref.read(calendarProvider.notifier).edit(base.copyWith(noteId: saved.id));
        }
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

/// Phạm vi tìm ghi chú họp và gom việc từ họp: các cuộc họp có ghi chú trong khoảng này quanh hôm nay.
const meetingSearchPastDays = 180;
const meetingSearchFutureDays = 30;

/// Các cuộc họp CÓ GHI CHÚ trong [meetingSearchPastDays] ngày trước tới [meetingSearchFutureDays] ngày sau (SCR-MEET-FIND, SCR-MEET-TODO).
final meetingNoteEntriesProvider = Provider.autoDispose<AsyncValue<List<MeetingEntry>>>(
  (ref) {
    final cal = ref.watch(calendarProvider);
    final data = cal.asData?.value;
    if (data == null) return cal.hasError ? AsyncError(cal.error!, cal.stackTrace ?? StackTrace.empty) : const AsyncLoading();
    final tz = ref.watch(viewerTzProvider);
    ref.watch(dayProvider); // sang ngày mới thì tính lại
    final now = viewerWall(ref.read(clockProvider)(), ref.watch(profileTzProvider));
    final today = DateTime(now.year, now.month, now.day);
    final links = ref.watch(eventNotesProvider).asData?.value ?? const <EventNoteLink>[];
    // Phạm vi này rộng hơn khoảng lịch đang nạp nên đọc mọi sự kiện trong máy; chưa đọc xong thì tạm dùng phần đã nạp (Q299).
    final known = data.local ? ref.watch(searchableEventsProvider).value : null;
    final all = meetingEntries(
      data: known == null ? data : data.copyWith(events: known),
      tz: tz,
      links: links,
      nowUtc: utcFromWall(now, tz),
      fromDay: DateTime(today.year, today.month, today.day - meetingSearchPastDays),
      toDay: DateTime(today.year, today.month, today.day + meetingSearchFutureDays),
    );
    return AsyncData([for (final e in all) if (e.mark == MeetingMark.hasNote) e]);
  },
  dependencies: [calendarProvider, searchableEventsProvider, eventNotesProvider, viewerTzProvider],
);

/// Ghi chú họp để tìm toàn văn: nội dung chữ thuần của từng ghi chú (bảng gồm cả các ô), thẻ, cờ họp lặp. Ghi chú không đọc được thì bỏ qua.
final meetingNotesProvider = FutureProvider.autoDispose<List<MeetingNote>>(
  (ref) async {
    await ref.watch(calendarProvider.future); // lịch chưa có/lỗi thì chờ/lỗi theo lịch
    final entries = ref.watch(meetingNoteEntriesProvider).asData?.value ?? const <MeetingEntry>[];
    final tags = <String, List<String>>{for (final n in ref.watch(notesProvider).asData?.value.notes ?? const <NoteItem>[]) n.id: n.tagIds};
    final locks = ref.watch(noteLockSettingsProvider);
    final repo = ref.read(noteDocumentsRepositoryProvider);
    final docs = <String, Future<NoteDocument?>>{};
    Future<NoteDocument?> load(String id) => docs.putIfAbsent(id, () async {
          try {
            return await repo.load(id);
          } catch (_) {
            return null;
          }
        });
    final out = <MeetingNote>[];
    for (final e in entries) {
      final doc = await load(e.noteId!);
      if (doc == null) continue;
      out.add(MeetingNote(
        entry: e,
        title: doc.title,
        // Ghi chú khóa + ẩn xem trước: chỉ khớp theo tiêu đề, không để nội dung lọt vào kết quả tìm.
        body: locks[e.noteId]?.hidesContent == true ? '' : doc.blocks.map((b) => b.plainText).where((t) => t.trim().isNotEmpty).join('\n'),
        tagIds: tags[e.noteId] ?? const [],
        recurring: e.event.isRecurring,
      ));
    }
    return out;
  },
  dependencies: [meetingNoteEntriesProvider, notesProvider, calendarProvider, noteLockSettingsProvider],
);

/// Mã ghi chú → cuộc họp của nó (ghi chú cả chuỗi dùng chung cho nhiều buổi thì lấy buổi MỚI nhất).
final meetingTaskSourcesProvider = Provider.autoDispose<AsyncValue<Map<String, MeetingSource>>>(
  (ref) => ref.watch(meetingNoteEntriesProvider).whenData((entries) {
    final out = <String, MeetingSource>{};
    for (final e in entries) {
      final cur = out[e.noteId!];
      if (cur == null || e.day.isAfter(cur.day)) out[e.noteId!] = MeetingSource(eventId: e.event.id, title: e.event.title, day: e.day, noteId: e.noteId!);
    }
    return out;
  }),
  dependencies: [meetingNoteEntriesProvider],
);

/// Việc phát sinh từ cuộc họp (việc gắn với ghi chú họp). Loading/lỗi theo dữ liệu lịch và việc.
final meetingTasksProvider = Provider.autoDispose<AsyncValue<List<MeetingTask>>>(
  (ref) {
    final sources = ref.watch(meetingTaskSourcesProvider);
    final tasks = ref.watch(tasksProvider);
    if (sources.hasError) return AsyncError(sources.error!, sources.stackTrace ?? StackTrace.empty);
    if (tasks.hasError && !tasks.hasValue) return AsyncError(tasks.error!, tasks.stackTrace ?? StackTrace.empty);
    final s = sources.asData?.value, t = tasks.asData?.value;
    if (s == null || t == null) return const AsyncLoading();
    ref.watch(dayProvider); // sang ngày mới thì tính lại
    final now = viewerWall(ref.read(clockProvider)(), ref.watch(profileTzProvider));
    return AsyncData(meetingTasks(tasks: t.tasks, sourceByNote: s, tz: ref.watch(viewerTzProvider), today: DateTime(now.year, now.month, now.day)));
  },
  dependencies: [meetingTaskSourcesProvider, tasksProvider, viewerTzProvider],
);

/// Từ khóa tìm ghi chú họp gần đây, mới nhất trước, tối đa 5. Là dữ liệu cá nhân nên mặc định rỗng và bị xóa khi đăng xuất.
/// TODO(chờ chủ dự án): lưu bền theo tài khoản như tìm kiếm chung.
class MeetingRecentSearchesNotifier extends Notifier<List<String>> {
  @override
  List<String> build() {
    ref.watch(sessionProvider.select((s) => s.signedIn));
    return const [];
  }

  void add(String q) {
    final s = q.trim();
    if (s.isEmpty) return;
    state = [s, ...state.where((x) => x != s)].take(5).toList();
  }

  void clear() => state = const [];
}

final meetingRecentSearchesProvider = NotifierProvider<MeetingRecentSearchesNotifier, List<String>>(MeetingRecentSearchesNotifier.new);
