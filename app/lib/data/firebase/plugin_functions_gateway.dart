// coverage:ignore-file
import 'package:cloud_functions/cloud_functions.dart';

import '../workspace/functions_gateway.dart';

/// [FunctionsGateway] thật trên plugin `cloud_functions`, vùng `asia-east1` (lớp mỏng: chuyển kiểu và ánh xạ lỗi).
/// Hợp đồng được kiểm trên Functions Emulator qua HTTP; lớp này CHƯA được kiểm với Functions đã deploy (chủ dự án deploy).
class PluginFunctionsGateway implements FunctionsGateway {
  PluginFunctionsGateway([this._given]);
  final FirebaseFunctions? _given;
  late final FirebaseFunctions _functions = _given ?? FirebaseFunctions.instanceFor(region: 'asia-east1');

  @override
  Future<Map<String, Object?>> call(String name, Map<String, Object?> data) async {
    try {
      final res = await _functions.httpsCallable(name).call<Object?>(data);
      final body = res.data;
      return body is Map ? {for (final e in body.entries) '${e.key}': e.value} : const {};
    } on FirebaseFunctionsException catch (e) {
      throw FunctionsFailure(e.code, e.message ?? '');
    } catch (_) {
      throw const FunctionsFailure('unavailable');
    }
  }
}
