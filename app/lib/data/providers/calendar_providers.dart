import 'package:flutter/foundation.dart' show kReleaseMode, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/utils/ids.dart';
import '../fake/fake_calendar_repository.dart';
import '../models/calendar_event.dart';
import '../repositories/calendar_repository.dart';

/// Bản release phải nối repository thật (M4: Drift + Firestore); chỉ debug/test dùng bản giả.
final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  if (kReleaseMode) throw UnimplementedError('CalendarRepository thật chưa được nối (M4). Ghi đè calendarRepositoryProvider.');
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
  Future<CalendarEvent> createTimed({String? id, required String title, required DateTime startUtc, required DateTime endUtc, required String tz, int colorIndex = 0}) async {
    if (!ref.read(currentRoleProvider).canEdit) throw const CalendarException('Bạn không có quyền tạo sự kiện');
    final err = validateEventTitle(title);
    if (err != null) throw CalendarException(err);
    if (!endUtc.isAfter(startUtc)) throw const CalendarException('Giờ kết thúc phải sau giờ bắt đầu.');
    final data = state.asData?.value;
    if (data == null) throw const CalendarException('Lịch chưa tải xong, thử lại sau giây lát.');
    final draft = CalendarEvent.timed(id: id ?? newUuid(), title: title.trim(), startUtc: startUtc, endUtc: endUtc, tz: tz, colorIndex: colorIndex);
    state = AsyncData(data.copyWith(events: [for (final e in _events) if (e.id != draft.id) e, draft]));
    try {
      final saved = await ref.read(calendarRepositoryProvider).createEvent(draft);
      // Ghép vào danh sách hiện tại (có thể đã đổi trong lúc chờ): thay bản nháp bằng bản đã lưu (cùng id).
      final cur = state.asData?.value ?? data;
      state = AsyncData(cur.copyWith(events: [for (final e in cur.events) e.id == draft.id ? saved : e]));
      return saved;
    } on CalendarException {
      _rollback(draft.id);
      rethrow;
    } catch (_) {
      _rollback(draft.id);
      throw const CalendarException('Không lưu được sự kiện. Kiểm tra mạng rồi thử lại.');
    }
  }

  void _rollback(String id) {
    final cur = state.asData?.value;
    if (cur != null) state = AsyncData(cur.copyWith(events: [for (final e in cur.events) if (e.id != id) e]));
  }
}

final calendarProvider = AsyncNotifierProvider.autoDispose<CalendarNotifier, CalendarData>(
  CalendarNotifier.new,
  retry: (_, _) => null,
  // Để ProviderScope lồng nhau (kịch bản debug) ghi đè được repository.
  dependencies: [calendarRepositoryProvider],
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
