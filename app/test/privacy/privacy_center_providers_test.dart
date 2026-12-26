import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_privacy_gateways.dart';
import 'package:best_note/data/privacy/remote_flags.dart';
import 'package:best_note/data/providers/privacy_center_providers.dart';
import 'package:best_note/data/providers/privacy_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

final t0 = DateTime.utc(2026, 12, 5, 9);

Future<(ProviderContainer, FakeRemoteFlagsGateway, FakeCrashSink)> boot({bool offline = false, bool release = false, bool consent = false, bool crash = false}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final gw = FakeRemoteFlagsGateway();
  final sink = FakeCrashSink();
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(release),
    clockProvider.overrideWithValue(() => t0),
    if (!release) ...[remoteFlagsGatewayProvider.overrideWithValue(gw), crashSinkProvider.overrideWithValue(sink)],
  ]);
  addTearDown(c.dispose);
  c.listen(remoteFlagsProvider, (_, _) {});
  c.listen(crashReportsProvider, (_, _) {});
  if (consent) c.read(privacyProvider.notifier).choose(shareUsage: true, crashReports: crash);
  return (c, gw, sink);
}

/// Cờ tính năng từ xa và hàng đợi báo lỗi (SCR-PRIV-KILLSWITCH, SCR-PRIV-CRASH).
void main() {
  group('cờ từ xa', () {
    test('mặc định mọi tính năng bật', () async {
      final (c, _, _) = await boot();
      expect(c.read(featureAvailableProvider('gcal')), isTrue);
      expect(c.read(featureAvailableProvider('sync')), isTrue);
    });
    test('tải được cờ tắt gcal: gcal tắt, sync còn bật', () async {
      final (c, gw, _) = await boot();
      gw.flags = const RemoteFlags(disabledFeatures: {'gcal'});
      expect(await c.read(remoteFlagsProvider.notifier).refresh(), isTrue);
      expect(c.read(featureAvailableProvider('gcal')), isFalse);
      expect(c.read(featureAvailableProvider('sync')), isTrue);
    });
    test('bật lại từ xa: lần tải sau mở lại tính năng', () async {
      final (c, gw, _) = await boot();
      gw.flags = const RemoteFlags(disabledFeatures: {'gcal'});
      await c.read(remoteFlagsProvider.notifier).refresh();
      gw.flags = RemoteFlags.none;
      await c.read(remoteFlagsProvider.notifier).refresh();
      expect(c.read(featureAvailableProvider('gcal')), isTrue);
    });
    test('lỗi mạng hoặc ngoại tuyến: GIỮ cờ cũ, không báo đã tải', () async {
      final (c, gw, _) = await boot();
      gw.flags = const RemoteFlags(disabledFeatures: {'gcal'});
      await c.read(remoteFlagsProvider.notifier).refresh();
      gw.flags = RemoteFlags.none;
      gw.fail = true;
      expect(await c.read(remoteFlagsProvider.notifier).refresh(), isFalse);
      expect(c.read(featureAvailableProvider('gcal')), isFalse, reason: 'giữ cờ cũ khi lỗi');
      final (off, gw2, _) = await boot(offline: true);
      expect(await off.read(remoteFlagsProvider.notifier).refresh(), isFalse);
      expect(gw2.fetchCalls, 0);
    });
    test('release không có cổng: không sập, mọi tính năng bật', () async {
      final (c, _, _) = await boot(release: true);
      expect(await c.read(remoteFlagsProvider.notifier).refresh(), isFalse);
      expect(c.read(featureAvailableProvider('gcal')), isTrue);
    });
  });

  group('tải cờ khi mở app', () {
    test('mở app: cờ được tải một lần, tính năng bị tắt có hiệu lực', () async {
      final (c, gw, _) = await boot();
      gw.flags = const RemoteFlags(disabledFeatures: {'gcal'});
      await c.read(remoteFlagsBootProvider.future);
      expect(c.read(featureAvailableProvider('gcal')), isFalse);
      expect(gw.fetchCalls, 1);
    });
    test('mở app ngoại tuyến hoặc lỗi: không sập, mọi tính năng bật', () async {
      final (c, gw, _) = await boot();
      gw.fail = true;
      await c.read(remoteFlagsBootProvider.future);
      expect(c.read(featureAvailableProvider('gcal')), isTrue);
    });
  });

  group('hàng đợi báo lỗi', () {
    test('ghi lỗi: lưu cục bộ đã lọc, KHÔNG có thông điệp; chưa đồng ý thì chưa gửi', () async {
      final (c, _, sink) = await boot();
      c.read(crashReportsProvider.notifier).record(StateError('Tiêu đề: Họp ngân sách, quan@example.com'), StackTrace.fromString('#0      NoteRepo.save (package:best_note/a.dart:4:1)'));
      final q = c.read(crashReportsProvider);
      expect(q.length, 1);
      expect(q.first.frames.first, 'NoteRepo.save a.dart:4');
      expect(await c.read(crashReportsProvider.notifier).flush(), 0);
      expect(sink.sent, isEmpty);
      expect(c.read(crashReportsProvider).length, 1);
    });
    test('đã đồng ý chia sẻ và bật báo lỗi: gửi đúng và dọn hàng đợi', () async {
      final (c, _, sink) = await boot(consent: true, crash: true);
      final n = c.read(crashReportsProvider.notifier);
      n.record(StateError('x'), StackTrace.fromString('#0      A.b (package:best_note/a.dart:1:1)'));
      n.record(StateError('y'), StackTrace.fromString('#0      C.d (package:best_note/c.dart:2:1)'));
      expect(await n.flush(), 2);
      expect(sink.sent.length, 2);
      expect(c.read(crashReportsProvider), isEmpty);
    });
    test('đồng ý chia sẻ nhưng tắt báo lỗi: không gửi', () async {
      final (c, _, sink) = await boot(consent: true, crash: false);
      c.read(crashReportsProvider.notifier).record(StateError('x'), StackTrace.empty);
      expect(await c.read(crashReportsProvider.notifier).flush(), 0);
      expect(sink.sent, isEmpty);
    });
    test('người vận hành tắt báo lỗi từ xa: không gửi dù đã đồng ý', () async {
      final (c, gw, sink) = await boot(consent: true, crash: true);
      gw.flags = const RemoteFlags(crashReportsKilled: true);
      await c.read(remoteFlagsProvider.notifier).refresh();
      c.read(crashReportsProvider.notifier).record(StateError('x'), StackTrace.empty);
      expect(await c.read(crashReportsProvider.notifier).flush(), 0);
      expect(sink.sent, isEmpty);
    });
    test('ngoại tuyến: giữ trên máy, gửi khi có mạng', () async {
      final (c, _, sink) = await boot(offline: true, consent: true, crash: true);
      c.read(crashReportsProvider.notifier).record(StateError('x'), StackTrace.empty);
      expect(await c.read(crashReportsProvider.notifier).flush(), 0);
      expect(c.read(crashReportsProvider).length, 1);
      expect(sink.sent, isEmpty);
    });
    test('gửi lỗi: giữ nguyên hàng đợi để thử lại', () async {
      final (c, _, sink) = await boot(consent: true, crash: true);
      sink.fail = true;
      c.read(crashReportsProvider.notifier).record(StateError('x'), StackTrace.empty);
      expect(await c.read(crashReportsProvider.notifier).flush(), 0);
      expect(c.read(crashReportsProvider).length, 1);
      sink.fail = false;
      expect(await c.read(crashReportsProvider.notifier).flush(), 1);
    });
    test('release không có nơi nhận: lưu trên máy, không gửi, không sập', () async {
      final (c, _, _) = await boot(release: true, consent: true, crash: true);
      c.read(crashReportsProvider.notifier).record(StateError('x'), StackTrace.empty);
      expect(await c.read(crashReportsProvider.notifier).flush(), 0);
      expect(c.read(crashReportsProvider).length, 1);
    });
    test('clear xóa hàng đợi trên máy', () async {
      final (c, _, _) = await boot();
      c.read(crashReportsProvider.notifier).record(StateError('x'), StackTrace.empty);
      c.read(crashReportsProvider.notifier).clear();
      expect(c.read(crashReportsProvider), isEmpty);
    });
    test('hàng đợi giới hạn dung lượng', () async {
      final (c, _, _) = await boot();
      final n = c.read(crashReportsProvider.notifier);
      for (var i = 0; i < 30; i++) {
        n.record(StateError('x$i'), StackTrace.empty);
      }
      expect(c.read(crashReportsProvider).length, lessThanOrEqualTo(20));
    });
  });
}
