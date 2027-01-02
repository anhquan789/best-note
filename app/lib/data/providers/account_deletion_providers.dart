import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/models/workspace_role.dart';
import '../../core/router/guards.dart' show SessionNotifier, sessionProvider;
import '../local/local_workspace_store.dart' show localWorkspaceId;
import '../workspace/leave_shared.dart';
import 'cloud_workspace_providers.dart';
import 'workspace_admin_providers.dart' show workspaceAdminRepositoryProvider;
import '../../core/state/prefs.dart' show sharedPreferencesProvider;
import '../db/database_file_name.dart' show encodeUidForKey;
import '../repositories/auth_repository.dart';
import '../sync/account_deletion.dart';
import '../workspace/workspace_policy.dart' show WorkspaceSummary;
import 'auth_providers.dart';
import 'sync_providers.dart';
import 'workspace_peers.dart' show peersCacheProvider;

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
  final functions = ref.watch(functionsGatewayProvider);
  return AccountDeleter(
    leaveShared: functions == null ? null : () => leaveSharedWorkspaces(store: store, functions: functions, uid: user.id),
    service: AccountDeletionService(store: store, uid: user.id),
    auth: _ExpectedExitAuth(auth, ref.read(sessionProvider.notifier), () => ref.read(peersCacheProvider).forgetAccount(user.id)),
    marker: PrefsPendingDeletionMarker(
      ref.read(sharedPreferencesProvider),
      user.id,
    ),
    stopSync: () => ref.read(syncOptInProvider.notifier).disable(),
  );
});

/// Bọc [AccountAuth]: xóa tài khoản làm mất phiên do chính người dùng, nên báo trước để không bị coi là hết phiên (Q217).
class _ExpectedExitAuth implements AccountAuth {
  _ExpectedExitAuth(this._inner, this._session, this._forgetPeers);
  final AccountAuth _inner;
  final SessionNotifier _session;

  /// Quên tên người khác đã nhớ trên máy (Q385).
  final Future<void> Function() _forgetPeers;

  @override
  List<AuthProviderKind> get reauthMethods => _inner.reauthMethods;
  @override
  bool get appleAccessRemovedByHand => _inner.appleAccessRemovedByHand;
  @override
  Future<void> reauthenticateWithPassword(String password) => _inner.reauthenticateWithPassword(password);
  @override
  Future<void> reauthenticateWithProvider(AuthProviderKind kind) => _inner.reauthenticateWithProvider(kind);
  @override
  Future<void> revokeProviderAccess() => _inner.revokeProviderAccess();
  @override
  Future<void> deleteAccount() async {
    _session.expectSessionLoss();
    try {
      await _forgetPeers(); // trước khi mất phiên; việc xóa có hỏng thì chỉ phải hỏi lại máy chủ
      await _inner.deleteAccount();
    } catch (_) {
      _session.cancelExpectedLoss();
      rethrow;
    }
  }
}

/// Điều cần báo trước khi xóa tài khoản: không gian chung còn làm chủ (chặn việc xóa) và đang chờ xóa (sau đó không ai hoàn tác được).
class AccountDeletionImpact {
  const AccountDeletionImpact({this.blocking = const [], this.pending = const [], this.owned = const []});
  final List<String> blocking, pending;

  /// Không gian còn chặn việc xóa (cùng thứ tự với [blocking]), kèm mã để mở đúng màn chuyển quyền/xóa.
  final List<WorkspaceSummary> owned;
}

/// Không đọc được (ngoại tuyến...) thì không cảnh báo trước; lúc xóa máy chủ vẫn kiểm và từ chối.
final accountDeletionImpactProvider = FutureProvider.autoDispose<AccountDeletionImpact>((ref) async {
  if (ref.watch(cloudAdminUidProvider) == null) return const AccountDeletionImpact();
  final repo = ref.watch(workspaceAdminRepositoryProvider);
  if (repo == null) return const AccountDeletionImpact();
  final owned = [for (final w in await repo.loadAll()) if (w.id != localWorkspaceId && w.role == WorkspaceRole.owner) w];
  return AccountDeletionImpact(owned: [for (final w in owned) if (!w.pendingDeletion) w], blocking: [for (final w in owned) if (!w.pendingDeletion) w.name], pending: [for (final w in owned) if (w.pendingDeletion) w.name]);
}, retry: (_, _) => null);

/// Lúc mở app: nếu lần trước xóa dở thì chạy tiếp (chỉ khi máy này có dấu; không có dấu thì không gọi mạng). Lỗi được nuốt, dấu giữ nguyên.
final accountDeletionResumeProvider = FutureProvider<bool>(
  (ref) async =>
      await ref.watch(accountDeleterProvider)?.resumeIfPending() ?? false,
);
