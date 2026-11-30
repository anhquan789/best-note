import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/workspace_role.dart';
import '../utils/calendar_labels.dart';
import 'prefs.dart';

/// TODO(M1): nối với connectivity_plus; hiện mặc định có mạng và test có thể ghi đè.
class OfflineNotifier extends Notifier<bool> {
  @override
  bool build() => false;
  void set(bool v) => state = v;
}

final offlineProvider = NotifierProvider<OfflineNotifier, bool>(OfflineNotifier.new);

/// Vai trò của người dùng trong không gian đang mở; điều khiển nút hiển thị (docs/APP-FLOW mục 3.4).
/// Mặc định ít quyền nhất: nếu M1 quên nối vai trò thật thì không ai thấy nút tạo/sửa.
/// Debug/test tự nâng quyền bằng provider override (xem main.dart).
/// TODO(M1): đọc từ members/{uid}.role của không gian hiện tại.
class CurrentRoleNotifier extends Notifier<WorkspaceRole> {
  @override
  WorkspaceRole build() => WorkspaceRole.viewer;
  void set(WorkspaceRole r) => state = r;
}

final currentRoleProvider = NotifierProvider<CurrentRoleNotifier, WorkspaceRole>(CurrentRoleNotifier.new);

extension WorkspaceRolePermissions on WorkspaceRole {
  /// Tạo và sửa ghi chú: từ Người chỉnh sửa trở lên.
  /// Xóa vĩnh viễn, quản lý thành viên: Chủ sở hữu và Quản trị viên.
  bool get canAdmin => this == WorkspaceRole.owner || this == WorkspaceRole.admin;
  bool get canEdit => this == WorkspaceRole.owner || this == WorkspaceRole.admin || this == WorkspaceRole.editor;
}

/// Đồng hồ có thể thay trong test (hạn thùng rác, v.v.).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Múi giờ IANA của người xem. TODO(prefs): lấy từ thiết bị (flutter_timezone) và cài đặt vùng; hiện cố định để test ổn định.
final viewerTzProvider = Provider<String>((ref) => 'Asia/Ho_Chi_Minh');

/// Ngôn ngữ giao diện đang dùng (đã suy ra từ lựa chọn trong Cài đặt › Ngôn ngữ, xem `prefs.dart`).
final localeProvider = Provider<Locale>((ref) => ref.watch(effectiveLocaleProvider));

/// Ngày đầu tuần theo `DateTime.weekday`. TODO(prefs): theo cài đặt vùng; mặc định Thứ Hai.
final firstDayProvider = Provider<int>((ref) => DateTime.monday);

final calendarLabelsProvider = Provider<CalendarLabels>((ref) => CalendarLabels(ref.watch(localeProvider)));
