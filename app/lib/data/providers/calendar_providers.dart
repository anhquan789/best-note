import '../../core/state/now.dart';
import '../db/db_health.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'dart:ui' show Locale;

import '../../l10n/app_localizations.dart';
import '../errors/err_code.dart';
import 'silent_reload.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/state/today.dart';
import '../../core/utils/calendar_dates.dart';
import '../../core/utils/ids.dart';
import '../calendar/recurrence_edit.dart';
import '../drift/drift_calendar_repository.dart';
import 'calendar_range_providers.dart';
import 'database_providers.dart';
import 'event_notes_providers.dart';
import '../fake/fake_calendar_repository.dart';
import '../meeting/meeting_notes.dart' show EventNoteLink;
import '../meeting/nearest_occurrence.dart';
import '../models/calendar_event.dart';
import '../reminders/event_reminders.dart';
import '../repositories/calendar_repository.dart';
import '../../core/state/prefs.dart';

/// Release dùng repository Drift (dữ liệu thật trong máy); debug/test dùng bản giả.
final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) return DriftCalendarRepository(ref.watch(appDatabaseProvider), timeZone: () => ref.read(viewerTzProvider), outbox: ref.watch(outboxRecorderProvider));
  return FakeCalendarRepository();
});

const maxEventTitle = 120;

/// Kiểm tên sự kiện đã cắt khoảng trắng đầu/cuối: không rỗng, tối đa [maxEventTitle] ký tự (đếm theo ký tự). null = hợp lệ.
String? validateEventTitle(String raw) {
  final t = raw.trim();
  if (t.isEmpty) return ErrCode.eventTitleEmpty.msg;
  if (t.runes.length > maxEventTitle) return lookupAppLocalizations(const Locale('vi')).wsfNameTooLong(maxEventTitle, t.runes.length - maxEventTitle);
  return null;
}

/// Sự kiện đã tải về máy quanh "hôm nay" (đồng hồ thay được trong test) và là NGUỒN DUY NHẤT cho các màn lịch.
/// Cùng quy ước với TagsNotifier: cập nhật lạc quan, hoàn lại khi repository lỗi, kiểm tên và quyền (editor+) trong notifier.
class CalendarNotifier extends AsyncNotifier<CalendarData> {
  late SilentReload<CalendarData> _reload;

  @override
  Future<CalendarData> build() {
    // Dữ liệu kéo về từ máy khác (hoặc ghi từ màn khác) tự hiện: đọc lại lặng lẽ khi DB cục bộ có ghi mới (Q244).
    _reload = SilentReload(
      hold: () => ref.keepAlive().close,
      load: () async {
        await future; // lần tải đầu còn dở thì chờ xong, tránh bị kết quả cũ đè
        return _load(ref.read(calendarRepositoryProvider), ref.read(clockProvider)());
      },
      apply: (d) {
        if (state.hasValue) state = AsyncData(d);
      },
    );
    ref.onDispose(_reload.dispose);
    ref.listen(localWriteTickProvider, (_, _) => _reload.request());
    // Kho giả không đọc được ngoài khoảng nền nên không đọc lại theo khoảng hay ghim.
    void viewedChanged() {
      if (ref.read(calendarRepositoryProvider) is CalendarRangeSource) _reload.request();
    }

    ref.listen(calendarRangeProvider, (_, _) => viewedChanged());
    ref.listen(calendarPinsProvider, (_, _) => viewedChanged());
    return _load(ref.watch(calendarRepositoryProvider), ref.watch(clockProvider)());
  }

  /// Khoảng nền, cộng khoảng màn đang xem và các sự kiện được ghim (Q299). Không nạp cả đời.
  Future<CalendarData> _load(CalendarRepository repo, DateTime now) async {
    final base = await repo.load(now);
    if (repo is! CalendarRangeSource) return base;
    final source = repo as CalendarRangeSource;
    final events = {for (final e in base.events) e.id: e};
    final want = ref.read(calendarRangeProvider);
    final more = <(DateTime, DateTime)>[];
    if (want != null) {
      // Phần nằm ngoài khoảng nền (trước và/hoặc sau).
      final (from, to) = want;
      if (from.isBefore(base.from)) more.add((from, to.isBefore(base.from) ? to : DateTime(base.from.year, base.from.month, base.from.day - 1)));
      if (to.isAfter(base.to)) more.add((from.isAfter(base.to) ? from : DateTime(base.to.year, base.to.month, base.to.day + 1), to));
      for (final (a, b) in more) {
        for (final e in await source.range(a, b)) {
          events[e.id] = e;
        }
      }
    }
    final missing = ref.read(calendarPinsProvider).where((id) => !events.containsKey(id)).toSet();
    if (missing.isNotEmpty) {
      for (final e in await source.byIds(missing)) {
        events[e.id] = e;
      }
    }
    return base.copyWith(events: events.values.toList(), more: more);
  }

  /// Sự kiện [id] trong danh sách; nằm ngoài khoảng đang nạp thì lấy từ máy rồi thêm vào (và ghim) để sửa được.
  Future<CalendarEvent?> require(String id) async {
    final data = await future;
    final here = state.requireValue.eventById(id) ?? data.eventById(id);
    final repo = ref.read(calendarRepositoryProvider);
    if (here != null || repo is! CalendarRangeSource) return here;
    final found = (await (repo as CalendarRangeSource).byIds({id})).firstOrNull;
    if (found == null) return null;
    state = AsyncData(state.requireValue.copyWith(events: [..._events, found]));
    _pin(id);
    return found;
  }

  void _pin(String id) => ref.read(calendarPinsProvider.notifier).add(id);

  List<CalendarEvent> get _events => state.asData?.value.events ?? const [];

  /// Tạo sự kiện có giờ. [startUtc]/[endUtc] đã đổi từ giờ tường của người xem; [tz] là múi giờ của sự kiện.
  /// [id] là mã thật của sự kiện (UUID máy khách). Màn hình giữ một id cho mỗi lần soạn và truyền lại khi thử lại để việc lưu idempotent;
  /// không truyền thì sinh mới.
  Future<CalendarEvent> createTimed({String? id, required String title, required DateTime startUtc, required DateTime endUtc, required String tz, int colorIndex = 0, List<int>? reminders, String? rrule}) async {
    if (!endUtc.isAfter(startUtc)) {
      _requireEdit(ErrCode.noPermCreateEvent);
      throw CalendarException(ErrCode.endAfterStart.msg);
    }
    return create(CalendarEvent.timed(id: id ?? newUuid(), title: title, startUtc: startUtc, endUtc: endUtc, tz: tz, colorIndex: colorIndex, reminders: reminders ?? defaultReminders(ref, allDay: false), rrule: rrule));
  }

  /// Tạo sự kiện từ bản nháp đầy đủ [event] (giữ mã của nó nên thử lại không tạo trùng). Kiểm quyền, tên và giờ; cập nhật lạc quan.
  Future<CalendarEvent> create(CalendarEvent event) async {
    _requireEdit(ErrCode.noPermCreateEvent);
    final err = validateEventTitle(event.title);
    if (err != null) throw CalendarException(err);
    if (!event.allDay && !event.endUtc!.isAfter(event.startUtc!)) throw CalendarException(ErrCode.endAfterStart.msg);
    final data = state.asData?.value;
    if (data == null) throw CalendarException(ErrCode.calendarNotLoaded.msg);
    final draft = event.copyWith(title: event.title.trim(), reminders: normalizeReminders(event.reminders));
    state = AsyncData(data.copyWith(events: [for (final e in _events) if (e.id != draft.id) e, draft]));
    _reload.begin();
    try {
      final saved = await ref.read(calendarRepositoryProvider).createEvent(draft);
      _pin(saved.id); // tạo cho ngày xa vẫn giữ trong danh sách sau khi đọc lại
      // Ghép vào danh sách hiện tại (có thể đã đổi trong lúc chờ): thay bản nháp bằng bản đã lưu (cùng id).
      _swap(draft, saved);
      return saved;
    } on CalendarException {
      _swap(draft, null);
      rethrow;
    } catch (e) {
      _swap(draft, null);
      throw CalendarException(failCode(e, ErrCode.eventSaveFailed).msg);
    } finally {
      _reload.end();
    }
  }

  /// Sửa sự kiện [next] (cùng id với bản đang có; `next.revision` là revision người dùng đã thấy). Kiểm quyền, tên và (sự kiện có giờ)
  /// giờ kết thúc ngay trong notifier; cập nhật lạc quan, hoàn lại về bản cũ khi repository lỗi.
  /// Bản đã được sửa ở nơi khác: ném [CalendarException.conflict] và danh sách quay về bản mới (`remote`), giao diện giữ bản của người dùng
  /// để họ chọn "Giữ bản của tôi" (gọi lại với `next.copyWith(revision: remote.revision)`) hoặc "Dùng bản mới".
  Future<CalendarEvent> edit(CalendarEvent next) async {
    _requireEdit(ErrCode.noPermEditEvent);
    final err = validateEventTitle(next.title);
    if (err != null) throw CalendarException(err);
    if (!next.allDay && !next.endUtc!.isAfter(next.startUtc!)) throw CalendarException(ErrCode.endAfterStart.msg);
    final data = state.asData?.value;
    final before = data?.eventById(next.id);
    if (data == null || before == null) throw CalendarException(ErrCode.eventNotFoundDeleted.msg);
    final clean = next.copyWith(title: next.title.trim());
    state = AsyncData(data.copyWith(events: [for (final e in data.events) e.id == next.id ? clean : e]));
    _reload.begin();
    try {
      final saved = await ref.read(calendarRepositoryProvider).updateEvent(clean);
      _pin(saved.id);
      _swap(clean, saved);
      return saved;
    } on CalendarException catch (e) {
      _swap(clean, e.remote ?? before);
      rethrow;
    } catch (e) {
      _swap(clean, before);
      throw CalendarException(failCode(e, ErrCode.eventSaveFailed).msg);
    } finally {
      _reload.end();
    }
  }

  /// Xóa sự kiện [id]; trả về sự kiện đã xóa để giao diện cho "Hoàn tác" ([restore]). Lạc quan, hoàn lại khi lỗi.
  /// Gửi kèm revision đã thấy ([revision] mặc định là bản đang có): bản đã bị sửa ở nơi khác thì ném [CalendarException.conflict]
  /// và KHÔNG xóa (danh sách quay về bản mới).
  Future<CalendarEvent> delete(String id, {int? revision}) async {
    _requireEdit(ErrCode.noPermDeleteEvent);
    final data = state.asData?.value;
    final removed = data?.eventById(id);
    if (data == null || removed == null) throw CalendarException(ErrCode.eventNotFoundDeleted.msg);
    state = AsyncData(data.copyWith(events: [for (final e in data.events) if (e.id != id) e]));
    _reload.begin();
    try {
      final linksBefore = await _links();
      await ref.read(calendarRepositoryProvider).deleteEvent(id, revision: revision ?? removed.revision);
      _unlinked[id] = _droppedSince(linksBefore, await _links());
      ref.invalidate(eventNotesProvider); // lớp dữ liệu đã gỡ liên kết của sự kiện: nạp lại trạng thái liên kết
      return removed;
    } on CalendarException catch (e) {
      _readdIfAbsent(e.remote ?? removed);
      rethrow;
    } catch (e) {
      _readdIfAbsent(removed);
      throw CalendarException(failCode(e, ErrCode.eventDeleteFailed).msg);
    } finally {
      _reload.end();
    }
  }

  /// Hoàn tác xóa: thêm lại đúng sự kiện (cùng id) nên idempotent ở repository.
  Future<void> restore(CalendarEvent event) async {
    _requireEdit(ErrCode.noPermRestoreEvent);
    _readd(event);
    _reload.begin();
    try {
      // Dùng bản đã lưu (revision mới) để lần sửa kế tiếp không bị coi là xung đột với chính mình.
      final links = _unlinked.remove(event.id) ?? const <EventNoteLink>[];
      final repo = ref.read(calendarRepositoryProvider);
      // Có liên kết đã gỡ: dựng lại sự kiện và liên kết trong MỘT giao dịch ở lớp dữ liệu.
      final saved = links.isEmpty ? await repo.createEvent(event) : (await repo.applyScoped(ScopedChange(upserts: [event], deletes: const [], restoreLinks: links))).first;
      if (links.isNotEmpty) ref.invalidate(eventNotesProvider);
      _swap(event, saved);
    } on CalendarException {
      _swap(event, null);
      rethrow;
    } catch (e) {
      _swap(event, null);
      throw CalendarException(failCode(e, ErrCode.eventRestoreFailed).msg);
    } finally {
      _reload.end();
    }
  }

  /// Sửa một lần của sự kiện lặp theo [scope] (xem `applyScopedEdit`); `edited.revision` là revision của chuỗi người dùng đã thấy.
  /// Kiểm quyền, tên và giờ như [edit]; lạc quan, hoàn lại khi lỗi; chuỗi đã bị sửa ở nơi khác thì ném [CalendarException.conflict]
  /// và danh sách quay về bản mới (không tạo sự kiện mới). Trả về thay đổi đã áp dụng.
  Future<ScopedChange> editScoped(String eventId, DateTime occurrenceStartUtc, CalendarEvent edited, EditScope scope) async {
    _requireEdit(ErrCode.noPermEditEvent);
    final err = validateEventTitle(edited.title);
    if (err != null) throw CalendarException(err);
    if (!edited.allDay && !edited.endUtc!.isAfter(edited.startUtc!)) throw CalendarException(ErrCode.endAfterStart.msg);
    final before = state.asData?.value.eventById(eventId);
    if (before == null) throw CalendarException(ErrCode.eventNotFoundDeleted.msg);
    final seen = before.copyWith(revision: edited.revision);
    final change = applyScopedEdit(seen, occurrenceStartUtc, edited.copyWith(title: edited.title.trim()), scope, newId: newUuid);
    return _applyScoped(before, change, ErrCode.eventSaveFailed.msg);
  }

  /// Xóa một lần của sự kiện lặp theo [scope] (xem `applyScopedDelete`); cùng quy ước lạc quan/hoàn lại/xung đột với [editScoped].
  Future<ScopedChange> deleteScoped(String eventId, DateTime occurrenceStartUtc, EditScope scope, {int? revision}) async {
    _requireEdit(ErrCode.noPermDeleteEvent);
    final before = state.asData?.value.eventById(eventId);
    if (before == null) throw CalendarException(ErrCode.eventNotFoundDeleted.msg);
    final change = applyScopedDelete(revision == null ? before : before.copyWith(revision: revision), occurrenceStartUtc, scope);
    final linksBefore = await _links();
    await _applyScoped(before, change, ErrCode.eventDeleteFailed.msg);
    // Trả về thay đổi kèm liên kết đã gỡ để [restoreScoped] đặt lại (không dùng khi áp dụng thuận).
    return ScopedChange(
      upserts: change.upserts,
      deletes: change.deletes,
      seriesId: change.seriesId,
      seriesBaseRevision: change.seriesBaseRevision,
      linkOps: change.linkOps,
      restoreLinks: _droppedSince(linksBefore, await _links()),
    );
  }

  /// Liên kết hiện có trên máy (đọc lỗi thì coi như rỗng: hoàn tác chỉ mất phần khôi phục liên kết, không chặn xóa).
  Future<List<EventNoteLink>> _links() async {
    try {
      return await ref.read(eventNotesRepositoryProvider).load();
    } catch (_) {
      return const [];
    }
  }

  static String _linkKey(EventNoteLink l) => '${l.eventId}|${l.occurrenceStartUtc?.millisecondsSinceEpoch ?? 'series'}';

  List<EventNoteLink> _droppedSince(List<EventNoteLink> before, List<EventNoteLink> after) {
    final kept = {for (final l in after) _linkKey(l)};
    return [for (final l in before) if (!kept.contains(_linkKey(l))) l];
  }

  /// Liên kết bị gỡ khi xóa sự kiện thường, giữ tới khi người dùng hoàn tác ([restore]).
  final Map<String, List<EventNoteLink>> _unlinked = {};

  /// Hoàn tác [deleteScoped]: đưa chuỗi [before] về như trước khi xóa theo [change].
  /// Liên kết sự kiện ⇄ ghi chú đã gỡ khi xóa ([ScopedChange.restoreLinks] của [change]) được đặt lại cùng giao dịch.
  Future<void> restoreScoped(CalendarEvent before, ScopedChange change) async {
    _requireEdit(ErrCode.noPermRestoreEvent);
    final cur = state.asData?.value.eventById(before.id);
    if (cur == null || change.deletes.contains(before.id)) {
      _unlinked[before.id] = change.restoreLinks;
      return restore(before);
    }
    final undo = ScopedChange(
      upserts: [before.copyWith(revision: cur.revision)],
      deletes: [for (final e in change.upserts) if (e.id != before.id) e.id],
      seriesId: before.id,
      seriesBaseRevision: cur.revision,
      restoreLinks: change.restoreLinks,
    );
    await _applyScoped(cur, undo, ErrCode.eventRestoreFailed.msg);
  }

  Future<ScopedChange> _applyScoped(CalendarEvent before, ScopedChange change, String failure) async {
    final data = state.asData!.value;
    final ids = {for (final e in change.upserts) e.id};
    final optimistic = [
      for (final e in data.events)
        if (!change.deletes.contains(e.id))
          if (ids.contains(e.id)) change.upserts.firstWhere((u) => u.id == e.id) else e,
      for (final u in change.upserts)
        if (data.eventById(u.id) == null) u,
    ];
    state = AsyncData(data.copyWith(events: optimistic));
    _reload.begin();
    try {
      final saved = await ref.read(calendarRepositoryProvider).applyScoped(change);
      for (final e in saved) {
        _pin(e.id);
      }
      if (change.linkOps.isNotEmpty || change.deletes.isNotEmpty) ref.invalidate(eventNotesProvider); // liên kết đã đổi ở lớp dữ liệu
      for (var i = 0; i < change.upserts.length; i++) {
        _swap(change.upserts[i], saved[i]);
      }
      return change;
    } on CalendarException catch (e) {
      _rollbackScoped(before, change, e.remote);
      rethrow;
    } catch (e) {
      _rollbackScoped(before, change, null);
      throw CalendarException(isDiskFull(e) ? ErrCode.diskFull.msg : failure);
    } finally {
      _reload.end();
    }
  }

  void _rollbackScoped(CalendarEvent before, ScopedChange change, CalendarEvent? remote) {
    for (final u in change.upserts) {
      _swap(u, u.id == before.id ? (remote ?? before) : null);
    }
    if (change.deletes.contains(before.id)) {
      final cur = state.asData?.value;
      if (cur != null && cur.eventById(before.id) == null) _readd(remote ?? before);
    }
  }

  void _requireEdit(ErrCode denied) {
    if (!ref.read(currentRoleProvider).canEdit) throw CalendarException(denied.msg);
  }

  /// Thay [expected] bằng [replacement] (null = bỏ) CHỈ khi trong danh sách hiện tại sự kiện đó vẫn đúng là [expected] (cùng đối tượng).
  /// Nếu trong lúc chờ có thay đổi khác lên sự kiện này (sửa tiếp, đồng bộ về bản mới) thì giữ bản hiện tại, không ghi đè/hoàn lại nhầm.
  void _swap(CalendarEvent expected, CalendarEvent? replacement) {
    final cur = state.asData?.value;
    if (cur == null) return;
    final now = cur.eventById(expected.id);
    if (!identical(now, expected)) return;
    state = AsyncData(cur.copyWith(events: [for (final e in cur.events) if (e.id != expected.id) e else ?replacement]));
  }

  /// Thêm lại [e] sau khi xóa lỗi, trừ khi sự kiện đó đã có mặt trở lại (ví dụ đồng bộ vừa đưa về bản mới).
  void _readdIfAbsent(CalendarEvent e) {
    final cur = state.asData?.value;
    if (cur != null && cur.eventById(e.id) == null) state = AsyncData(cur.copyWith(events: [...cur.events, e]));
  }

  void _readd(CalendarEvent e) {
    final cur = state.asData?.value;
    if (cur != null) state = AsyncData(cur.copyWith(events: [for (final x in cur.events) if (x.id != e.id) x, e]));
  }
}

final calendarProvider = AsyncNotifierProvider.autoDispose<CalendarNotifier, CalendarData>(
  CalendarNotifier.new,
  retry: (_, _) => null,
  // Để ProviderScope lồng nhau (kịch bản debug) ghi đè được repository.
  dependencies: [calendarRepositoryProvider, eventNotesProvider],
);

/// Số lần dựng chỉ mục (để test khẳng định tick phút không dựng lại).
@visibleForTesting
int eventIndexBuildCount = 0;

/// Chỉ mục sự kiện theo ngày, tính lại chỉ khi dữ liệu lịch hoặc múi giờ người xem đổi (không phụ thuộc đồng hồ).
final eventIndexProvider = Provider.autoDispose<EventIndex?>(
  (ref) {
    final data = ref.watch(calendarProvider).asData?.value;
    if (data == null) return null;
    eventIndexBuildCount++;
    return EventIndex.build(data, ref.watch(viewerTzProvider));
  },
  dependencies: [calendarProvider, viewerTzProvider],
);

/// Mọi sự kiện trong máy, cho Tìm kiếm (kho không đọc được ngoài khoảng nền thì dùng dữ liệu đã nạp).
final searchableEventsProvider = FutureProvider.autoDispose<List<CalendarEvent>>((ref) async {
  ref.listen(localWriteTickProvider, (_, _) => ref.invalidateSelf());
  final repo = ref.watch(calendarRepositoryProvider);
  if (repo is CalendarRangeSource) return (repo as CalendarRangeSource).allEvents();
  return (await ref.watch(calendarProvider.future)).events;
}, dependencies: [calendarRepositoryProvider, calendarProvider]);

/// Số lần tính [nearestOccurrencesProvider] (để test khẳng định gõ tìm không tính lại).
@visibleForTesting
int nearestOccurrenceBuilds = 0;

/// Lần gần hôm nay nhất của từng sự kiện lặp (theo mã), cho kết quả Tìm kiếm. Tính một lần cho mỗi bộ dữ liệu, không tính lại mỗi phím gõ (Q306).
final nearestOccurrencesProvider = Provider.autoDispose<Map<String, CalendarEvent>>((ref) {
  final events = ref.watch(searchableEventsProvider).asData?.value ?? ref.watch(calendarProvider).asData?.value.events ?? const <CalendarEvent>[];
  final tz = ref.watch(viewerTzProvider);
  ref.watch(dayProvider); // sang ngày mới thì tính lại
  final today = dayOf(viewerWall(ref.read(clockProvider)(), ref.watch(profileTzProvider)));
  nearestOccurrenceBuilds++;
  return {for (final e in events) if (e.isRecurring) e.id: nearestOccurrence(e, today, tz)};
}, dependencies: [searchableEventsProvider, calendarProvider, viewerTzProvider]);

/// Số lần tính [eventDaysAwayProvider] (để test khẳng định gõ tìm không tính lại).
@visibleForTesting
int eventDaysAwayBuilds = 0;

/// Số ngày từ hôm nay tới từng sự kiện (sự kiện lặp: tới lần gần nhất), theo múi giờ người xem, để xếp kết quả Tìm kiếm. Đổi múi giờ cho hàng
/// nghìn sự kiện tốn hàng chục ms nên tính một lần cho mỗi bộ dữ liệu, không phải mỗi phím gõ (Q309).
final eventDaysAwayProvider = Provider.autoDispose<Map<String, int>>((ref) {
  final events = ref.watch(searchableEventsProvider).asData?.value ?? ref.watch(calendarProvider).asData?.value.events ?? const <CalendarEvent>[];
  final nearest = ref.watch(nearestOccurrencesProvider);
  final tz = ref.watch(viewerTzProvider);
  ref.watch(dayProvider); // sang ngày mới thì tính lại
  final today = dayOf(viewerWall(ref.read(clockProvider)(), ref.watch(profileTzProvider)));
  eventDaysAwayBuilds++;
  return {for (final e in events) e.id: daysBetween(today, occurrenceDay(nearest[e.id] ?? e, tz)).abs()};
}, dependencies: [searchableEventsProvider, calendarProvider, nearestOccurrencesProvider, viewerTzProvider]);

/// Tìm sự kiện mở thẳng theo mã mà danh sách chưa nạp: có trong máy thì ghim vào danh sách và trả true.
final farEventProvider = FutureProvider.autoDispose.family<bool, String>((ref, id) async {
  ref.listen(localWriteTickProvider, (_, _) => ref.invalidateSelf());
  final repo = ref.watch(calendarRepositoryProvider);
  if (repo is! CalendarRangeSource) return false;
  if ((await (repo as CalendarRangeSource).byIds({id})).isEmpty) return false;
  ref.read(calendarPinsProvider.notifier).add(id);
  return true;
}, dependencies: [calendarRepositoryProvider]);

/// Như [farEventProvider] nhưng tìm sự kiện mà ghi chú [noteId] thuộc về (liên kết, hoặc tờ riêng của sự kiện): có trong máy thì ghim và trả true.
final farNoteEventProvider = FutureProvider.autoDispose.family<bool, String>((ref, noteId) async {
  ref.listen(localWriteTickProvider, (_, _) => ref.invalidateSelf());
  final repo = ref.watch(calendarRepositoryProvider);
  if (repo is! CalendarRangeSource) return false;
  final source = repo as CalendarRangeSource;
  final eventId = (await ref.watch(eventNotesProvider.future)).where((l) => l.noteId == noteId).firstOrNull?.eventId;
  final event = eventId == null ? await source.ofNote(noteId) : (await source.byIds({eventId})).firstOrNull;
  if (event == null) return false;
  ref.read(calendarPinsProvider.notifier).add(event.id);
  return true;
}, dependencies: [calendarRepositoryProvider, eventNotesProvider]);
