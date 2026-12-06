/// Cổng gửi báo cáo tới hỗ trợ. M4: bản thật gọi Cloud Function; trả mã báo cáo. Ném [ReportGatewayException] khi lỗi.
class ReportGatewayException implements Exception {
  const ReportGatewayException();
}

abstract class ReportGateway {
  /// [payload] đã được lọc (xem `AbuseReport.toPayload`).
  Future<String> submit(Map<String, Object> payload);
}
