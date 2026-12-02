import 'package:flutter/material.dart';

import '../../data/models/member.dart';

/// Kết quả sheet giao việc: người nhận ('' = chưa giao), ngày hạn và giờ hạn (phút trong ngày; null = chỉ có ngày).
class AssignResult {
  const AssignResult({required this.assigneeId, required this.due, this.timeMinutes});
  final String assigneeId;
  final DateTime due;
  final int? timeMinutes;
}

/// SCR-DAY-ASSIGN — giao việc và đặt hạn cho một việc trong ghi chú. Trả về lựa chọn; null khi hủy/đóng.
Future<AssignResult?> showAssignTaskSheet(
  BuildContext context, {
  required String taskTitle,
  required List<Member> members,
  required String initialAssignee,
  required DateTime initialDue,
  int? initialTimeMinutes,
  required DateTime today,
  required bool canEdit,
}) =>
    throw UnimplementedError();
