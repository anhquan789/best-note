// Khóa từng ghi chú (SCR-NOTE-LOCK, Gói WP-05). Logic thuần; xác thực qua [AppLockService] (sinh trắc học / mã thiết bị).

import 'dart:convert';

import 'app_lock.dart';

/// Khóa lại sau bao lâu kể từ lúc mở khóa: ngay (khi rời ghi chú hoặc app vào nền), 1 phút, 5 phút.
enum NoteRelock {
  immediately(Duration.zero),
  oneMinute(Duration(minutes: 1)),
  fiveMinutes(Duration(minutes: 5));

  const NoteRelock(this.duration);
  final Duration duration;
}

class NoteLockSettings {
  const NoteLockSettings({this.enabled = false, this.hidePreview = true, this.relock = NoteRelock.oneMinute});
  final bool enabled, hidePreview;
  final NoteRelock relock;

  /// Nội dung ghi chú phải bị che khỏi danh sách, tìm kiếm, liên kết ngược (cùng quy tắc xóa `preview`).
  bool get hidesContent => enabled && hidePreview;

  NoteLockSettings copyWith({bool? enabled, bool? hidePreview, NoteRelock? relock}) => NoteLockSettings(enabled: enabled ?? this.enabled, hidePreview: hidePreview ?? this.hidePreview, relock: relock ?? this.relock);
  Map<String, Object?> toJson() => {'enabled': enabled, 'hidePreview': hidePreview, 'relock': relock.name};

  @override
  bool operator ==(Object other) => other is NoteLockSettings && other.enabled == enabled && other.hidePreview == hidePreview && other.relock == relock;
  @override
  int get hashCode => Object.hash(enabled, hidePreview, relock);
}

/// Đọc cấu hình từ JSON đã lưu; hỏng/thiếu/sai kiểu thì trả mặc định (chưa khóa).
NoteLockSettings decodeNoteLock(Object? raw) {
  if (raw is! Map) return const NoteLockSettings();
  return NoteLockSettings(
    enabled: raw['enabled'] == true,
    hidePreview: raw['hidePreview'] is bool ? raw['hidePreview'] as bool : true,
    relock: NoteRelock.values.where((r) => r.name == raw['relock']).firstOrNull ?? NoteRelock.oneMinute,
  );
}

/// Chỉ lưu các ghi chú đang bật khóa.
String encodeNoteLocks(Map<String, NoteLockSettings> all) => jsonEncode({for (final e in all.entries) if (e.value.enabled) e.key: e.value.toJson()});

Map<String, NoteLockSettings> decodeNoteLocks(String? raw) {
  if (raw == null) return const {};
  try {
    final v = jsonDecode(raw);
    if (v is! Map) return const {};
    return {for (final e in v.entries) if (e.key is String && decodeNoteLock(e.value).enabled) e.key as String: decodeNoteLock(e.value)};
  } catch (_) {
    return const {};
  }
}

/// Phiên mở khóa các ghi chú. Chỉ [AuthOutcome.success] mới mở; hủy/không hỗ trợ/lỗi plugin đều GIỮ KHÓA. Sai [maxAttempts] lần liên tiếp thì chờ [cooldown].
class NoteLockSession {
  NoteLockSession({required this.service, required this.now});
  final AppLockService service;
  final DateTime Function() now;

  static const maxAttempts = 3;
  static const cooldown = Duration(seconds: 30);

  final _unlockedAt = <String, DateTime>{};
  final _failed = <String, int>{};
  final _retryAfter = <String, DateTime>{};

  bool isLocked(String noteId, NoteLockSettings s) {
    if (!s.enabled) return false;
    final at = _unlockedAt[noteId];
    if (at == null) return true;
    if (s.relock == NoteRelock.immediately) return false;
    final elapsed = now().difference(at);
    return elapsed.isNegative || elapsed >= s.relock.duration;
  }

  DateTime? retryAfter(String noteId) => _retryAfter[noteId];

  Future<UnlockResult> unlock(String noteId, NoteLockSettings s, {AuthReason reason = AuthReason.openNote}) async {
    if (!s.enabled) return UnlockResult.success;
    var until = _retryAfter[noteId];
    // Giờ máy bị chỉnh lùi: không chờ lâu hơn mức phạt (Q321).
    if (until != null && until.difference(now()) > cooldown) until = _retryAfter[noteId] = now().add(cooldown);
    if (until != null && now().isBefore(until)) return UnlockResult.tooManyAttempts;
    AuthOutcome out;
    try {
      out = await service.authenticate(reason);
    } catch (_) {
      out = AuthOutcome.failed;
    }
    switch (out) {
      case AuthOutcome.success:
        _unlockedAt[noteId] = now();
        _failed.remove(noteId);
        _retryAfter.remove(noteId);
        return UnlockResult.success;
      case AuthOutcome.cancelled:
        return UnlockResult.cancelled;
      case AuthOutcome.unavailable:
        return UnlockResult.unavailable;
      case AuthOutcome.failed:
        final n = (_failed[noteId] ?? 0) + 1;
        _failed[noteId] = n;
        if (n >= maxAttempts) _retryAfter[noteId] = now().add(cooldown);
        return UnlockResult.failed;
    }
  }

  /// Coi như vừa mở khóa (người dùng đang xem ghi chú và vừa bật khóa nên không bị khóa văng ra ngay).
  void markUnlocked(String noteId) => _unlockedAt[noteId] = now();

  /// Khóa lại ngay ghi chú này (rời màn hình ghi chú).
  void lockNow(String noteId) => _unlockedAt.remove(noteId);

  /// App vào nền: khóa lại các ghi chú cấu hình "Ngay".
  void onBackgrounded(Map<String, NoteLockSettings> all) {
    for (final e in all.entries) {
      if (e.value.relock == NoteRelock.immediately) _unlockedAt.remove(e.key);
    }
  }
}
