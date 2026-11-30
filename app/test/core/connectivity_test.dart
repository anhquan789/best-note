import 'dart:async';

import 'package:best_note/core/services/connectivity_service.dart';
import 'package:best_note/core/services/fake_connectivity_service.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

ProviderContainer containerWith(ConnectivityService s) {
  final c = ProviderContainer(overrides: [connectivityServiceProvider.overrideWithValue(s)]);
  addTearDown(c.dispose);
  c.listen(offlineProvider, (_, _) {}); // giữ provider sống như khi có widget xem nó
  return c;
}

void main() {
  group('isOnlineFrom: có mạng khi có ít nhất một đường kết nối khác none', () {
    final table = <String, (List<ConnectivityResult>, bool)>{
      'none': ([ConnectivityResult.none], false),
      'rỗng (không có đường nào)': (const [], false),
      'wifi': ([ConnectivityResult.wifi], true),
      'mobile': ([ConnectivityResult.mobile], true),
      'ethernet': ([ConnectivityResult.ethernet], true),
      'vpn': ([ConnectivityResult.vpn], true),
      'bluetooth': ([ConnectivityResult.bluetooth], true),
      'other': ([ConnectivityResult.other], true),
      'none lẫn wifi': ([ConnectivityResult.none, ConnectivityResult.wifi], true),
      'none lẫn none': ([ConnectivityResult.none, ConnectivityResult.none], false),
      'wifi + mobile': ([ConnectivityResult.wifi, ConnectivityResult.mobile], true),
    };
    table.forEach((name, c) => test(name, () => expect(isOnlineFrom(c.$1), c.$2)));
  });

  group('FakeConnectivityService', () {
    test('trạng thái ban đầu theo tham số; setOnline đổi và phát sự kiện', () async {
      final s = FakeConnectivityService(online: false);
      expect(await s.isOnline(), isFalse);
      final events = <bool>[];
      final sub = s.onChanged.listen(events.add);
      s.setOnline(true);
      s.setOnline(false);
      await pumpEventQueue();
      expect(events, [true, false]);
      expect(await s.isOnline(), isFalse);
      await sub.cancel();
    });

    test('đặt lại đúng giá trị hiện tại không phát sự kiện thừa', () async {
      final s = FakeConnectivityService(online: true);
      final events = <bool>[];
      final sub = s.onChanged.listen(events.add);
      s.setOnline(true);
      s.setOnline(false);
      s.setOnline(false);
      await pumpEventQueue();
      expect(events, [false]);
      await sub.cancel();
    });

    test('đếm người nghe để kiểm hủy đăng ký', () async {
      final s = FakeConnectivityService();
      expect(s.listenerCount, 0);
      final a = s.onChanged.listen((_) {});
      final b = s.onChanged.listen((_) {});
      expect(s.listenerCount, 2);
      await a.cancel();
      expect(s.listenerCount, 1);
      await b.cancel();
      expect(s.listenerCount, 0);
    });
  });

  group('offlineProvider theo ConnectivityService', () {
    test('không còn mặc định giả: phản ánh dịch vụ lúc khởi động (đang mất mạng)', () async {
      final c = containerWith(FakeConnectivityService(online: false));
      await pumpEventQueue();
      expect(c.read(offlineProvider), isTrue);
    });

    test('có mạng lúc khởi động: không ngoại tuyến', () async {
      final c = containerWith(FakeConnectivityService(online: true));
      await pumpEventQueue();
      expect(c.read(offlineProvider), isFalse);
    });

    test('đổi theo sự kiện mạng (mất rồi có lại)', () async {
      final s = FakeConnectivityService(online: true);
      final c = containerWith(s);
      await pumpEventQueue();
      s.setOnline(false);
      await pumpEventQueue();
      expect(c.read(offlineProvider), isTrue);
      s.setOnline(true);
      await pumpEventQueue();
      expect(c.read(offlineProvider), isFalse);
    });

    test('chập chờn liên tục: trạng thái cuối khớp sự kiện cuối', () async {
      final s = FakeConnectivityService(online: true);
      final c = containerWith(s);
      await pumpEventQueue();
      for (final v in [false, true, false, true, true, false]) {
        s.setOnline(v);
      }
      await pumpEventQueue();
      expect(c.read(offlineProvider), isTrue);
    });

    test('kiểm tra ban đầu chậm: coi là có mạng cho tới khi biết, rồi cập nhật', () async {
      final gate = Completer<void>();
      final s = FakeConnectivityService(online: false, checkGate: gate);
      final c = containerWith(s);
      await pumpEventQueue();
      expect(c.read(offlineProvider), isFalse, reason: 'chưa biết thì không nháy banner ngoại tuyến');
      gate.complete();
      await pumpEventQueue();
      expect(c.read(offlineProvider), isTrue);
    });

    test('sự kiện đến trước kết quả kiểm tra chậm thì sự kiện thắng (không bị kết quả cũ ghi đè)', () async {
      final gate = Completer<void>();
      final s = FakeConnectivityService(online: true, checkGate: gate);
      final c = containerWith(s);
      await pumpEventQueue();
      s.setOnline(false); // sự kiện mới
      await pumpEventQueue();
      expect(c.read(offlineProvider), isTrue);
      gate.complete(); // kết quả kiểm tra ban đầu (cũ: online) về muộn
      await pumpEventQueue();
      expect(c.read(offlineProvider), isTrue);
    });

    test('hủy provider thì hủy đăng ký nghe', () async {
      final s = FakeConnectivityService();
      final c = ProviderContainer(overrides: [connectivityServiceProvider.overrideWithValue(s)]);
      c.listen(offlineProvider, (_, _) {});
      await pumpEventQueue();
      expect(s.listenerCount, 1);
      c.dispose();
      await pumpEventQueue();
      expect(s.listenerCount, 0);
    });

    test('OfflineNotifier.set vẫn dùng được để mô phỏng ngoại tuyến trong công cụ debug', () async {
      final c = containerWith(FakeConnectivityService(online: true));
      await pumpEventQueue();
      c.read(offlineProvider.notifier).set(true);
      expect(c.read(offlineProvider), isTrue);
    });
  });

  group('ConnectivityPlusService (bọc plugin)', () {
    test('đổi kết quả plugin thành bool và lọc trùng', () async {
      final ctrl = StreamController<List<ConnectivityResult>>();
      final s = ConnectivityPlusService(check: () async => [ConnectivityResult.wifi], changes: ctrl.stream);
      expect(await s.isOnline(), isTrue);
      final events = <bool>[];
      final sub = s.onChanged.listen(events.add);
      ctrl.add([ConnectivityResult.none]);
      ctrl.add([ConnectivityResult.none]);
      ctrl.add([ConnectivityResult.mobile]);
      ctrl.add([ConnectivityResult.wifi, ConnectivityResult.mobile]);
      await pumpEventQueue();
      expect(events, [false, true]);
      await sub.cancel();
      await ctrl.close();
    });

    test('plugin lỗi (chưa cài, máy giả lập): coi là có mạng, không ném, không chặn người dùng', () async {
      final s = ConnectivityPlusService(check: () async => throw StateError('MissingPlugin'), changes: Stream.error(StateError('MissingPlugin')));
      expect(await s.isOnline(), isTrue);
      final events = <bool>[];
      final done = Completer<void>();
      s.onChanged.listen(events.add, onDone: done.complete);
      await done.future.timeout(const Duration(seconds: 1), onTimeout: () {});
      expect(events, isEmpty);
    });

    test('kiểm tra ban đầu rồi sự kiện: isOnline phản ánh kết quả mới nhất của plugin', () async {
      var cur = [ConnectivityResult.none];
      final s = ConnectivityPlusService(check: () async => cur, changes: const Stream.empty());
      expect(await s.isOnline(), isFalse);
      cur = [ConnectivityResult.wifi];
      expect(await s.isOnline(), isTrue);
    });
  });
}
