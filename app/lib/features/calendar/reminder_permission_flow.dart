import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Luồng xin quyền thông báo cho lời nhắc: đã cấp → true; chưa hỏi → màn giải thích (NOTIF-PRIMER) rồi hộp thoại hệ điều hành;
/// đã từ chối vĩnh viễn → màn "Thông báo đang tắt" (NOTIF-DENIED). Trả true khi cuối cùng đã được cấp quyền.
Future<bool> ensureReminderPermission(BuildContext context, WidgetRef ref) => throw UnimplementedError();
