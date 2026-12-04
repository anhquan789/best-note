import 'package:flutter/material.dart';

import '../../data/calendar/time_steps.dart';

/// SCR-CAL-TIME (Gói WP-08) — bảng chọn giờ bước 15 phút. Trả về khoảng giờ mới; null khi hủy.
Future<DayRange?> showTimeSheet(
  BuildContext context, {
  required DayRange range,
  required bool editEnd,
  required bool canEdit,
  required DateTime day,
  required String zone,
}) async =>
    null;
