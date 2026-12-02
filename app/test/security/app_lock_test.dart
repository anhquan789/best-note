import 'package:best_note/data/fake/fake_app_lock_service.dart';
import 'package:best_note/data/security/app_lock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  var now = DateTime.utc(2026, 11, 20, 8);
  late FakeAppLockService svc;

  AppLockController make({bool enabled = true, LockTimeout timeout = LockTimeout.immediately}) => AppLockController(service: svc, now: () => now, enabled: enabled, timeout: timeout);

  setUp(() {
    now = DateTime.utc(2026, 11, 20, 8);
    svc = FakeAppLockService();
  });

  group('khóa khi mở app và khi quay lại từ nền', () {
    test('bật khóa: khởi động nguội là bị khóa; tắt khóa thì không bao giờ khóa', () {
      expect(make().locked, isTrue);
      final off = make(enabled: false);
      expect(off.locked, isFalse);
      off.onBackgrounded();
      now = now.add(const Duration(days: 1));
      off.onResumed();
      expect(off.locked, isFalse);
    });

    // (thời gian chờ, giây ở nền, có khóa không)
    final cases = <(LockTimeout, int, bool)>[
      (LockTimeout.immediately, 0, true),
      (LockTimeout.immediately, 5, true),
      (LockTimeout.oneMinute, 59, false),
      (LockTimeout.oneMinute, 60, true),
      (LockTimeout.oneMinute, 61, true),
      (LockTimeout.fiveMinutes, 299, false),
      (LockTimeout.fiveMinutes, 300, true),
      (LockTimeout.fifteenMinutes, 899, false),
      (LockTimeout.fifteenMinutes, 900, true),
      (LockTimeout.fifteenMinutes, 86400, true),
    ];
    for (final (timeout, secs, locks) in cases) {
      test('thời gian chờ ${timeout.name}, ở nền $secs giây → ${locks ? 'khóa' : 'không khóa'}', () async {
        final c = make(timeout: timeout);
        await c.unlock();
        expect(c.locked, isFalse);
        c.onBackgrounded();
        now = now.add(Duration(seconds: secs));
        c.onResumed();
        expect(c.locked, locks);
      });
    }

    test('nhiều sự kiện vào nền liên tiếp (inactive → paused) chỉ tính mốc ĐẦU TIÊN; không bị kéo dài bởi sự kiện sau', () async {
      final c = make(timeout: LockTimeout.oneMinute);
      await c.unlock();
      c.onBackgrounded();
      now = now.add(const Duration(seconds: 40));
      c.onBackgrounded(); // sự kiện thứ hai: không được đặt lại mốc
      now = now.add(const Duration(seconds: 25));
      c.onResumed();
      expect(c.locked, isTrue, reason: '65 giây kể từ lần vào nền đầu tiên');
    });

    test('quay lại mà không có sự kiện vào nền trước đó: không đổi trạng thái', () async {
      final c = make(timeout: LockTimeout.oneMinute);
      await c.unlock();
      c.onResumed();
      expect(c.locked, isFalse);
    });

    test('đồng hồ bị chỉnh lùi trong lúc ở nền: coi như đã hết thời gian chờ (khóa) — không để người khác kéo dài bằng cách chỉnh giờ', () async {
      final c = make(timeout: LockTimeout.fiveMinutes);
      await c.unlock();
      c.onBackgrounded();
      now = now.subtract(const Duration(hours: 2));
      c.onResumed();
      expect(c.locked, isTrue);
    });

    test('đã khóa thì quay lại vẫn khóa; vào nền rồi quay lại nhanh khi chưa mở khóa vẫn khóa', () {
      final c = make(timeout: LockTimeout.fifteenMinutes);
      c.onBackgrounded();
      c.onResumed();
      expect(c.locked, isTrue);
    });

    test('đang khóa thì nội dung phải được ẩn trong màn hình đa nhiệm; mở khóa thì không cần ẩn (trừ khi người dùng bật ẩn luôn)', () async {
      final c = make(timeout: LockTimeout.fifteenMinutes);
      expect(c.shouldObscureSnapshot, isTrue);
      await c.unlock();
      expect(c.shouldObscureSnapshot, isFalse);
      c.onBackgrounded();
      expect(c.shouldObscureSnapshot, isTrue, reason: 'ảnh chụp màn hình đa nhiệm lấy lúc vừa vào nền: phải che ngay dù chưa hết thời gian chờ');
      c.onResumed();
      expect(c.shouldObscureSnapshot, isFalse);
    });
  });

  group('mở khóa', () {
    test('xác thực thành công: mở khóa, xóa bộ đếm thất bại', () async {
      svc.results = [AuthOutcome.failed, AuthOutcome.success];
      final c = make();
      expect(await c.unlock(), UnlockResult.failed);
      expect(c.failedAttempts, 1);
      expect(await c.unlock(), UnlockResult.success);
      expect((c.locked, c.failedAttempts), (false, 0));
    });

    test('người dùng hủy hộp thoại: vẫn khóa, KHÔNG tính là thất bại', () async {
      svc.results = [AuthOutcome.cancelled];
      final c = make();
      expect(await c.unlock(), UnlockResult.cancelled);
      expect((c.locked, c.failedAttempts), (true, 0));
    });

    test('thiết bị không hỗ trợ/chưa cài sinh trắc học hay mật mã: vẫn khóa, báo "unavailable" (không mở khóa nhầm)', () async {
      svc.results = [AuthOutcome.unavailable];
      final c = make();
      expect(await c.unlock(), UnlockResult.unavailable);
      expect(c.locked, isTrue);
    });

    test('plugin ném lỗi: coi như thất bại an toàn (vẫn khóa), không sập', () async {
      svc.throwOnAuth = true;
      final c = make();
      expect(await c.unlock(), UnlockResult.failed);
      expect(c.locked, isTrue);
    });

    test('mở khóa khi chưa bị khóa: trả thành công mà không gọi hộp thoại', () async {
      final c = make(enabled: false);
      expect(await c.unlock(), UnlockResult.success);
      expect(svc.calls, 0);
    });

    test('hai lần bấm mở khóa chồng nhau chỉ gọi hộp thoại MỘT lần', () async {
      svc.delay = true;
      final c = make();
      final a = c.unlock(), b = c.unlock();
      svc.release();
      final r = await Future.wait([a, b]);
      expect(svc.calls, 1);
      expect(r, [UnlockResult.success, UnlockResult.success]);
    });
  });

  group('chống dò: thất bại liên tiếp', () {
    test('5 lần thất bại liên tiếp: khóa tạm 30 giây, trong thời gian đó không gọi hộp thoại', () async {
      svc.results = List.filled(5, AuthOutcome.failed);
      final c = make();
      for (var i = 0; i < 5; i++) {
        expect(await c.unlock(), UnlockResult.failed);
      }
      final calls = svc.calls;
      final r = await c.unlock();
      expect(r, UnlockResult.tooManyAttempts);
      expect(svc.calls, calls, reason: 'không gọi dịch vụ khi đang bị khóa tạm');
      expect(c.retryAfter, now.add(const Duration(seconds: 30)));
    });

    test('hết thời gian khóa tạm thì thử lại được; thất bại nữa thì thời gian gấp đôi (60 s, 120 s...), tối đa 15 phút', () async {
      svc.results = List.filled(60, AuthOutcome.failed);
      final c = make();
      var wait = 30;
      for (var round = 0; round < 6; round++) {
        for (var i = 0; i < (round == 0 ? 5 : 1); i++) {
          expect(await c.unlock(), UnlockResult.failed);
        }
        expect(c.retryAfter, now.add(Duration(seconds: wait.clamp(30, 900))), reason: 'vòng $round');
        expect(await c.unlock(), UnlockResult.tooManyAttempts);
        now = now.add(Duration(seconds: wait.clamp(30, 900)));
        wait *= 2;
      }
    });

    test('thành công xóa bộ đếm và thời gian khóa tạm; hủy hộp thoại không làm tăng bộ đếm', () async {
      svc.results = [...List.filled(4, AuthOutcome.failed), AuthOutcome.cancelled, AuthOutcome.success, AuthOutcome.failed];
      final c = make();
      for (var i = 0; i < 4; i++) {
        await c.unlock();
      }
      expect(c.failedAttempts, 4);
      await c.unlock(); // hủy
      expect(c.failedAttempts, 4);
      expect(await c.unlock(), UnlockResult.success);
      expect(c.failedAttempts, 0);
      c.onBackgrounded();
      c.onResumed();
      expect(await c.unlock(), UnlockResult.failed);
      expect(c.failedAttempts, 1);
    });

    test('đồng hồ chỉnh lùi không rút ngắn thời gian khóa tạm', () async {
      svc.results = List.filled(5, AuthOutcome.failed);
      final c = make();
      for (var i = 0; i < 5; i++) {
        await c.unlock();
      }
      now = now.subtract(const Duration(hours: 3));
      expect(await c.unlock(), UnlockResult.tooManyAttempts);
    });
  });

  group('bật/tắt khóa và đổi thời gian chờ', () {
    test('bật khóa cần xác thực thành công trước (không tự khóa mình ngoài ý muốn); thất bại thì vẫn tắt', () async {
      final c = make(enabled: false);
      svc.results = [AuthOutcome.failed];
      expect(await c.enable(), isFalse);
      expect(c.enabled, isFalse);
      svc.results = [AuthOutcome.success];
      expect(await c.enable(), isTrue);
      expect(c.enabled, isTrue);
      expect(c.locked, isFalse, reason: 'vừa xác thực xong nên đang mở');
    });

    test('thiết bị không có sinh trắc học/mật mã: không bật được khóa', () async {
      svc.results = [AuthOutcome.unavailable];
      final c = make(enabled: false);
      expect(await c.enable(), isFalse);
      expect(c.enabled, isFalse);
    });

    test('tắt khóa cần xác thực thành công; thất bại hoặc hủy thì vẫn bật', () async {
      final c = make();
      await c.unlock();
      svc.results = [AuthOutcome.cancelled, AuthOutcome.failed, AuthOutcome.success];
      expect(await c.disable(), isFalse);
      expect(await c.disable(), isFalse);
      expect(c.enabled, isTrue);
      expect(await c.disable(), isTrue);
      expect(c.enabled, isFalse);
      expect(c.locked, isFalse);
    });

    test('đổi thời gian chờ có hiệu lực cho lần vào nền kế tiếp', () async {
      final c = make(timeout: LockTimeout.fifteenMinutes);
      await c.unlock();
      c.setTimeout(LockTimeout.oneMinute);
      c.onBackgrounded();
      now = now.add(const Duration(minutes: 2));
      c.onResumed();
      expect(c.locked, isTrue);
    });
  });

  test('mọi mức thời gian chờ có tên tiếng Việt hiển thị và khoảng thời gian tăng dần', () {
    final secs = [for (final t in LockTimeout.values) t.duration.inSeconds];
    expect([...secs]..sort(), secs);
    for (final t in LockTimeout.values) {
      expect(t.label, isNotEmpty);
    }
    expect(LockTimeout.immediately.duration, Duration.zero);
  });
}
