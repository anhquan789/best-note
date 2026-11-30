import 'package:flutter/foundation.dart' show kReleaseMode, visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../fake/fake_calendar_repository.dart';
import '../models/calendar_event.dart';
import '../repositories/calendar_repository.dart';

/// Bản release phải nối repository thật (M4: Drift + Firestore); chỉ debug/test dùng bản giả.
final calendarRepositoryProvider = Provider<CalendarRepository>((ref) {
  if (kReleaseMode) throw UnimplementedError('CalendarRepository thật chưa được nối (M4). Ghi đè calendarRepositoryProvider.');
  return const FakeCalendarRepository();
});

/// Sự kiện đã tải về máy quanh "hôm nay" (đồng hồ thay được trong test).
final calendarProvider = FutureProvider.autoDispose<CalendarData>(
  (ref) => ref.watch(calendarRepositoryProvider).load(ref.watch(clockProvider)()),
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
