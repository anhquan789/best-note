/// Quyền thông báo của hệ điều hành: chưa hỏi, đã cấp, bị từ chối (còn hỏi lại được, ví dụ Android), bị từ chối vĩnh viễn (chỉ bật được trong Cài đặt, ví dụ iOS sau lần từ chối).
enum ReminderPermission { notDetermined, granted, denied, permanentlyDenied }

/// Bọc sau giao diện để thay được trong test (bản thật: `flutter_local_notifications` / `permission_handler`).
abstract class ReminderPermissionService {
  Future<ReminderPermission> status();
  Future<ReminderPermission> request();
  Future<void> openSettings();
}

/// Dịch vụ giả cho phép giao diện mô phỏng hộp thoại hệ điều hành (SCR-NOTIF-OSPROMPT, chỉ debug): giao diện hỏi người dùng rồi báo kết quả qua [answerNext].
abstract interface class SimulatedPromptService {
  bool get interactive;
  void answerNext(ReminderPermission result);
}

/// Bước tiếp theo của luồng xin quyền: đã có quyền; cần màn giải thích trước (primer); chỉ đường vào Cài đặt; người dùng từ chối (đừng làm phiền nữa).
enum GateOutcome { granted, showPrimer, openSettings, declined }

/// Luồng xin quyền nhắc hẹn. Nguyên tắc: không bật hộp thoại hệ điều hành khi chưa giải thích; không gọi `request()` khi hệ điều hành sẽ không hiện hộp thoại nữa.
class ReminderPermissionGate {
  ReminderPermissionGate(this.service);
  final ReminderPermissionService service;

  Future<ReminderPermission> _status() async {
    try {
      return await service.status();
    } catch (_) {
      return ReminderPermission.notDetermined; // chưa biết: cho người dùng thử, lỗi thật sẽ lộ ra ở bước hỏi
    }
  }

  static GateOutcome _of(ReminderPermission p) => switch (p) {
        ReminderPermission.granted => GateOutcome.granted,
        ReminderPermission.permanentlyDenied => GateOutcome.openSettings,
        ReminderPermission.notDetermined || ReminderPermission.denied => GateOutcome.showPrimer,
      };

  /// Trạng thái hiện tại → bước tiếp theo. Không bao giờ tự mở hộp thoại hệ điều hành.
  Future<GateOutcome> check() async => _of(await _status());

  /// Gọi sau khi người dùng đọc màn giải thích và đồng ý: hỏi hệ điều hành nếu còn hỏi được.
  Future<GateOutcome> requestAfterPrimer() async {
    final current = await _status();
    if (current == ReminderPermission.granted) return GateOutcome.granted;
    if (current == ReminderPermission.permanentlyDenied) return GateOutcome.openSettings;
    final ReminderPermission result;
    try {
      result = await service.request();
    } catch (_) {
      return GateOutcome.declined;
    }
    return switch (result) {
      ReminderPermission.granted => GateOutcome.granted,
      ReminderPermission.permanentlyDenied => GateOutcome.openSettings,
      _ => GateOutcome.declined,
    };
  }

  /// Mở Cài đặt rồi kiểm tra lại khi người dùng quay về.
  Future<GateOutcome> openSettingsAndRecheck() async {
    try {
      await service.openSettings();
    } catch (_) {}
    return check();
  }
}
