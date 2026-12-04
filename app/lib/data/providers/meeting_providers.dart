import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../meeting/meeting_marks.dart';

/// Số ngày trước/sau hôm nay của danh sách "Họp và ghi chú".
const meetingWindowDays = 14;

/// Các cuộc họp trong [meetingWindowDays] ngày quanh hôm nay kèm dấu ghi chú, số việc mở và trích đoạn ghi chú
/// (SCR-MEET-MARKS). Loading/lỗi theo dữ liệu lịch.
final meetingEntriesProvider = Provider.autoDispose<AsyncValue<List<MeetingEntry>>>((ref) => const AsyncLoading());

/// Ghi nhanh một cuộc họp: tạo ghi chú họp (khung chuẩn, nội dung vào mục "Ghi chú") và gắn vào đúng lần họp; trả mã ghi chú.
/// Ném `CalendarException` khi không có quyền sửa hoặc nội dung trống; lỗi lúc gắn thì bỏ ghi chú vừa tạo (không để ghi chú mồ côi).
typedef MeetingQuickNote = Future<String> Function(MeetingEntry entry, String text);

final meetingQuickNoteProvider = Provider<MeetingQuickNote>((ref) => (entry, text) async => throw UnimplementedError());
