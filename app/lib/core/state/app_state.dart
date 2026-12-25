import 'dart:ui' show Locale;

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/workspace_role.dart';
import '../utils/calendar_labels.dart';
import '../services/connectivity_service.dart';
import 'prefs.dart';

/// Ngoại tuyến theo trạng thái mạng thật của thiết bị ([ConnectivityService]). Chưa biết thì coi là có mạng (không nháy banner lúc mở app);
/// sự kiện mạng luôn thắng kết quả kiểm tra ban đầu về muộn. `set` chỉ để mô phỏng trong công cụ debug và test.
class OfflineNotifier extends Notifier<bool> {
  @override
  bool build() {
    final service = ref.watch(connectivityServiceProvider);
    var gotEvent = false;
    final sub = service.onChanged.listen((online) {
      gotEvent = true;
      state = !online;
    });
    ref.onDispose(sub.cancel);
    service.isOnline().then((online) {
      if (!gotEvent && ref.mounted) state = !online;
    }, onError: (Object _) {});
    return false;
  }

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

  /// Bình luận: từ Người bình luận trở lên (khớp `canComment` trong `firebase/permissions.json`).
  bool get canComment => canEdit || this == WorkspaceRole.commenter;
}

/// Đồng hồ có thể thay trong test (hạn thùng rác, v.v.).
final clockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

/// Múi giờ IANA của người xem: lựa chọn ở Hồ sơ, chưa chọn thì múi giờ của máy, không đọc được thì [defaultViewerTz].
final viewerTzProvider = Provider<String>((ref) => ref.watch(profileTzProvider) ?? ref.watch(deviceTzProvider) ?? defaultViewerTz);

/// Ngôn ngữ giao diện đang dùng (đã suy ra từ lựa chọn trong Cài đặt › Ngôn ngữ, xem `prefs.dart`).
final localeProvider = Provider<Locale>((ref) => ref.watch(effectiveLocaleProvider));

/// Ngày đầu tuần theo `DateTime.weekday`, từ cài đặt vùng: chọn rõ thì theo đó; "theo ngôn ngữ" thì tiếng Việt → Thứ Hai, còn lại → Chủ Nhật.
final firstDayProvider = Provider<int>((ref) => switch (ref.watch(firstDayChoiceProvider)) {
      FirstDayChoice.monday => DateTime.monday,
      FirstDayChoice.sunday => DateTime.sunday,
      FirstDayChoice.saturday => DateTime.saturday,
      FirstDayChoice.auto => ref.watch(localeProvider).languageCode == 'vi' ? DateTime.monday : DateTime.sunday,
    });

/// Giờ 24 giờ hay 12 giờ.
final use24HourProvider = Provider<bool>((ref) => switch (ref.watch(timeFormatChoiceProvider)) {
      TimeFormatChoice.h24 => true,
      TimeFormatChoice.h12 => false,
      TimeFormatChoice.auto => ref.watch(localeProvider).languageCode != 'en',
    });

final calendarLabelsProvider = Provider<CalendarLabels>((ref) => CalendarLabels(ref.watch(localeProvider), use24h: ref.watch(use24HourProvider)));
