import 'package:flutter/material.dart';

import '../../core/utils/calendar_labels.dart';

/// NOTIF-REMINDER — sheet chọn các lời nhắc "trước N phút" của sự kiện. Trả về danh sách chuẩn hóa (tăng dần); null khi hủy/đóng.
/// [startUtc]: giờ bắt đầu của lần xảy ra dùng để xem trước giờ nhắc; [now] để đánh dấu lần đã qua.
Future<List<int>?> showReminderSheet(
  BuildContext context, {
  required List<int> initial,
  required bool canEdit,
  required DateTime startUtc,
  required String viewerTz,
  required DateTime now,
  CalendarLabels labels = const CalendarLabels(Locale('vi')),
}) =>
    throw UnimplementedError();
