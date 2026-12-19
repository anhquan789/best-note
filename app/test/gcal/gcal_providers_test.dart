import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_gcal_gateway.dart';
import 'package:best_note/data/gcal/gcal.dart';
import 'package:best_note/data/providers/gcal_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/repositories/gcal_gateway.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

final t0 = DateTime.utc(2026, 12, 10, 3);

(ProviderContainer, FakeGcalGateway) boot({bool offline = false, bool release = false}) {
  final gw = FakeGcalGateway(now: () => t0);
  final c = ProviderContainer(overrides: [
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (!release) gcalGatewayProvider.overrideWithValue(gw),
    clockProvider.overrideWithValue(() => t0),
  ]);
  addTearDown(c.dispose);
  c.listen(gcalProvider, (_, _) {});
  return (c, gw);
}

Future<void> expectErr(Future<void> f, GcalActionError e) => expectLater(f, throwsA(isA<GcalActionException>().having((x) => x.error, 'error', e)));

/// Cổng giả và trạng thái Lịch Google (kết nối, làm mới, hết hạn, ngắt kết nối).
void main() {
  group('FakeGcalGateway', () {
    test('kết nối thành công trả tài khoản và lịch; sự kiện chỉ thuộc lịch được hỏi, trong khoảng', () async {
      final gw = FakeGcalGateway(now: () => t0);
      final r = await gw.connect();
      expect(r.account.email, 'quan@example.com');
      expect(r.calendars, isNotEmpty);
      final ev = await gw.fetchEvents([r.calendars.first.id], fromUtc: t0, toUtc: t0.add(const Duration(days: 30)));
      expect(ev, isNotEmpty);
      expect(ev.every((e) => e.calendarId == r.calendars.first.id), isTrue);
      expect(ev.every((e) => e.startUtc.isBefore(t0.add(const Duration(days: 30))) && e.endUtc.isAfter(t0)), isTrue);
    });
    test('mô phỏng thất bại: hủy, bị chặn, hết hạn, lỗi máy chủ, thu hồi lỗi', () async {
      final gw = FakeGcalGateway(now: () => t0);
      gw.connectFailure = GcalFailure.cancelled;
      await expectLater(gw.connect(), throwsA(isA<GcalException>().having((e) => e.failure, 'failure', GcalFailure.cancelled)));
      gw.fetchFailure = GcalFailure.tokenExpired;
      await expectLater(gw.fetchEvents(['c1'], fromUtc: t0, toUtc: t0), throwsA(isA<GcalException>()));
      gw.revokeFailure = GcalFailure.offline;
      await expectLater(gw.revoke(), throwsA(isA<GcalException>()));
      expect(gw.revokeCalls, 1);
    });
  });

  group('GcalNotifier', () {
    test('kết nối: có tài khoản, lịch, sự kiện; trạng thái connected', () async {
      final (c, _) = boot();
      await c.read(gcalProvider.notifier).connect();
      final s = c.read(gcalProvider);
      expect(s.status, GcalStatus.connected);
      expect(s.account!.email, 'quan@example.com');
      expect(s.events, isNotEmpty);
      expect(s.fetchedAtUtc, t0);
    });
    test('ngoại tuyến: cần mạng, không gọi cổng, trạng thái không đổi', () async {
      final (c, gw) = boot(offline: true);
      await expectErr(c.read(gcalProvider.notifier).connect(), GcalActionError.needsNetwork);
      expect(c.read(gcalProvider).status, GcalStatus.disconnected);
      expect(gw.fetchCalls, 0);
    });
    test('hủy ở màn Google: báo cancelled, không có kết nối nào được tạo', () async {
      final (c, gw) = boot();
      gw.connectFailure = GcalFailure.cancelled;
      await expectErr(c.read(gcalProvider.notifier).connect(), GcalActionError.cancelled);
      expect(c.read(gcalProvider).status, GcalStatus.disconnected);
    });
    test('bị quản trị viên Google của tổ chức chặn: báo blocked', () async {
      final (c, gw) = boot();
      gw.connectFailure = GcalFailure.blockedByAdmin;
      await expectErr(c.read(gcalProvider.notifier).connect(), GcalActionError.blocked);
      expect(c.read(gcalProvider).status, GcalStatus.disconnected);
    });
    test('mất mạng giữa chừng khi kết nối: báo needsNetwork', () async {
      final (c, gw) = boot();
      gw.connectFailure = GcalFailure.offline;
      await expectErr(c.read(gcalProvider.notifier).connect(), GcalActionError.needsNetwork);
    });
    test('lỗi máy chủ khi kết nối: báo failed', () async {
      final (c, gw) = boot();
      gw.connectFailure = GcalFailure.server;
      await expectErr(c.read(gcalProvider.notifier).connect(), GcalActionError.failed);
    });
    test('release chưa có cổng: unavailable ở mọi thao tác', () async {
      final (c, _) = boot(release: true);
      final n = c.read(gcalProvider.notifier);
      await expectErr(n.connect(), GcalActionError.unavailable);
      await expectErr(n.refresh(), GcalActionError.unavailable);
      await expectErr(n.reconnect(), GcalActionError.unavailable);
    });
    test('làm mới: token hết hạn → expired, giữ dữ liệu; thu hồi → revoked; lỗi máy chủ → error', () async {
      for (final (f, st) in [(GcalFailure.tokenExpired, GcalStatus.expired), (GcalFailure.revoked, GcalStatus.revoked), (GcalFailure.server, GcalStatus.error)]) {
        final (c, gw) = boot();
        await c.read(gcalProvider.notifier).connect();
        final before = c.read(gcalProvider).events.length;
        gw.fetchFailure = f;
        await c.read(gcalProvider.notifier).refresh();
        final s = c.read(gcalProvider);
        expect(s.status, st, reason: f.name);
        expect(s.events.length, before, reason: 'giữ dữ liệu đã nạp');
      }
    });
    test('làm mới ngoại tuyến: cần mạng, dữ liệu và trạng thái không đổi', () async {
      final (c, _) = boot();
      await c.read(gcalProvider.notifier).connect();
      final off = ProviderContainer(overrides: [
        offlineProvider.overrideWith(() => _Offline(true)),
        releaseModeProvider.overrideWithValue(false),
        gcalGatewayProvider.overrideWithValue(FakeGcalGateway(now: () => t0)),
      ]);
      addTearDown(off.dispose);
      off.listen(gcalProvider, (_, _) {});
      await expectErr(off.read(gcalProvider.notifier).refresh(), GcalActionError.needsNetwork);
    });
    test('kết nối lại sau hết hạn: connected, giữ lịch đã chọn, hết dấu cũ', () async {
      final (c, gw) = boot();
      final n = c.read(gcalProvider.notifier);
      await n.connect();
      n.toggleCalendar(c.read(gcalProvider).calendars.first.id);
      final picked = c.read(gcalProvider).calendars.map((e) => e.selected).toList();
      gw.fetchFailure = GcalFailure.tokenExpired;
      await n.refresh();
      gw.fetchFailure = null;
      await n.reconnect();
      final s = c.read(gcalProvider);
      expect(s.status, GcalStatus.connected);
      expect(s.calendars.map((e) => e.selected).toList(), picked);
    });
    test('kết nối lại bị hủy/chặn: giữ nguyên trạng thái hỏng và dữ liệu', () async {
      final (c, gw) = boot();
      final n = c.read(gcalProvider.notifier);
      await n.connect();
      gw.fetchFailure = GcalFailure.tokenExpired;
      await n.refresh();
      gw.connectFailure = GcalFailure.cancelled;
      await expectErr(n.reconnect(), GcalActionError.cancelled);
      expect(c.read(gcalProvider).status, GcalStatus.expired);
      expect(c.read(gcalProvider).events, isNotEmpty);
    });
    test('công tắc lớp, ẩn sự kiện cũ, chọn lịch cập nhật trạng thái', () async {
      final (c, _) = boot();
      final n = c.read(gcalProvider.notifier);
      await n.connect();
      n.setLayerVisible(false);
      n.setHideStale(true);
      n.toggleCalendar(c.read(gcalProvider).calendars.first.id);
      final s = c.read(gcalProvider);
      expect((s.layerVisible, s.hideStale), (false, true));
      expect(s.calendars.first.selected, isFalse);
    });
  });

  group('ngắt kết nối và thu hồi', () {
    test('trực tuyến: dữ liệu xóa, thu hồi ở Google được gọi một lần, không còn việc chờ', () async {
      final (c, gw) = boot();
      final n = c.read(gcalProvider.notifier);
      await n.connect();
      await n.disconnect();
      final s = c.read(gcalProvider);
      expect(s.status, GcalStatus.disconnected);
      expect(s.events, isEmpty);
      expect(s.account, isNull);
      expect(gw.revokeCalls, 1);
      expect(s.revokePending, isFalse);
    });
    test('ngoại tuyến: dữ liệu xóa NGAY, chưa gọi Google, đánh dấu chờ thu hồi; có mạng thì thử lại và xóa dấu', () async {
      final (c, gw) = boot();
      final n = c.read(gcalProvider.notifier);
      await n.connect();
      final off = ProviderContainer(overrides: [
        offlineProvider.overrideWith(() => _Offline(true)),
        releaseModeProvider.overrideWithValue(false),
        gcalGatewayProvider.overrideWithValue(gw),
        clockProvider.overrideWithValue(() => t0),
      ]);
      addTearDown(off.dispose);
      off.listen(gcalProvider, (_, _) {});
      await off.read(gcalProvider.notifier).connect().catchError((_) {});
      // Dựng trạng thái đã kết nối rồi ngắt khi ngoại tuyến.
      off.read(gcalProvider.notifier).debugSet(connected(account: GcalAccount(email: 'a@b.c', connectedAtUtc: t0), calendars: const [GcalCalendar(id: 'c1', name: 'X')], events: const [], nowUtc: t0));
      await off.read(gcalProvider.notifier).disconnect();
      final s = off.read(gcalProvider);
      expect(s.status, GcalStatus.disconnected);
      expect(s.revokePending, isTrue);
      expect(gw.revokeCalls, 0);
      // Có mạng trở lại.
      final on = ProviderContainer(overrides: [
        offlineProvider.overrideWith(() => _Offline(false)),
        releaseModeProvider.overrideWithValue(false),
        gcalGatewayProvider.overrideWithValue(gw),
      ]);
      addTearDown(on.dispose);
      on.listen(gcalProvider, (_, _) {});
      on.read(gcalProvider.notifier).debugSet(const GcalState(revokePending: true));
      await on.read(gcalProvider.notifier).retryRevoke();
      expect(on.read(gcalProvider).revokePending, isFalse);
      expect(gw.revokeCalls, 1);
    });
    test('thu hồi lỗi khi trực tuyến: dữ liệu vẫn xóa, đánh dấu chờ thu hồi để thử lại', () async {
      final (c, gw) = boot();
      final n = c.read(gcalProvider.notifier);
      await n.connect();
      gw.revokeFailure = GcalFailure.server;
      await n.disconnect();
      final s = c.read(gcalProvider);
      expect(s.events, isEmpty);
      expect(s.revokePending, isTrue);
    });
    test('retryRevoke khi không có việc chờ: không gọi Google', () async {
      final (c, gw) = boot();
      await c.read(gcalProvider.notifier).retryRevoke();
      expect(gw.revokeCalls, 0);
    });
  });
}
