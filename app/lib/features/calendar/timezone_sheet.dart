import 'package:flutter/material.dart';

import '../../core/utils/calendar_labels.dart';

/// SCR-CAL-TZ — chọn múi giờ của sự kiện; thẻ quy đổi giờ của [atUtc] giữa múi giờ người xem [viewerTz] và múi giờ đang chọn. Trả về mã IANA; null khi hủy.
Future<String?> showTimeZoneSheet(
  BuildContext context, {
  required String current,
  required String viewerTz,
  required DateTime atUtc,
  required bool canEdit,
  CalendarLabels labels = const CalendarLabels(Locale('vi')),
}) =>
    throw UnimplementedError();
