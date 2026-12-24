import 'package:best_note/data/workspace/functions_gateway.dart';

/// Ghi lại mọi lần gọi; trả [replies] theo tên hàm hoặc ném [failure].
class FakeFunctionsGateway implements FunctionsGateway {
  final calls = <(String, Map<String, Object?>)>[];
  final replies = <String, Map<String, Object?>>{};
  FunctionsFailure? failure;

  @override
  Future<Map<String, Object?>> call(String name, Map<String, Object?> data) async {
    calls.add((name, data));
    final f = failure;
    if (f != null) throw f;
    return replies[name] ?? const {'ok': true};
  }
}
