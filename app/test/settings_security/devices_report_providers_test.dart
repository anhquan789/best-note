import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_devices_gateway.dart';
import 'package:best_note/data/fake/fake_report_gateway.dart';
import 'package:best_note/data/providers/devices_providers.dart';
import 'package:best_note/data/providers/report_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/repositories/devices_gateway.dart';
import 'package:best_note/data/repositories/report_gateway.dart';
import 'package:best_note/data/security/abuse_report.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

final _t0 = DateTime.utc(2026, 12, 10, 3);

Matcher _devicesError(DevicesError e) => throwsA(isA<DevicesActionException>().having((x) => x.error, 'error', e));
Matcher _reportError(ReportError e) => throwsA(isA<ReportActionException>().having((x) => x.error, 'error', e));

ProviderContainer _devices({bool offline = false, bool release = false, FakeDevicesGateway? gw}) {
  final c = ProviderContainer(overrides: [
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (!release) devicesGatewayProvider.overrideWithValue(gw ?? FakeDevicesGateway(now: () => _t0)),
    clockProvider.overrideWithValue(() => _t0),
  ]);
  addTearDown(c.dispose);
  return c;
}

ProviderContainer _reports({bool offline = false, bool release = false, FakeReportGateway? gw}) {
  final c = ProviderContainer(overrides: [
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (!release) reportGatewayProvider.overrideWithValue(gw ?? FakeReportGateway()),
  ]);
  addTearDown(c.dispose);
  return c;
}

const _report = AbuseReport(kind: ReportKind.note, contentId: 'n1', workspaceId: 'w1', reason: ReportReason.spam);

/// Bổ sung độ phủ cho DevicesNotifier và reportSenderProvider: các nhánh lỗi, ngoại tuyến, cổng null.
void main() {
  group('DevicesNotifier', () {
    test('release chưa có cổng: tải lỗi unavailable', () async {
      final c = _devices(release: true);
      await expectLater(c.read(devicesProvider.future), _devicesError(DevicesError.unavailable));
    });

    test('mở lần đầu khi ngoại tuyến: danh sách rỗng, chưa có giờ tải', () async {
      final c = _devices(offline: true);
      final s = await c.read(devicesProvider.future);
      expect(s.devices, isEmpty);
      expect(s.fetchedAtUtc, isNull);
    });

    test('cổng lỗi khi tải: failed', () async {
      final gw = FakeDevicesGateway(now: () => _t0)..failure = DevicesFailure.server;
      final c = _devices(gw: gw);
      await expectLater(c.read(devicesProvider.future), _devicesError(DevicesError.failed));
    });

    test('tải được: máy này đứng đầu và có giờ tải', () async {
      final c = _devices();
      final s = await c.read(devicesProvider.future);
      expect(s.devices.first.id, 'd-me');
      expect(s.fetchedAtUtc, _t0);
    });

    test('refresh thành công thay danh sách', () async {
      final gw = FakeDevicesGateway(now: () => _t0);
      final c = _devices(gw: gw);
      await c.read(devicesProvider.future);
      await gw.signOut('d-ipad');
      await c.read(devicesProvider.notifier).refresh();
      expect(c.read(devicesProvider).value!.devices.map((d) => d.id), ['d-me', 'd-pixel']);
    });

    test('refresh ngoại tuyến: needsNetwork', () async {
      final c = _devices(offline: true);
      await c.read(devicesProvider.future);
      await expectLater(c.read(devicesProvider.notifier).refresh(), _devicesError(DevicesError.needsNetwork));
    });

    test('refresh lỗi cổng: failed và giữ danh sách cũ', () async {
      final gw = FakeDevicesGateway(now: () => _t0);
      final c = _devices(gw: gw);
      await c.read(devicesProvider.future);
      gw.failure = DevicesFailure.offline;
      await expectLater(c.read(devicesProvider.notifier).refresh(), _devicesError(DevicesError.failed));
      expect(c.read(devicesProvider).value!.devices, hasLength(3));
    });

    test('signOut ngoại tuyến: needsNetwork, cổng không bị gọi', () async {
      final gw = FakeDevicesGateway(now: () => _t0);
      final c = _devices(offline: true, gw: gw);
      await c.read(devicesProvider.future);
      await expectLater(c.read(devicesProvider.notifier).signOut('d-ipad'), _devicesError(DevicesError.needsNetwork));
      expect(gw.signedOut, isEmpty);
    });

    test('signOut máy lạ: failed', () async {
      final gw = FakeDevicesGateway(now: () => _t0);
      final c = _devices(gw: gw);
      await c.read(devicesProvider.future);
      await expectLater(c.read(devicesProvider.notifier).signOut('không-có'), _devicesError(DevicesError.failed));
      expect(gw.signedOut, isEmpty);
    });

    test('signOut máy đang cầm: currentDevice, cổng không bị gọi', () async {
      final gw = FakeDevicesGateway(now: () => _t0);
      final c = _devices(gw: gw);
      await c.read(devicesProvider.future);
      await expectLater(c.read(devicesProvider.notifier).signOut('d-me'), _devicesError(DevicesError.currentDevice));
      expect(gw.signedOut, isEmpty);
    });

    test('signOut lỗi cổng: failed và giữ danh sách', () async {
      final gw = FakeDevicesGateway(now: () => _t0);
      final c = _devices(gw: gw);
      await c.read(devicesProvider.future);
      gw.failure = DevicesFailure.server;
      await expectLater(c.read(devicesProvider.notifier).signOut('d-ipad'), _devicesError(DevicesError.failed));
      expect(c.read(devicesProvider).value!.devices, hasLength(3));
    });

    test('signOut thành công bỏ máy đó khỏi danh sách', () async {
      final gw = FakeDevicesGateway(now: () => _t0);
      final c = _devices(gw: gw);
      await c.read(devicesProvider.future);
      await c.read(devicesProvider.notifier).signOut('d-ipad');
      expect(gw.signedOut, ['d-ipad']);
      expect(c.read(devicesProvider).value!.devices.map((d) => d.id), ['d-me', 'd-pixel']);
    });

    test('signOutOthers ngoại tuyến: needsNetwork', () async {
      final gw = FakeDevicesGateway(now: () => _t0);
      final c = _devices(offline: true, gw: gw);
      await c.read(devicesProvider.future);
      await expectLater(c.read(devicesProvider.notifier).signOutOthers(), _devicesError(DevicesError.needsNetwork));
      expect(gw.signOutOthersCalls, 0);
    });

    test('signOutOthers lỗi cổng: failed và giữ danh sách', () async {
      final gw = FakeDevicesGateway(now: () => _t0);
      final c = _devices(gw: gw);
      await c.read(devicesProvider.future);
      gw.failure = DevicesFailure.server;
      await expectLater(c.read(devicesProvider.notifier).signOutOthers(), _devicesError(DevicesError.failed));
      expect(c.read(devicesProvider).value!.devices, hasLength(3));
    });

    test('signOutOthers thành công chỉ còn máy này', () async {
      final gw = FakeDevicesGateway(now: () => _t0);
      final c = _devices(gw: gw);
      await c.read(devicesProvider.future);
      await c.read(devicesProvider.notifier).signOutOthers();
      expect(gw.signOutOthersCalls, 1);
      expect(c.read(devicesProvider).value!.devices.map((d) => d.id), ['d-me']);
    });

    test('toString của các lỗi dễ đọc khi gỡ lỗi', () {
      expect(const DevicesActionException(DevicesError.failed).toString(), 'DevicesActionException(DevicesError.failed)');
      expect(const DevicesException(DevicesFailure.server).toString(), 'DevicesException(DevicesFailure.server)');
    });
  });

  group('reportSenderProvider', () {
    test('release chưa có cổng: unavailable', () async {
      final c = _reports(release: true);
      await expectLater(c.read(reportSenderProvider)(_report), _reportError(ReportError.unavailable));
    });

    test('ngoại tuyến: needsNetwork, không gửi gì', () async {
      final gw = FakeReportGateway();
      final c = _reports(offline: true, gw: gw);
      await expectLater(c.read(reportSenderProvider)(_report), _reportError(ReportError.needsNetwork));
      expect(gw.sent, isEmpty);
    });

    test('thiếu lý do: invalid, không gửi gì', () async {
      final gw = FakeReportGateway();
      final c = _reports(gw: gw);
      const bad = AbuseReport(kind: ReportKind.note, contentId: 'n1', workspaceId: 'w1', reason: null);
      await expectLater(c.read(reportSenderProvider)(bad), _reportError(ReportError.invalid));
      expect(gw.sent, isEmpty);
    });

    test('cổng lỗi: failed', () async {
      final gw = FakeReportGateway()..fail = true;
      final c = _reports(gw: gw);
      await expectLater(c.read(reportSenderProvider)(_report), _reportError(ReportError.failed));
    });

    test('gửi được: trả mã báo cáo và chỉ gửi gói đã lọc', () async {
      final gw = FakeReportGateway();
      final c = _reports(gw: gw);
      final id = await c.read(reportSenderProvider)(_report);
      expect(id, 'HT-0001');
      expect(gw.sent.single, {'kind': 'note', 'contentId': 'n1', 'workspaceId': 'w1', 'reason': 'spam'});
    });

    test('toString của các lỗi dễ đọc khi gỡ lỗi', () {
      expect(const ReportActionException(ReportError.invalid).toString(), 'ReportActionException(ReportError.invalid)');
    });
  });

  test('ReportGatewayException có thể ném và bắt được', () {
    expect(() => throw const ReportGatewayException(), throwsA(isA<ReportGatewayException>()));
  });
}
