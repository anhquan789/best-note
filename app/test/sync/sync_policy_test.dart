import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/providers/sync_settings_providers.dart';
import 'package:best_note/data/sync/sync_policy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

final now = DateTime.utc(2026, 12, 3, 10);

SyncGate gate(SyncSettings s, NetworkKind n, PayloadKind k) => decideSync(s, n, k, now: now);

void main() {
  group('decideSync', () {
    test('mặc định: có mạng (Wi-Fi hay di động) thì gửi mọi thứ ngay', () {
      const s = SyncSettings();
      for (final n in [NetworkKind.wifi, NetworkKind.cellular]) {
        for (final k in PayloadKind.values) {
          expect(gate(s, n, k), SyncGate.allow, reason: '$n $k');
        }
      }
    });

    test('không có mạng: chờ có mạng, giữ lại trên máy', () {
      for (final k in PayloadKind.values) {
        expect(gate(const SyncSettings(), NetworkKind.none, k), SyncGate.waitOnline);
      }
    });

    test('chỉ Wi-Fi: trên di động giữ lại mọi thứ (chờ Wi-Fi); trên Wi-Fi gửi bình thường', () {
      const s = SyncSettings(wifiOnly: true);
      for (final k in PayloadKind.values) {
        expect(gate(s, NetworkKind.cellular, k), SyncGate.waitWifi);
        expect(gate(s, NetworkKind.wifi, k), SyncGate.allow);
      }
    });

    test('tiết kiệm dữ liệu: trên di động gửi chữ ngay, tệp/ảnh lớn chờ Wi-Fi; trên Wi-Fi gửi hết', () {
      const s = SyncSettings(lowData: true);
      expect(gate(s, NetworkKind.cellular, PayloadKind.text), SyncGate.allow);
      expect(gate(s, NetworkKind.cellular, PayloadKind.attachment), SyncGate.waitWifi);
      expect(gate(s, NetworkKind.wifi, PayloadKind.attachment), SyncGate.allow);
    });

    test('chỉ Wi-Fi thắng tiết kiệm dữ liệu khi cùng bật', () {
      const s = SyncSettings(wifiOnly: true, lowData: true);
      expect(gate(s, NetworkKind.cellular, PayloadKind.text), SyncGate.waitWifi);
    });

    test('tạm dừng: chưa tới giờ thì chờ ở mọi mạng (thắng cả Wi-Fi); đúng giờ hết hạn thì chạy lại', () {
      final s = SyncSettings(pausedUntil: now.add(const Duration(hours: 1)));
      for (final n in NetworkKind.values) {
        expect(gate(s, n, PayloadKind.text), SyncGate.paused, reason: '$n');
      }
      expect(decideSync(s, NetworkKind.wifi, PayloadKind.text, now: now.add(const Duration(hours: 1))), SyncGate.allow, reason: 'hết hạn đúng thời điểm');
      expect(decideSync(s, NetworkKind.wifi, PayloadKind.text, now: now.add(const Duration(hours: 1, seconds: -1))), SyncGate.paused);
    });
  });

  group('SyncSettings JSON', () {
    test('khứ hồi giữ wifiOnly, lowData, pausedUntil', () {
      final s = SyncSettings(wifiOnly: true, lowData: true, pausedUntil: now);
      final r = SyncSettings.tryParse(s.toJsonString());
      expect([r.wifiOnly, r.lowData, r.pausedUntil], [true, true, now]);
    });

    test('hỏng/sai kiểu → mặc định, không ném lỗi', () {
      expect(SyncSettings.tryParse(null).wifiOnly, isFalse);
      expect(SyncSettings.tryParse('không phải json').lowData, isFalse);
      final r = SyncSettings.tryParse('{"wifiOnly":"có","lowData":1,"pausedUntil":"abc"}');
      expect([r.wifiOnly, r.lowData, r.pausedUntil], [false, false, null]);
    });
  });

  group('syncSettingsProvider', () {
    Future<ProviderContainer> make([Map<String, Object> saved = const {}]) async {
      SharedPreferences.setMockInitialValues(saved);
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), clockProvider.overrideWithValue(() => now)]);
      addTearDown(c.dispose);
      return c;
    }

    test('đổi cài đặt, tạm dừng 1 giờ theo đồng hồ, tiếp tục ngay; lưu bền', () async {
      final c = await make();
      final n = c.read(syncSettingsProvider.notifier);
      n.setWifiOnly(true);
      n.setLowData(true);
      n.pauseForOneHour();
      expect(c.read(syncSettingsProvider).pausedUntil, now.add(const Duration(hours: 1)));
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      final c2 = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), clockProvider.overrideWithValue(() => now)]);
      addTearDown(c2.dispose);
      final s = c2.read(syncSettingsProvider);
      expect([s.wifiOnly, s.lowData, s.pausedUntil], [true, true, now.add(const Duration(hours: 1))]);
      c2.read(syncSettingsProvider.notifier).resume();
      expect(c2.read(syncSettingsProvider).pausedUntil, isNull);
    });
  });
}
