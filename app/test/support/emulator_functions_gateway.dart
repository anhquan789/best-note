// Gọi callable trên Functions Emulator qua HTTP (thuần Dart), với thẻ đăng nhập không ký của [uid] nên Function thấy đúng người gọi.
import 'dart:convert';
import 'dart:io';

import 'package:best_note/data/workspace/functions_gateway.dart';

String? get functionsEmulatorHost => Platform.environment['FUNCTIONS_EMULATOR_HOST'];

/// Lý do bỏ qua khi thiếu Functions hoặc Firestore Emulator.
String? get functionsEmulatorSkipReason => functionsEmulatorHost == null || Platform.environment['FIRESTORE_EMULATOR_HOST'] == null
    ? 'cần FIRESTORE_EMULATOR_HOST và FUNCTIONS_EMULATOR_HOST (xem functions/README.md)'
    : null;

class EmulatorFunctionsGateway implements FunctionsGateway {
  EmulatorFunctionsGateway({required this.uid, this.name, this.project = 'demo-best-note'}) {
    HttpOverrides.global = null;
    _client = HttpClient();
  }
  final String uid, project;
  final String? name;
  late final HttpClient _client;

  String get _token {
    String b64(Object o) => base64Url.encode(utf8.encode(jsonEncode(o))).replaceAll('=', '');
    final now = DateTime.now().millisecondsSinceEpoch ~/ 1000;
    return '${b64({'alg': 'none', 'typ': 'JWT'})}.${b64({
          'user_id': uid, 'sub': uid, 'uid': uid, 'name': ?name, 'auth_time': now, 'iat': now, 'exp': now + 3600,
          'iss': 'https://securetoken.google.com/$project', 'aud': project, 'firebase': {'sign_in_provider': 'password'},
        })}.';
  }

  @override
  Future<Map<String, Object?>> call(String function, Map<String, Object?> data) async {
    final req = await _client.postUrl(Uri.parse('http://$functionsEmulatorHost/$project/asia-east1/$function'));
    req.headers
      ..set('Authorization', 'Bearer $_token')
      ..contentType = ContentType.json;
    req.write(jsonEncode({'data': data}));
    final res = await req.close();
    final body = jsonDecode(await utf8.decodeStream(res)) as Map;
    final error = body['error'] as Map?;
    if (error != null) throw FunctionsFailure('${error['status']}'.toLowerCase().replaceAll('_', '-'), '${error['message']}');
    return {for (final e in ((body['result'] ?? const {}) as Map).entries) '${e.key}': e.value};
  }
}
