import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sync_providers.dart';

/// Khoảng ngày (bao gồm) màn đang mở cần, ngoài khoảng nền quanh hôm nay; null = chỉ cần khoảng nền (Q299).
class CalendarRangeNotifier extends Notifier<(DateTime, DateTime)?> {
  @override
  (DateTime, DateTime)? build() => null;

  /// Màn cần thấy [from]..[to]. Đã nằm trong khoảng đang nạp thì không đổi; chưa thì nạp rộng thêm hai tháng mỗi phía
  /// để vuốt tiếp vài lần không phải đọc lại.
  void need(DateTime from, DateTime to) {
    final cur = state;
    if (cur != null && !from.isBefore(cur.$1) && !to.isAfter(cur.$2)) return;
    state = (DateTime(from.year, from.month - 2, 1), DateTime(to.year, to.month + 3, 0));
  }
}

final calendarRangeProvider = NotifierProvider<CalendarRangeNotifier, (DateTime, DateTime)?>(CalendarRangeNotifier.new);

/// Sự kiện cần giữ dù nằm ngoài mọi khoảng: vừa tạo, vừa sửa, hay mở thẳng bằng đường dẫn.
class CalendarPinsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() => const {};
  void add(String id) {
    if (!state.contains(id)) state = {...state, id};
  }
}

final calendarPinsProvider = NotifierProvider<CalendarPinsNotifier, Set<String>>(CalendarPinsNotifier.new);

/// Đang bật đồng bộ mà chưa đồng bộ xong lần nào: dữ liệu trong máy có thể còn thiếu.
final firstPullPendingProvider = Provider<bool>((ref) => ref.watch(syncEligibleProvider) && ref.watch(syncStatusProvider).asData?.value.lastSyncedAt == null);
