/// Cổng gọi Cloud Functions callable. Bản thật trên plugin `cloud_functions`; test dùng bản giả hoặc Functions Emulator qua HTTP.
abstract class FunctionsGateway {
  /// Gọi hàm [name]; lỗi của hàm hoặc mạng ném [FunctionsFailure].
  Future<Map<String, Object?>> call(String name, Map<String, Object?> data);
}

/// Lỗi của một lần gọi hàm. [code] theo chuẩn callable (`permission-denied`, `failed-precondition`, `unavailable`...), [message] là mã lý do do Function đặt.
class FunctionsFailure implements Exception {
  const FunctionsFailure(this.code, [this.message = '']);
  final String code, message;
  @override
  String toString() => 'FunctionsFailure($code, $message)';
}
