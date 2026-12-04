import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/utils/ids.dart';
import '../calendar/recurrence_edit.dart';
import '../drift/drift_calendar_repository.dart';
import 'database_providers.dart';
import 'event_notes_providers.dart';
import '../fake/fake_calendar_repository.dart';
import '../meeting/meeting_notes.dart' show EventNoteLink;
import '../models/calendar_event.dart';
import '../reminders/event_reminders.dart';
import '../repositories/calendar_repository.dart';

/// Release dùng repository Drift (dữ liệu thật trong máy); debug/test dùng bản giả.
final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) return DriftCalendarRepository(ref.watch(appDatabaseProvider), timeZone: () => ref.read(viewerTzProvider), outbox: ref.watch(outboxRecorderProvider));
  return FakeCalendarRepository();
});

const maxEventTitle = 120;

/// Kiểm tên sự kiện đã cắt khoảng trắng đầu/cuối: không rỗng, tối đa [maxEventTitle] ký tự (đếm theo ký tự). null = hợp lệ.
String? validateEventTitle(String raw) {
  final t = raw.trim();
  if (t.isEmpty) return 'Nhập tên sự kiện trước khi lưu.';
  if (t.runes.length > maxEventTitle) return 'Tên tối đa $maxEventTitle ký tự, đang dư ${t.runes.length - maxEventTitle}';
  return null;
}

/// Sự kiện đã tải về máy quanh "hôm nay" (đồng hồ thay được trong test) và là NGUỒN DUY NHẤT cho các màn lịch.
/// Cùng quy ước với TagsNotifier: cập nhật lạc quan, hoàn lại khi repository lỗi, kiểm tên và quyền (editor+) trong notifier.
class CalendarNotifier extends AsyncNotifier<CalendarData> {
  @override
  Future<CalendarData> build() => ref.watch(calendarRepositoryProvider).load(ref.watch(clockProvider)());

  List<CalendarEvent> get _events => state.asData?.value.events ?? const [];

  /// Tạo sự kiện có giờ. [startUtc]/[endUtc] đã đổi từ giờ tường của người xem; [tz] là múi giờ của sự kiện.
  /// [id] là mã thật của sự kiện (UUID máy khách). Màn hình giữ một id cho mỗi lần soạn và truyền lại khi thử lại để việc lưu idempotent;
  /// không truyền thì sinh mới.
  Future<CalendarEvent> createTimed({String? id, required String title, required DateTime startUtc, required DateTime endUtc, required String tz, int colorIndex = 0, List<int> reminders = const []}) async {
    if (!ref.read(currentRoleProvider).canEdit) throw const CalendarException('Bạn không có quyền tạo sự kiện');
    final err = validateEventTitle(title);
    if (err != null) throw CalendarException(err);
    if (!endUtc.isAfter(startUtc)) throw const CalendarException('Giờ kết thúc phải sau giờ bắt đầu.');
    final data = state.asData?.value;
    if (data == null) throw const CalendarException('Lịch chưa tải xong, thử lại sau giây lát.');
    final draft = CalendarEvent.timed(id: id ?? newUuid(), title: title.trim(), startUtc: startUtc, endUtc: endUtc, tz: tz, colorIndex: colorIndex, reminders: normalizeReminders(reminders));
    state = AsyncData(data.copyWith(events: [for (final e in _events) if (e.id != draft.id) e, draft]));
    try {
      final saved = await ref.read(calendarRepositoryProvider).createEvent(draft);
      // Ghép vào danh sách hiện tại (có thể đã đổi trong lúc chờ): thay bản nháp bằng bản đã lưu (cùng id).
      _swap(draft, saved);
      return saved;
    } on CalendarException {
      _swap(draft, null);
      rethrow;
    } catch (_) {
      _swap(draft, null);
      throw const CalendarException('Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.');
    }
  }

  /// Sửa sự kiện [next] (cùng id với bản đang có; `next.revision` là revision người dùng đã thấy). Kiểm quyền, tên và (sự kiện có giờ)
  /// giờ kết thúc ngay trong notifier; cập nhật lạc quan, hoàn lại về bản cũ khi repository lỗi.
  /// Bản đã được sửa ở nơi khác: ném [CalendarException.conflict] và danh sách quay về bản mới (`remote`), giao diện giữ bản của người dùng
  /// để họ chọn "Giữ bản của tôi" (gọi lại với `next.copyWith(revision: remote.revision)`) hoặc "Dùng bản mới".
  Future<CalendarEvent> edit(CalendarEvent next) async {
    _requireEdit('sửa');
    final err = validateEventTitle(next.title);
    if (err != null) throw CalendarException(err);
    if (!next.allDay && !next.endUtc!.isAfter(next.startUtc!)) throw const CalendarException('Giờ kết thúc phải sau giờ bắt đầu.');
    final data = state.asData?.value;
    final before = data?.eventById(next.id);
    if (data == null || before == null) throw const CalendarException('Không tìm thấy sự kiện (có thể đã bị xóa).');
    final clean = next.copyWith(title: next.title.trim());
    state = AsyncData(data.copyWith(events: [for (final e in data.events) e.id == next.id ? clean : e]));
    try {
      final saved = await ref.read(calendarRepositoryProvider).updateEvent(clean);
      _swap(clean, saved);
      return saved;
    } on CalendarException catch (e) {
      _swap(clean, e.remote ?? before);
      rethrow;
    } catch (_) {
      _swap(clean, before);
      throw const CalendarException('Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.');
    }
  }

  /// Xóa sự kiện [id]; trả về sự kiện đã xóa để giao diện cho "Hoàn tác" ([restore]). Lạc quan, hoàn lại khi lỗi.
  /// Gửi kèm revision đã thấy ([revision] mặc định là bản đang có): bản đã bị sửa ở nơi khác thì ném [CalendarException.conflict]
  /// và KHÔNG xóa (danh sách quay về bản mới).
  Future<CalendarEvent> delete(String id, {int? revision}) async {
    _requireEdit('xóa');
    final data = state.asData?.value;
    final removed = data?.eventById(id);
    if (data == null || removed == null) throw const CalendarException('Không tìm thấy sự kiện (có thể đã bị xóa).');
    state = AsyncData(data.copyWith(events: [for (final e in data.events) if (e.id != id) e]));
    try {
      final linksBefore = await _links();
      await ref.read(calendarRepositoryProvider).deleteEvent(id, revision: revision ?? removed.revision);
      _unlinked[id] = _droppedSince(linksBefore, await _links());
      ref.invalidate(eventNotesProvider); // lớp dữ liệu đã gỡ liên kết của sự kiện: nạp lại trạng thái liên kết
      return removed;
    } on CalendarException catch (e) {
      _readdIfAbsent(e.remote ?? removed);
      rethrow;
    } catch (_) {
      _readdIfAbsent(removed);
      throw const CalendarException('Không xóa được sự kiện. Kiểm tra mạng rồi thử lại.');
    }
  }

  /// Hoàn tác xóa: thêm lại đúng sự kiện (cùng id) nên idempotent ở repository.
  Future<void> restore(CalendarEvent event) async {
    _requireEdit('khôi phục');
    _readd(event);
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
    } catch (_) {
      _swap(event, null);
      throw const CalendarException('Không khôi phục được sự kiện. Kiểm tra mạng rồi thử lại.');
    }
  }

  /// Sửa một lần của sự kiện lặp theo [scope] (xem `applyScopedEdit`); `edited.revision` là revision của chuỗi người dùng đã thấy.
  /// Kiểm quyền, tên và giờ như [edit]; lạc quan, hoàn lại khi lỗi; chuỗi đã bị sửa ở nơi khác thì ném [CalendarException.conflict]
  /// và danh sách quay về bản mới (không tạo sự kiện mới). Trả về thay đổi đã áp dụng.
  Future<ScopedChange> editScoped(String eventId, DateTime occurrenceStartUtc, CalendarEvent edited, EditScope scope) async {
    _requireEdit('sửa');
    final err = validateEventTitle(edited.title);
    if (err != null) throw CalendarException(err);
    if (!edited.allDay && !edited.endUtc!.isAfter(edited.startUtc!)) throw const CalendarException('Giờ kết thúc phải sau giờ bắt đầu.');
    final before = state.asData?.value.eventById(eventId);
    if (before == null) throw const CalendarException('Không tìm thấy sự kiện (có thể đã bị xóa).');
    final seen = before.copyWith(revision: edited.revision);
    final change = applyScopedEdit(seen, occurrenceStartUtc, edited.copyWith(title: edited.title.trim()), scope, newId: newUuid);
    return _applyScoped(before, change, 'Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.');
  }

  /// Xóa một lần của sự kiện lặp theo [scope] (xem `applyScopedDelete`); cùng quy ước lạc quan/hoàn lại/xung đột với [editScoped].
  Future<ScopedChange> deleteScoped(String eventId, DateTime occurrenceStartUtc, EditScope scope, {int? revision}) async {
    _requireEdit('xóa');
    final before = state.asData?.value.eventById(eventId);
    if (before == null) throw const CalendarException('Không tìm thấy sự kiện (có thể đã bị xóa).');
    final change = applyScopedDelete(revision == null ? before : before.copyWith(revision: revision), occurrenceStartUtc, scope);
    final linksBefore = await _links();
    await _applyScoped(before, change, 'Không xóa được sự kiện. Kiểm tra mạng rồi thử lại.');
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
    _requireEdit('khôi phục');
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
    await _applyScoped(cur, undo, 'Không khôi phục được sự kiện. Kiểm tra mạng rồi thử lại.');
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
    try {
      final saved = await ref.read(calendarRepositoryProvider).applyScoped(change);
      if (change.linkOps.isNotEmpty || change.deletes.isNotEmpty) ref.invalidate(eventNotesProvider); // liên kết đã đổi ở lớp dữ liệu
      for (var i = 0; i < change.upserts.length; i++) {
        _swap(change.upserts[i], saved[i]);
      }
      return change;
    } on CalendarException catch (e) {
      _rollbackScoped(before, change, e.remote);
      rethrow;
    } catch (_) {
      _rollbackScoped(before, change, null);
      throw CalendarException(failure);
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

  void _requireEdit(String verb) {
    if (!ref.read(currentRoleProvider).canEdit) throw CalendarException('Bạn không có quyền $verb sự kiện');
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
