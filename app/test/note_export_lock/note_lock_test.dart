import 'dart:convert';

import 'package:best_note/data/fake/fake_app_lock_service.dart';
import 'package:best_note/data/security/app_lock.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('NoteLockSettings (lưu bền)', () {
    test('mặc định: chưa khóa, ẩn xem trước, khóa lại sau 1 phút', () {
      const s = NoteLockSettings();
      expect((s.enabled, s.hidePreview, s.relock), (false, true, NoteRelock.oneMinute));
    });
    test('khứ hồi JSON và so sánh theo giá trị', () {
      const s = NoteLockSettings(enabled: true, hidePreview: false, relock: NoteRelock.fiveMinutes);
      expect(decodeNoteLock(jsonDecode(jsonEncode(s.toJson()))), s);
      expect(s.copyWith(enabled: false), isNot(s));
      expect(s.copyWith(), s);
      expect(s.hashCode, const NoteLockSettings(enabled: true, hidePreview: false, relock: NoteRelock.fiveMinutes).hashCode);
    });
    test('dữ liệu hỏng/thiếu/sai kiểu thì trả mặc định (không tự khóa chết)', () {
      for (final bad in [null, 5, 'x', [], {'enabled': 'yes', 'relock': 'bay-gio'}]) {
        final s = decodeNoteLock(bad);
        expect(s.enabled, isFalse, reason: '$bad');
        expect(s.relock, NoteRelock.oneMinute, reason: '$bad');
      }
    });
    test('map nhiều ghi chú khứ hồi; chuỗi hỏng thì rỗng; bỏ mục không khóa', () {
      final all = {'a': const NoteLockSettings(enabled: true), 'b': const NoteLockSettings(enabled: true, relock: NoteRelock.immediately), 'c': const NoteLockSettings()};
      final back = decodeNoteLocks(encodeNoteLocks(all));
      expect(back.keys, {'a', 'b'});
      expect(back['b']!.relock, NoteRelock.immediately);
      expect(decodeNoteLocks('{không phải json'), isEmpty);
      expect(decodeNoteLocks(null), isEmpty);
    });
  });

  group('NoteLockSession', () {
    late FakeAppLockService svc;
    late DateTime clock;
    late NoteLockSession session;
    const on = NoteLockSettings(enabled: true);
    setUp(() {
      svc = FakeAppLockService();
      clock = DateTime.utc(2026, 12, 4, 9);
      session = NoteLockSession(service: svc, now: () => clock);
    });

    test('ghi chú không bật khóa thì không bao giờ khóa', () {
      expect(session.isLocked('n1', const NoteLockSettings()), isFalse);
    });
    test('bật khóa: khóa cho tới khi xác thực thành công', () async {
      expect(session.isLocked('n1', on), isTrue);
      expect(await session.unlock('n1', on), UnlockResult.success);
      expect(session.isLocked('n1', on), isFalse);
      expect(session.isLocked('n2', on), isTrue, reason: 'chỉ ghi chú này được mở');
    });
    test('hủy, không hỗ trợ, lỗi plugin, sai: giữ khóa', () async {
      svc.results = [AuthOutcome.cancelled, AuthOutcome.unavailable, AuthOutcome.failed];
      expect(await session.unlock('n1', on), UnlockResult.cancelled);
      expect(await session.unlock('n1', on), UnlockResult.unavailable);
      expect(await session.unlock('n1', on), UnlockResult.failed);
      svc.throwOnAuth = true;
      expect(await session.unlock('n1', on), UnlockResult.failed);
      expect(session.isLocked('n1', on), isTrue);
    });
    test('khóa lại sau thời gian đã chọn (1 phút, 5 phút); đồng hồ chỉnh lùi thì khóa', () async {
      await session.unlock('n1', on);
      clock = clock.add(const Duration(seconds: 59));
      expect(session.isLocked('n1', on), isFalse);
      clock = clock.add(const Duration(seconds: 1));
      expect(session.isLocked('n1', on), isTrue);
      const five = NoteLockSettings(enabled: true, relock: NoteRelock.fiveMinutes);
      await session.unlock('n2', five);
      clock = clock.add(const Duration(minutes: 4));
      expect(session.isLocked('n2', five), isFalse);
      clock = clock.subtract(const Duration(hours: 1));
      expect(session.isLocked('n2', five), isTrue, reason: 'đồng hồ lùi');
    });
    test('"Ngay": giữ mở khi đang xem, khóa lại khi rời ghi chú hoặc app vào nền', () async {
      const now = NoteLockSettings(enabled: true, relock: NoteRelock.immediately);
      await session.unlock('n1', now);
      clock = clock.add(const Duration(minutes: 10));
      expect(session.isLocked('n1', now), isFalse);
      session.onBackgrounded({'n1': now});
      expect(session.isLocked('n1', now), isTrue);
      await session.unlock('n1', now);
      session.lockNow('n1');
      expect(session.isLocked('n1', now), isTrue);
    });
    test('vào nền không khóa lại ghi chú đặt 1/5 phút', () async {
      await session.unlock('n1', on);
      session.onBackgrounded({'n1': on});
      expect(session.isLocked('n1', on), isFalse);
    });
    test('sai 3 lần liên tiếp: chờ 30 giây (không gọi dịch vụ), hết chờ thử lại được, thành công thì xóa đếm', () async {
      svc.results = [AuthOutcome.failed, AuthOutcome.failed, AuthOutcome.failed];
      for (var i = 0; i < 3; i++) {
        await session.unlock('n1', on);
      }
      expect(session.retryAfter('n1'), clock.add(NoteLockSession.cooldown));
      final calls = svc.calls;
      expect(await session.unlock('n1', on), UnlockResult.tooManyAttempts);
      expect(svc.calls, calls);
      expect(await session.unlock('n2', on), UnlockResult.success, reason: 'ghi chú khác không bị ảnh hưởng');
      clock = clock.add(NoteLockSession.cooldown);
      expect(await session.unlock('n1', on), UnlockResult.success);
      expect(session.retryAfter('n1'), isNull);
    });
    test('markUnlocked: vừa bật khóa khi đang xem thì không bị khóa ngay, nhưng vẫn khóa lại theo thời gian', () {
      session.markUnlocked('n1');
      expect(session.isLocked('n1', on), isFalse);
      clock = clock.add(const Duration(minutes: 1));
      expect(session.isLocked('n1', on), isTrue);
    });
    test('tắt khóa rồi bật lại: lại phải xác thực', () async {
      await session.unlock('n1', on);
      expect(session.isLocked('n1', const NoteLockSettings()), isFalse);
      session.lockNow('n1');
      expect(session.isLocked('n1', on), isTrue);
    });
  });
}
