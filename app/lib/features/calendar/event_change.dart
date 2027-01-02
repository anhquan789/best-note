import 'package:flutter/material.dart';
import '../../l10n/error_l10n.dart';
import '../../l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/utils/drag_time.dart';
import '../../data/models/calendar_event.dart';
import '../../data/providers/calendar_providers.dart';
import '../../data/repositories/calendar_repository.dart';
import 'scope_chooser.dart';

/// Lưu thay đổi giờ của một lần xảy ra [occurrence] sau khi kéo trên lưới giờ: [day] là ngày trên lịch người xem, [startMin]/[endMin] là phút trong ngày.
/// Sự kiện lặp hỏi phạm vi (EVT-SCOPE) rồi sửa theo phạm vi; sự kiện thường sửa thẳng. Lỗi (kể cả xung đột) hiện thông báo, danh sách đã được hoàn lại.
Future<void> saveDraggedTimes(BuildContext context, WidgetRef ref, CalendarEvent occurrence, DateTime day, int startMin, int endMin) async {
  final messenger = ScaffoldMessenger.of(context);
  final l10n = context.l10n;
  final series = ref.read(calendarProvider).asData?.value.eventById(occurrence.id);
  if (series == null || series.allDay) return;
  final viewerTz = ref.read(viewerTzProvider);
  final (start, end) = rangeToUtc(day, startMin, endMin, viewerTz);
  final edited = CalendarEvent.timed(
    id: series.id,
    title: series.title,
    startUtc: start,
    endUtc: end,
    tz: series.tz ?? viewerTz,
    colorIndex: series.colorIndex,
    noteId: series.noteId,
    revision: series.revision,
    rrule: series.rrule,
    exdates: series.exdates,
    location: series.location,
    attendees: series.attendees,
    reminders: series.reminders,
  );
  final notifier = ref.read(calendarProvider.notifier);
  try {
    if (series.isRecurring) {
      final scope = await showEditScopeDialog(context);
      if (scope == null) return;
      await notifier.editScoped(series.id, occurrence.startUtc!, edited, scope);
    } else {
      await notifier.edit(edited);
    }
  } on CalendarException catch (e) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(l10n.errMsg(e.message))));
  }
}
