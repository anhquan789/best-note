import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_devices_gateway.dart';
import 'package:best_note/data/providers/devices_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/repositories/devices_gateway.dart' show DevicesFailure;
import 'package:best_note/data/security/devices.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class TestOffline extends OfflineNotifier {
  TestOffline(this.v);
  final bool v;
  @override
  bool build() => v;
}

final t0 = DateTime.utc(2026, 12, 10, 3);

SignedInDevice dev(String id, {bool current = false, int minsAgo = 0}) => SignedInDevice(id: id, name: id, platform: DevicePlatform.ios, lastActiveUtc: t0.subtract(Duration(minutes: minsAgo)), isCurrent: current);

(ProviderContainer, FakeDevicesGateway) boot({bool offline = false, bool release = false}) {
  final gw = FakeDevicesGateway(now: () => t0);
  final c = ProviderContainer(overrides: [
    offlineProvider.overrideWith(() => TestOffline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (!release) devicesGatewayProvider.overrideWithValue(gw),
    clockProvider.overrideWithValue(() => t0),
  ]);
  addTearDown(c.dispose);
  return (c, gw);
}

Future<void> expectErr(Future<void> f, DevicesError e) => expectLater(f, throwsA(isA<DevicesActionException>().having((x) => x.error, 'error', e)));

/// SCR-SET-DEVICES: danh sách máy đã đăng nhập, đăng xuất từ xa qua cổng trừu tượng.
void main() {
  group('logic thuần', () {
    test('máy này lên đầu, còn lại mới dùng gần đây trước; không đổi danh sách gốc', () {
      final src = [dev('a', minsAgo: 500), dev('me', current: true, minsAgo: 0), dev('b', minsAgo: 5)];
      expect(sortDevices(src).map((d) => d.id).toList(), ['me', 'b', 'a']);
      expect(src.first.id, 'a');
    });
    test('không đăng xuất được máy đang cầm, và không đăng xuất máy khác khi ngoại tuyến', () {
      expect(canSignOutDevice(dev('me', current: true), offline: false), isFalse);
      expect(canSignOutDevice(dev('x'), offline: true), isFalse);
      expect(canSignOutDevice(dev('x'), offline: false), isTrue);
    });
    test('danh sách rỗng và chỉ có máy này đều không có "máy khác"', () {
      expect(otherDevices(const []), isEmpty);
      expect(otherDevices([dev('me', current: true)]), isEmpty);
      expect(otherDevices([dev('me', current: true), dev('x')]).map((d) => d.id), ['x']);
    });
  });

  group('provider', () {
    test('tải danh sách: có đúng một máy này, có giờ làm mới', () async {
      final (c, _) = boot();
      final s = await c.read(devicesProvider.future);
      expect(s.devices.where((d) => d.isCurrent), hasLength(1));
      expect(s.fetchedAtUtc, t0);
    });
    test('đăng xuất một máy khác: máy đó biến mất, máy này còn', () async {
      final (c, gw) = boot();
      final before = (await c.read(devicesProvider.future)).devices;
      final other = before.firstWhere((d) => !d.isCurrent);
      await c.read(devicesProvider.notifier).signOut(other.id);
      final after = c.read(devicesProvider).requireValue.devices;
      expect(after.any((d) => d.id == other.id), isFalse);
      expect(after.any((d) => d.isCurrent), isTrue);
      expect(gw.signedOut, [other.id]);
    });
    test('KHÔNG đăng xuất được máy đang cầm từ danh sách (cổng không bị gọi)', () async {
      final (c, gw) = boot();
      final me = (await c.read(devicesProvider.future)).devices.firstWhere((d) => d.isCurrent);
      await expectErr(c.read(devicesProvider.notifier).signOut(me.id), DevicesError.currentDevice);
      expect(gw.signedOut, isEmpty);
    });
    test('mã máy không có trong danh sách: lỗi, không gọi cổng', () async {
      final (c, gw) = boot();
      await c.read(devicesProvider.future);
      await expectErr(c.read(devicesProvider.notifier).signOut('khong-co'), DevicesError.failed);
      expect(gw.signedOut, isEmpty);
    });
    test('ngoại tuyến: đăng xuất bị chặn, cần mạng, không gọi cổng', () async {
      final (c, gw) = boot(offline: true);
      await c.read(devicesProvider.future);
      await expectErr(c.read(devicesProvider.notifier).signOut('d-ipad'), DevicesError.needsNetwork);
      await expectErr(c.read(devicesProvider.notifier).signOutOthers(), DevicesError.needsNetwork);
      expect(gw.signedOut, isEmpty);
      expect(gw.signOutOthersCalls, 0);
    });
    test('đăng xuất tất cả máy khác: chỉ còn máy này', () async {
      final (c, gw) = boot();
      await c.read(devicesProvider.future);
      await c.read(devicesProvider.notifier).signOutOthers();
      final left = c.read(devicesProvider).requireValue.devices;
      expect(left.map((d) => d.isCurrent), [true]);
      expect(gw.signOutOthersCalls, 1);
    });
    test('cổng báo lỗi máy chủ: ném lỗi, danh sách giữ nguyên', () async {
      final (c, gw) = boot();
      final n = (await c.read(devicesProvider.future)).devices.length;
      gw.failure = DevicesFailure.server;
      await expectErr(c.read(devicesProvider.notifier).signOutOthers(), DevicesError.failed);
      expect(c.read(devicesProvider).requireValue.devices, hasLength(n));
    });
    test('release chưa có cổng thật: báo chưa khả dụng, không rơi về bản giả', () async {
      final (c, _) = boot(release: true);
      c.listen(devicesProvider, (_, _) {});
      await expectLater(c.read(devicesProvider.future), throwsA(isA<DevicesActionException>().having((x) => x.error, 'error', DevicesError.unavailable)));
    });
  });
}
