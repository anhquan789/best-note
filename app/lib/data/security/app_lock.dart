import 'dart:async';

/// Kết quả một lần xác thực của hệ điều hành (sinh trắc học hoặc mật mã thiết bị).
enum AuthOutcome { success, failed, cancelled, unavailable }

/// Bọc sau giao diện để thay được trong test (bản thật: `local_auth`).
/// Lý do hiện trong hộp thoại xác thực của hệ điều hành; chữ lấy từ ARB theo ngôn ngữ (`authReasonText`), không nằm ở tầng dữ liệu.
enum AuthReason { unlockApp, enableLock, disableLock, openNote }

abstract class AppLockService {
  Future<AuthOutcome> authenticate(AuthReason reason);
}

/// Sau bao lâu ở nền thì khóa lại.
enum LockTimeout {
  immediately(Duration.zero),
  oneMinute(Duration(minutes: 1)),
  fiveMinutes(Duration(minutes: 5)),
  fifteenMinutes(Duration(minutes: 15));

  const LockTimeout(this.duration);
  final Duration duration;
}

enum UnlockResult { success, failed, cancelled, unavailable, tooManyAttempts }

const _freeAttempts = 5;
const _baseCooldown = Duration(seconds: 30);
const _maxCooldown = Duration(minutes: 15);

/// Điều khiển khóa app. Thời gian qua [now] (không gọi đồng hồ hệ thống trực tiếp). Nguyên tắc an toàn: chỉ [AuthOutcome.success] mới mở khóa;
/// mọi tình huống lạ (hủy, thiết bị không hỗ trợ, plugin lỗi, đồng hồ bị chỉnh lùi) đều GIỮ KHÓA.
class AppLockController {
  AppLockController({required this.service, required this.now, required bool enabled, required this.timeout})
      : _enabled = enabled,
        _locked = enabled;

  final AppLockService service;
  final DateTime Function() now;
  bool _enabled, _locked;

  /// Sau bao lâu ở nền thì khóa lại (đổi được bất cứ lúc nào, có hiệu lực từ lần vào nền kế tiếp).
  LockTimeout timeout;
  DateTime? _backgroundedAt, _retryAfter;
  int _failed = 0;
  Future<UnlockResult>? _inflight;

  bool get locked => _locked;
  bool get enabled => _enabled;
  int get failedAttempts => _failed;

  /// Chưa tới giờ này thì không cho thử mở khóa nữa (sau nhiều lần thất bại liên tiếp).
  DateTime? get retryAfter => _retryAfter;

  /// Phải che nội dung trong màn hình đa nhiệm: đang khóa, hoặc vừa vào nền (ảnh chụp lấy ngay lúc vào nền, trước khi hết thời gian chờ).
  bool get shouldObscureSnapshot => _enabled && (_locked || _backgroundedAt != null);

  void setTimeout(LockTimeout t) => timeout = t;

  /// Chỉ ghi mốc LẦN ĐẦU vào nền (các sự kiện inactive → paused liên tiếp không được kéo dài thời gian chờ).
  void onBackgrounded() {
    if (_enabled) _backgroundedAt ??= now();
  }

  /// Quay lại: khóa nếu đã ở nền đủ [LockTimeout.duration] hoặc đồng hồ bị chỉnh lùi (không để người khác kéo dài bằng cách đổi giờ).
  void onResumed() {
    final bg = _backgroundedAt;
    _backgroundedAt = null;
    if (!_enabled || bg == null || _locked) return;
    final elapsed = now().difference(bg);
    if (elapsed.isNegative || elapsed >= timeout.duration) _locked = true;
  }

  Future<UnlockResult> _auth(AuthReason reason) async {
    var until = _retryAfter;
    // Giờ máy bị chỉnh lùi: không chờ lâu hơn mức phạt tối đa (Q321).
    if (until != null && until.difference(now()) > _maxCooldown) until = _retryAfter = now().add(_maxCooldown);
    if (until != null && now().isBefore(until)) return UnlockResult.tooManyAttempts;
    AuthOutcome out;
    try {
      out = await service.authenticate(reason);
    } catch (_) {
      out = AuthOutcome.failed;
    }
    switch (out) {
      case AuthOutcome.success:
        _failed = 0;
        _retryAfter = null;
        return UnlockResult.success;
      case AuthOutcome.cancelled:
        return UnlockResult.cancelled;
      case AuthOutcome.unavailable:
        return UnlockResult.unavailable;
      case AuthOutcome.failed:
        _failed++;
        if (_failed >= _freeAttempts) {
          final secs = _baseCooldown.inSeconds * (1 << (_failed - _freeAttempts).clamp(0, 20));
          final cooldown = Duration(seconds: secs).compareTo(_maxCooldown) > 0 ? _maxCooldown : Duration(seconds: secs);
          _retryAfter = now().add(cooldown);
        }
        return UnlockResult.failed;
    }
  }

  /// Mở khóa bằng xác thực của hệ điều hành. Hai lần gọi chồng nhau chỉ mở một hộp thoại.
  Future<UnlockResult> unlock() {
    if (!_locked) return Future.value(UnlockResult.success);
    return _inflight ??= _auth(AuthReason.unlockApp).then((r) {
      if (r == UnlockResult.success) _locked = false;
      return r;
    }).whenComplete(() => _inflight = null);
  }

  /// Bật khóa: cần xác thực thành công trước (tránh tự khóa mình ngoài ý muốn trên máy không có sinh trắc học/mật mã).
  Future<bool> enable() async {
    if (await _auth(AuthReason.enableLock) != UnlockResult.success) return false;
    _enabled = true;
    _locked = false;
    return true;
  }

  /// Tắt khóa: cũng cần xác thực thành công (ai cầm máy đang mở cũng không tắt được).
  Future<bool> disable() async {
    if (!_enabled) return true;
    if (await _auth(AuthReason.disableLock) != UnlockResult.success) return false;
    _enabled = false;
    _locked = false;
    return true;
  }
}
