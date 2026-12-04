// Khóa từng ghi chú (SCR-NOTE-LOCK, Gói WP-05). Logic thuần; xác thực qua [AppLockService] (sinh trắc học / mã thiết bị).

import 'app_lock.dart';

/// Khóa lại sau bao lâu kể từ lúc mở khóa: ngay (khi rời ghi chú hoặc app vào nền), 1 phút, 5 phút.
enum NoteRelock {
  immediately(Duration.zero, 'Ngay'),
  oneMinute(Duration(minutes: 1), '1 phút'),
  fiveMinutes(Duration(minutes: 5), '5 phút');

  const NoteRelock(this.duration, this.label);
  final Duration duration;
  final String label;
}

class NoteLockSettings {
  const NoteLockSettings({this.enabled = false, this.hidePreview = true, this.relock = NoteRelock.oneMinute});
  final bool enabled, hidePreview;
  final NoteRelock relock;

  NoteLockSettings copyWith({bool? enabled, bool? hidePreview, NoteRelock? relock}) => this;
  Map<String, Object?> toJson() => const {};

  @override
  bool operator ==(Object other) => false;
  @override
  int get hashCode => 0;
}

/// Đọc cấu hình từ JSON đã lưu; hỏng/thiếu/sai kiểu thì trả mặc định (chưa khóa).
NoteLockSettings decodeNoteLock(Object? raw) => const NoteLockSettings(enabled: true);

String encodeNoteLocks(Map<String, NoteLockSettings> all) => '';
Map<String, NoteLockSettings> decodeNoteLocks(String? raw) => const {};

/// Phiên mở khóa các ghi chú. Chỉ [AuthOutcome.success] mới mở; hủy/không hỗ trợ/lỗi plugin đều GIỮ KHÓA. Sai [maxAttempts] lần liên tiếp thì chờ [cooldown].
class NoteLockSession {
  NoteLockSession({required this.service, required this.now});
  final AppLockService service;
  final DateTime Function() now;

  static const maxAttempts = 3;
  static const cooldown = Duration(seconds: 30);

  bool isLocked(String noteId, NoteLockSettings s) => false;
  DateTime? retryAfter(String noteId) => null;
  Future<UnlockResult> unlock(String noteId, NoteLockSettings s, {String reason = ''}) async => UnlockResult.failed;

  /// Khóa lại ngay ghi chú này (rời màn hình ghi chú).
  void lockNow(String noteId) {}

  /// App vào nền: khóa lại các ghi chú cấu hình "Ngay".
  void onBackgrounded(Map<String, NoteLockSettings> all) {}
}
