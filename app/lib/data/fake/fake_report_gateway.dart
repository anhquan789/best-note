import '../repositories/report_gateway.dart';

/// Bản giả: ghi lại gói đã nhận để test kiểm tra. Chỉ debug và test.
class FakeReportGateway implements ReportGateway {
  bool fail = false;
  final List<Map<String, Object>> sent = [];

  @override
  Future<String> submit(Map<String, Object> payload) async {
    if (fail) throw const ReportGatewayException();
    sent.add(Map.of(payload));
    return 'HT-${sent.length.toString().padLeft(4, '0')}';
  }
}
