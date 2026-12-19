import '../gcal/gcal.dart';
import '../repositories/gcal_gateway.dart';

/// Bản giả điều khiển được. Chỉ debug và test. Đặt [connectFailure]/[fetchFailure]/[revokeFailure] để mô phỏng tình huống.
class FakeGcalGateway implements GcalGateway {
  FakeGcalGateway({DateTime Function()? now}) : _now = now ?? DateTime.now;
  final DateTime Function() _now;
  GcalFailure? connectFailure, fetchFailure, revokeFailure;
  int revokeCalls = 0, fetchCalls = 0;

  static const calendars = [
    GcalCalendar(id: 'g-personal', name: 'Cá nhân', colorIndex: 1),
    GcalCalendar(id: 'g-work', name: 'Công việc', colorIndex: 2),
    GcalCalendar(id: 'g-family', name: 'Gia đình', colorIndex: 3),
  ];

  @override
  Future<GcalConnectResult> connect() async {
    final f = connectFailure;
    if (f != null) throw GcalException(f);
    return GcalConnectResult(
      account: GcalAccount(
        email: 'quan@example.com',
        connectedAtUtc: _now().toUtc(),
      ),
      calendars: calendars,
    );
  }

  @override
  Future<List<ExternalEvent>> fetchEvents(
    List<String> calendarIds, {
    required DateTime fromUtc,
    required DateTime toUtc,
  }) async {
    fetchCalls++;
    final f = fetchFailure;
    if (f != null) throw GcalException(f);
    final base = DateTime.utc(_now().year, _now().month, _now().day);
    final all = <ExternalEvent>[
      for (var i = 0; i < 12; i++)
        ExternalEvent(
          id: 'ge$i',
          calendarId: calendars[i % calendars.length].id,
          title: const [
            'Khám răng',
            'Họp phụ huynh',
            'Đá bóng',
            'Sinh nhật bạn',
            'Đi chợ',
            'Gặp khách',
          ][i % 6],
          startUtc: base.add(Duration(days: 1 + i * 2, hours: 2 + i % 5)),
          endUtc: base.add(Duration(days: 1 + i * 2, hours: 3 + i % 5)),
          allDay: i % 6 == 3,
          location: i % 3 == 0 ? 'Quận 1' : '',
        ),
    ];
    return [
      for (final e in all)
        if (calendarIds.contains(e.calendarId) &&
            e.startUtc.isBefore(toUtc) &&
            e.endUtc.isAfter(fromUtc))
          e,
    ];
  }

  @override
  Future<void> revoke() async {
    revokeCalls++;
    final f = revokeFailure;
    if (f != null) throw GcalException(f);
  }
}
