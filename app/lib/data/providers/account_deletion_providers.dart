import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/router/guards.dart' show sessionProvider;
import '../../core/state/prefs.dart' show sharedPreferencesProvider;
import '../db/database_file_name.dart' show encodeUidForKey;
import '../repositories/auth_repository.dart';
import '../sync/account_deletion.dart';
import 'auth_providers.dart';
import 'sync_providers.dart';

/// Đăng nhập thật (Firebase email/mật khẩu) có thể xác minh lại và xóa; null ở phiên cục bộ và bản giả.
final accountAuthProvider = Provider<AccountAuth?>((ref) {
  final r = ref.watch(authRepositoryProvider);
  return r is AccountAuth ? r as AccountAuth : null;
});

/// Dấu "đang xóa tài khoản" lưu ở máy theo từng tài khoản (khóa kèm mã tài khoản đã mã hóa).
class PrefsPendingDeletionMarker implements PendingDeletionMarker {
  PrefsPendingDeletionMarker(this._prefs, String uid)
    : _key = 'pref.deletePending.${encodeUidForKey(uid)}';
  final SharedPreferences? _prefs;
  final String _key;
  bool _memory = false;

  @override
  bool get isSet => _prefs?.getBool(_key) ?? _memory;

  @override
  Future<void> set() async {
    _memory = true;
    await _prefs?.setBool(_key, true);
  }

  @override
  Future<void> clear() async {
    _memory = false;
    await _prefs?.remove(_key);
  }
}

/// Điều phối xóa tài khoản đám mây + tài khoản đăng nhập. Null khi không có tài khoản thật đang đăng nhập hoặc chưa có máy chủ (không có gì để xóa ở đám mây).
final accountDeleterProvider = Provider<AccountDeleter?>((ref) {
  ref.watch(sessionProvider.select((s) => s.signedIn));
  final auth = ref.watch(accountAuthProvider);
  final store = ref.watch(docStoreProvider);
  final user = ref.watch(authRepositoryProvider).currentUser;
  if (auth == null || store == null || user == null) return null;
  return AccountDeleter(
    service: AccountDeletionService(store: store, uid: user.id),
    auth: auth,
    marker: PrefsPendingDeletionMarker(
      ref.read(sharedPreferencesProvider),
      user.id,
    ),
    stopSync: () => ref.read(syncOptInProvider.notifier).disable(),
  );
});

/// Lúc mở app: nếu lần trước xóa dở thì chạy tiếp (chỉ khi máy này có dấu; không có dấu thì không gọi mạng). Lỗi được nuốt, dấu giữ nguyên.
final accountDeletionResumeProvider = FutureProvider<bool>(
  (ref) async =>
      await ref.watch(accountDeleterProvider)?.resumeIfPending() ?? false,
);
