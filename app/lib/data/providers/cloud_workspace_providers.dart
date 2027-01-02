import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/guards.dart' show sessionProvider;
import '../../core/state/app_state.dart' show offlineProvider;
import '../../core/state/prefs.dart' show sharedPreferencesProvider;
import '../firebase/plugin_functions_gateway.dart';
import '../repositories/auth_repository.dart';
import '../workspace/functions_gateway.dart';
import '../workspace/pending_profile_name.dart';
import '../workspace/publish_profile.dart';
import 'auth_providers.dart';
import 'database_providers.dart' show useLocalDataProvider;
import 'sync_providers.dart' show docStoreProvider;

final functionsGatewayProvider = Provider<FunctionsGateway?>((ref) => ref.watch(firebaseReadyProvider) ? PluginFunctionsGateway() : null);

/// Mã người dùng khi quản trị không gian chạy trên máy chủ (dữ liệu thật + tài khoản đăng nhập thật + có máy chủ); null thì dùng kho cục bộ hoặc bản giả.
final cloudAdminUidProvider = Provider<String?>((ref) {
  if (!ref.watch(useLocalDataProvider)) return null;
  ref.watch(sessionProvider.select((s) => s.signedIn));
  final auth = ref.watch(authRepositoryProvider);
  if (auth is! AccountAuth || ref.watch(docStoreProvider) == null || ref.watch(functionsGatewayProvider) == null) return null;
  return auth.currentUser?.id;
});

final pendingProfileNamesProvider = Provider<PendingProfileNames>((ref) => PendingProfileNames(ref.watch(sharedPreferencesProvider)));

/// Đẩy tên hiển thị của tài khoản đang đăng nhập; null khi không có tài khoản thật (tên chỉ lưu trên máy).
final profileNameSyncProvider = Provider<ProfileNameSync?>((ref) {
  final uid = ref.watch(cloudAdminUidProvider);
  if (uid == null) return null;
  final auth = ref.watch(authRepositoryProvider);
  if (auth is! ProfileNamePublisher) return null;
  final store = ref.watch(docStoreProvider)!, functions = ref.watch(functionsGatewayProvider)!;
  return ProfileNameSync(
    uid: uid,
    pending: ref.watch(pendingProfileNamesProvider),
    isCurrentUser: () => auth.currentUser?.id == uid,
    push: (name) => publishProfileName(auth: auth as ProfileNamePublisher, store: store, functions: functions, uid: uid, name: name),
  );
});

/// Đẩy tên hiển thị mới lên tài khoản và không gian chung; lỗi ném ra và được nhớ để đẩy lại.
final publishProfileNameProvider = Provider<Future<void> Function(String name)?>((ref) => ref.watch(profileNameSyncProvider)?.publish);

/// Đẩy lại tên chưa đẩy khi mở app (đã đăng nhập) hoặc có mạng lại. `bootstrap` theo dõi provider này.
final profileNameRetryProvider = Provider<void>((ref) {
  final sync = ref.watch(profileNameSyncProvider);
  if (sync == null || ref.watch(offlineProvider)) return;
  Future.microtask(sync.resume);
});
