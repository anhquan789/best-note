// Firebase Auth Emulator qua REST (thuần Dart, chạy được trong `flutter test`). Credential giả của nhà cung cấp là JSON mà Emulator chấp nhận.
import 'dart:convert';
import 'dart:io';

String? get authEmulatorHost => Platform.environment['FIREBASE_AUTH_EMULATOR_HOST'];

String? get authEmulatorSkipReason => authEmulatorHost == null ? 'cần FIREBASE_AUTH_EMULATOR_HOST (chạy bằng firebase emulators:exec --only auth)' : null;

class EmulatorAuthRest {
  EmulatorAuthRest() {
    HttpOverrides.global = null; // flutter_test chặn HttpClient; Emulator là máy cục bộ
    _client = HttpClient();
  }
  late final HttpClient _client;

  /// `accounts:signInWithIdp` với id_token giả. Trả JSON của Emulator hoặc ném [EmulatorAuthError] mang mã lỗi Firebase.
  Future<Map<String, Object?>> signInWithIdp({required String providerId, required Map<String, Object?> claims, String? idToken}) =>
      _post('accounts:signInWithIdp', {'postBody': 'id_token=${Uri.encodeQueryComponent(idToken ?? jsonEncode(claims))}&providerId=$providerId', 'requestUri': 'http://localhost', 'returnIdpCredential': true, 'returnSecureToken': true});

  Future<Map<String, Object?>> signUpWithPassword(String email, String password) => _post('accounts:signUp', {'email': email, 'password': password, 'returnSecureToken': true});

  Future<Map<String, Object?>> lookup(String idToken) => _post('accounts:lookup', {'idToken': idToken});

  /// Liên kết thêm nhà cung cấp vào người dùng của [idToken].
  Future<Map<String, Object?>> linkIdp({required String idToken, required String providerId, required Map<String, Object?> claims}) => _post('accounts:signInWithIdp',
      {'idToken': idToken, 'postBody': 'id_token=${Uri.encodeQueryComponent(jsonEncode(claims))}&providerId=$providerId', 'requestUri': 'http://localhost', 'returnSecureToken': true});

  Future<Map<String, Object?>> _post(String method, Object body) async {
    final req = await _client.postUrl(Uri.parse('http://$authEmulatorHost/identitytoolkit.googleapis.com/v1/$method?key=fake-api-key'));
    req.headers.contentType = ContentType.json;
    req.write(jsonEncode(body));
    final res = await req.close();
    final text = await res.transform(utf8.decoder).join();
    final json = (jsonDecode(text) as Map).cast<String, Object?>();
    if (res.statusCode >= 400) {
      final msg = ((json['error'] as Map?)?['message'] as String?) ?? 'UNKNOWN';
      throw EmulatorAuthError(msg);
    }
    return json;
  }

  void close() => _client.close(force: true);
}

class EmulatorAuthError implements Exception {
  EmulatorAuthError(this.message);

  /// Mã dạng Emulator, ví dụ `EMAIL_EXISTS`, `FEDERATED_USER_ID_ALREADY_LINKED`.
  final String message;
  @override
  String toString() => 'EmulatorAuthError($message)';
}
