import '../gcal/gcal.dart';
import '../repositories/gcal_gateway.dart';

/// Bản giả điều khiển được. Chỉ debug và test. Đặt [connectFailure]/[fetchFailure]/[revokeFailure] để mô phỏng tình huống.
class FakeGcalGateway implements GcalGateway {
  FakeGcalGateway({DateTime Function()? now}) : _now = now ?? DateTime.now;
  final DateTime Function() _now;
  GcalFailure? connectFailure, fetchFailure, revokeFailure;
  int revokeCalls = 0, fetchCalls = 0;

  @override
  Future<GcalConnectResult> connect() => throw UnimplementedError();

  @override
  Future<List<ExternalEvent>> fetchEvents(List<String> calendarIds, {required DateTime fromUtc, required DateTime toUtc}) => throw UnimplementedError();

  @override
  Future<void> revoke() => throw UnimplementedError();
}
