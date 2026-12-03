import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/notifications/notification_prefs.dart';
import 'package:best_note/data/providers/notification_prefs_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

DateTime at(int h, [int m = 0]) => DateTime(2026, 12, 3, h, m);

void main() {
  group('NotificationPrefs (logic thuần)', () {
    test('mặc định: mọi loại bật, giờ yên lặng bật 22:00–07:00', () {
      const p = NotificationPrefs();
      for (final k in NotifyKind.values) {
        expect(p.isOn(k), isTrue, reason: '$k');
      }
      expect([p.quiet.enabled, p.quiet.start, p.quiet.end], [true, 22.0, 7.0]);
    });

    test('giờ yên lặng qua nửa đêm: 22:00 và 06:59 yên lặng, 07:00 và 12:00 thì không', () {
      const q = QuietHours(enabled: true, start: 22, end: 7);
      expect(q.contains(at(22)), isTrue);
      expect(q.contains(at(23, 30)), isTrue);
      expect(q.contains(at(0)), isTrue);
      expect(q.contains(at(6, 59)), isTrue);
      expect(q.contains(at(7)), isFalse);
      expect(q.contains(at(12)), isFalse);
      expect(q.contains(at(21, 59)), isFalse);
    });

    test('cùng ngày (13:00–15:30): nửa mở [bắt đầu, kết thúc)', () {
      const q = QuietHours(enabled: true, start: 13, end: 15.5);
      expect([q.contains(at(12, 59)), q.contains(at(13)), q.contains(at(15, 29)), q.contains(at(15, 30))], [false, true, true, false]);
    });

    test('bắt đầu = kết thúc: không có khoảng yên lặng; tắt thì không bao giờ yên lặng', () {
      expect(const QuietHours(enabled: true, start: 8, end: 8).contains(at(8)), isFalse);
      expect(const QuietHours(enabled: false, start: 22, end: 7).contains(at(23)), isFalse);
    });

    test('deliveryFor: loại tắt → không báo; đang yên lặng → vào danh sách nhưng không âm thanh; còn lại → báo bình thường', () {
      final p = const NotificationPrefs().withKind(NotifyKind.mention, false);
      expect(p.deliveryFor(NotifyKind.mention, at(12)), Delivery.none);
      expect(p.deliveryFor(NotifyKind.mention, at(23)), Delivery.none, reason: 'tắt loại thắng giờ yên lặng');
      expect(p.deliveryFor(NotifyKind.task, at(23)), Delivery.silent);
      expect(p.deliveryFor(NotifyKind.task, at(12)), Delivery.alert);
    });

    test('JSON khứ hồi giữ nguyên lựa chọn', () {
      final p = const NotificationPrefs().withKind(NotifyKind.reply, false).withQuiet(const QuietHours(enabled: false, start: 21.5, end: 6));
      final q = NotificationPrefs.tryParse(p.toJsonString());
      expect([q.isOn(NotifyKind.reply), q.isOn(NotifyKind.invited), q.quiet.enabled, q.quiet.start, q.quiet.end], [false, true, false, 21.5, 6.0]);
    });

    test('dữ liệu hỏng, loại lạ, giờ ngoài khoảng: về mặc định / kẹp 0–23.5 làm tròn nửa giờ, không ném lỗi', () {
      expect(NotificationPrefs.tryParse('không phải json').isOn(NotifyKind.invited), isTrue);
      expect(NotificationPrefs.tryParse(null).quiet.start, 22.0);
      final q = NotificationPrefs.tryParse('{"kinds":{"invited":false,"loại-lạ":false},"quiet":{"enabled":true,"start":99,"end":-5}}');
      expect(q.isOn(NotifyKind.invited), isFalse);
      expect([q.quiet.start, q.quiet.end], [23.5, 0.0]);
      expect(NotificationPrefs.tryParse('{"quiet":{"start":"abc"}}').quiet.start, 22.0);
    });
  });

  group('notificationPrefsProvider', () {
    Future<ProviderContainer> make([Map<String, Object> saved = const {}]) async {
      SharedPreferences.setMockInitialValues(saved);
      final prefs = await SharedPreferences.getInstance();
      final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      addTearDown(c.dispose);
      return c;
    }

    test('đổi từng loại và giờ yên lặng, lưu bền sang container mới', () async {
      final c = await make();
      c.read(notificationPrefsProvider.notifier).setKind(NotifyKind.task, false);
      c.read(notificationPrefsProvider.notifier).setQuiet(const QuietHours(enabled: true, start: 23, end: 6.5));
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      final c2 = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      addTearDown(c2.dispose);
      final p = c2.read(notificationPrefsProvider);
      expect([p.isOn(NotifyKind.task), p.isOn(NotifyKind.invited), p.quiet.start, p.quiet.end], [false, true, 23.0, 6.5]);
    });

    test('dữ liệu lưu hỏng thì về mặc định', () async {
      final c = await make({'pref.notifications': '{hỏng'});
      expect(c.read(notificationPrefsProvider).isOn(NotifyKind.invited), isTrue);
    });
  });
}
