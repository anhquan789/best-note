import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/calendar_event.dart';
import '../../../data/providers/calendar_range_providers.dart';

/// Màn đang mở cần thấy [from]..[to] mà dữ liệu chưa nạp tới đó thì xin nạp thêm (Q299). Chỉ màn đang ở trên cùng xin,
/// để hai màn chồng nhau không giành nhau khoảng nạp. Gọi trong `build`.
void needCalendarRange(BuildContext context, WidgetRef ref, CalendarData? data, DateTime from, DateTime to) {
  if (data == null || !data.local || (data.loaded(from) && data.loaded(to))) return;
  if (!TickerMode.valuesOf(context).enabled || !(ModalRoute.of(context)?.isCurrent ?? true)) return;
  final notifier = ref.read(calendarRangeProvider.notifier);
  WidgetsBinding.instance.addPostFrameCallback((_) => notifier.need(from, to));
}
