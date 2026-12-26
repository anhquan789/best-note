import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../fake/fake_report_gateway.dart';
import '../repositories/report_gateway.dart';
import '../security/abuse_report.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Release chưa có cổng thật (TODO(chờ chủ dự án): nối máy chủ) nên null → giao diện báo "chưa khả dụng".
final reportGatewayProvider = Provider<ReportGateway?>(
  (ref) => ref.watch(releaseModeProvider) ? null : FakeReportGateway(),
);

enum ReportError { unavailable, needsNetwork, invalid, failed }

class ReportActionException implements Exception {
  const ReportActionException(this.error);
  final ReportError error;
  @override
  String toString() => 'ReportActionException($error)';
}

/// Gửi báo cáo, trả mã báo cáo. Kiểm tra: có cổng, có mạng, đủ điều kiện; chỉ gửi gói đã lọc.
final reportSenderProvider = Provider<Future<String> Function(AbuseReport)>((
  ref,
) {
  return (r) async {
    final gw = ref.read(reportGatewayProvider);
    if (gw == null) throw const ReportActionException(ReportError.unavailable);
    if (ref.read(offlineProvider)) {
      throw const ReportActionException(ReportError.needsNetwork);
    }
    if (!canSubmitReport(r)) {
      throw const ReportActionException(ReportError.invalid);
    }
    try {
      return await gw.submit(r.toPayload());
    } on ReportGatewayException {
      throw const ReportActionException(ReportError.failed);
    }
  };
});
