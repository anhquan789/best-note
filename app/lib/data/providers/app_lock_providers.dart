import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/env/app_env.dart';
import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../fake/fake_app_lock_service.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/note_text_l10n.dart';
import '../security/app_lock.dart';
import '../security/local_auth_app_lock_service.dart';
import '../security/plugin_device_authenticator.dart';
import 'reminder_providers.dart';

const _key = 'pref.appLock';

/// Cổng tới sinh trắc học/mật mã của thiết bị (`local_auth`); test ghi đè bằng cổng giả.
final deviceAuthenticatorProvider = Provider<DeviceAuthenticator>((ref) => PluginDeviceAuthenticator());

/// Dịch vụ xác thực hệ điều hành. Debug/test dùng bản giả; release dùng bản thật qua `local_auth`
/// (không bao giờ rơi âm thầm về bản giả ở release).
final appLockServiceProvider = Provider<AppLockService?>((ref) {
  if (ref.watch(allowFakeRemindersProvider)) return FakeAppLockService();
  return LocalAuthAppLockService(ref.watch(deviceAuthenticatorProvider), reasonText: (r) => lookupAppLocalizations(ref.read(effectiveLocaleProvider)).authReasonText(r, app: ref.read(appEnvProvider).appName));
});

class AppLockState {
  const AppLockState({this.enabled = false, this.locked = false, this.obscure = false, this.available = true, this.timeout = LockTimeout.oneMinute, this.retryAfter});
  final bool enabled, locked, available;

  /// Phải che nội dung (đang khóa, hoặc vừa vào nền để màn hình đa nhiệm không lộ nội dung).
  final bool obscure;
  final LockTimeout timeout;
  final DateTime? retryAfter;
}

class _NoService implements AppLockService {
  @override
  Future<AuthOutcome> authenticate(AuthReason reason) async => AuthOutcome.unavailable;
}

/// Khóa ứng dụng: bọc [AppLockController] (logic thuần, đã có test) + lưu bền "đã bật" và thời gian chờ.
/// Đã bật thì mở app ở trạng thái KHÓA. Không có dịch vụ xác thực thì coi như chưa bật (tránh tự khóa chết người dùng).
class AppLockNotifier extends Notifier<AppLockState> {
  late AppLockController _c;
  bool _available = true;

  @override
  AppLockState build() {
    final service = ref.watch(appLockServiceProvider);
    _available = service != null;
    var enabled = false;
    var timeout = LockTimeout.oneMinute;
    try {
      final raw = ref.read(sharedPreferencesProvider)?.getString(_key);
      if (raw != null) {
        final v = jsonDecode(raw);
        if (v is Map) {
          enabled = v['enabled'] == true;
          timeout = LockTimeout.values.where((t) => t.name == v['timeout']).firstOrNull ?? LockTimeout.oneMinute;
        }
      }
    } catch (_) {}
    _c = AppLockController(service: service ?? _NoService(), now: () => ref.read(clockProvider)().toUtc(), enabled: _available && enabled, timeout: timeout);
    return _snapshot();
  }

  AppLockState _snapshot() => AppLockState(enabled: _c.enabled, locked: _c.locked, obscure: _c.shouldObscureSnapshot, available: _available, timeout: _c.timeout, retryAfter: _c.retryAfter);

  void _persist() {
    final p = ref.read(sharedPreferencesProvider);
    if (p == null) return;
    () async {
      try {
        await p.setString(_key, jsonEncode({'enabled': _c.enabled, 'timeout': _c.timeout.name}));
      } catch (_) {}
    }();
  }

  Future<bool> enable() async {
    if (!_available) return false;
    final ok = await _c.enable();
    state = _snapshot();
    if (ok) _persist();
    return ok;
  }

  Future<bool> disable() async {
    final ok = await _c.disable();
    state = _snapshot();
    if (ok) _persist();
    return ok;
  }

  void setTimeout(LockTimeout t) {
    _c.setTimeout(t);
    state = _snapshot();
    _persist();
  }

  Future<UnlockResult> unlock() async {
    final r = await _c.unlock();
    state = _snapshot();
    return r;
  }

  void onBackgrounded() {
    _c.onBackgrounded();
    state = _snapshot();
  }

  void onResumed() {
    _c.onResumed();
    state = _snapshot();
  }
}

final appLockProvider = NotifierProvider<AppLockNotifier, AppLockState>(AppLockNotifier.new);
