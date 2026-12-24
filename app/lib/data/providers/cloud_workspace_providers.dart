import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../workspace/functions_gateway.dart';

final functionsGatewayProvider = Provider<FunctionsGateway?>((ref) => null);

/// Mã người dùng khi quản trị không gian chạy trên máy chủ; null thì dùng kho cục bộ hoặc bản giả.
final cloudAdminUidProvider = Provider<String?>((ref) => null);
