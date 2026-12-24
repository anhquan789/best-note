import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/guards.dart' show sessionProvider;
import '../firebase/plugin_functions_gateway.dart';
import '../repositories/auth_repository.dart';
import '../workspace/functions_gateway.dart';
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
