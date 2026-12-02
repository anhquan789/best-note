import 'dart:convert';

import 'package:best_note/data/privacy/privacy_state.dart';
import 'package:best_note/data/privacy/remote_flags.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final t1 = DateTime.utc(2026, 11, 1), t2 = DateTime.utc(2026, 11, 20);
  const none = RemoteFlags.none;

  group('chưa chọn thì không gửi gì', () {
    test('trạng thái ban đầu: cần chọn, không gửi đo lường và không gửi báo lỗi', () {
      const s = PrivacyState.initial;
      expect(needsChoice(s, currentVersion: 1), isTrue);
      expect(canSendAnalytics(s, currentVersion: 1, flags: none), isFalse);
      expect(canSendCrashReports(s, currentVersion: 1, flags: none), isFalse);
      expect(s.history, isEmpty);
    });
  });

  group('chọn Đồng ý / Không đồng ý', () {
    test('Đồng ý: gửi được đo lường; báo lỗi gửi được khi bật công tắc báo lỗi', () {
      final s = choose(PrivacyState.initial, shareUsage: true, crashReports: true, version: 1, now: t1);
      expect(needsChoice(s, currentVersion: 1), isFalse);
      expect(canSendAnalytics(s, currentVersion: 1, flags: none), isTrue);
      expect(canSendCrashReports(s, currentVersion: 1, flags: none), isTrue);
    });

    test('Không đồng ý: đã chọn (không hỏi lại) nhưng không gửi gì', () {
      final s = choose(PrivacyState.initial, shareUsage: false, crashReports: false, version: 1, now: t1);
      expect(needsChoice(s, currentVersion: 1), isFalse);
      expect(canSendAnalytics(s, currentVersion: 1, flags: none), isFalse);
      expect(canSendCrashReports(s, currentVersion: 1, flags: none), isFalse);
    });

    test('báo lỗi CHỈ gửi khi người dùng đồng ý chia sẻ dữ liệu sử dụng (bảng chân trị: 4 tổ hợp)', () {
      // (đồng ý chia sẻ, bật báo lỗi) → có gửi báo lỗi không
      final table = <(bool, bool, bool)>[(true, true, true), (true, false, false), (false, true, false), (false, false, false)];
      for (final (share, crash, sends) in table) {
        final s = choose(PrivacyState.initial, shareUsage: share, crashReports: crash, version: 1, now: t1);
        expect(canSendCrashReports(s, currentVersion: 1, flags: none), sends, reason: 'share=$share crash=$crash');
      }
    });

    test('mỗi lần chọn ghi vào lịch sử (thời điểm, hai lựa chọn, phiên bản chính sách), cũ nhất trước', () {
      var s = choose(PrivacyState.initial, shareUsage: true, crashReports: true, version: 1, now: t1);
      s = choose(s, shareUsage: false, crashReports: false, version: 1, now: t2);
      expect(s.history.length, 2);
      expect([for (final h in s.history) (h.at, h.shareUsage, h.crashReports, h.version)], [(t1, true, true, 1), (t2, false, false, 1)]);
    });

    test('không sửa trạng thái cũ (bất biến)', () {
      const before = PrivacyState.initial;
      choose(before, shareUsage: true, crashReports: true, version: 1, now: t1);
      expect(before.history, isEmpty);
      expect(before.shareUsage, isFalse);
    });
  });

  group('chính sách đổi phiên bản', () {
    test('phiên bản chính sách tăng (thêm loại dữ liệu): phải chọn lại và NGỪNG gửi cho tới khi chọn, dù trước đó đã đồng ý', () {
      final s = choose(PrivacyState.initial, shareUsage: true, crashReports: true, version: 1, now: t1);
      expect(needsChoice(s, currentVersion: 2), isTrue);
      expect(canSendAnalytics(s, currentVersion: 2, flags: none), isFalse);
      expect(canSendCrashReports(s, currentVersion: 2, flags: none), isFalse);
      final again = choose(s, shareUsage: true, crashReports: true, version: 2, now: t2);
      expect(needsChoice(again, currentVersion: 2), isFalse);
      expect(canSendAnalytics(again, currentVersion: 2, flags: none), isTrue);
    });

    test('phiên bản đã chọn MỚI hơn phiên bản hiện hành của app (hạ cấp app): vẫn coi là đã chọn', () {
      final s = choose(PrivacyState.initial, shareUsage: true, crashReports: false, version: 3, now: t1);
      expect(needsChoice(s, currentVersion: 2), isFalse);
    });
  });

  group('hạn chế từ hệ điều hành và công tắc từ xa', () {
    final consented = choose(PrivacyState.initial, shareUsage: true, crashReports: true, version: 1, now: t1);

    test('máy đang hạn chế theo dõi: không gửi đo lường dù đã đồng ý (luôn tôn trọng cài đặt của máy); báo lỗi kỹ thuật không bị ảnh hưởng', () {
      expect(canSendAnalytics(consented, currentVersion: 1, flags: none, osTrackingRestricted: true), isFalse);
      expect(canSendCrashReports(consented, currentVersion: 1, flags: none, osTrackingRestricted: true), isTrue);
    });

    test('công tắc từ xa tắt đo lường/báo lỗi: không gửi dù đã đồng ý', () {
      const killed = RemoteFlags(analyticsKilled: true, crashReportsKilled: true);
      expect(canSendAnalytics(consented, currentVersion: 1, flags: killed), isFalse);
      expect(canSendCrashReports(consented, currentVersion: 1, flags: killed), isFalse);
      const onlyAnalytics = RemoteFlags(analyticsKilled: true);
      expect(canSendCrashReports(consented, currentVersion: 1, flags: onlyAnalytics), isTrue);
    });
  });

  group('lưu và đọc lại (JSON)', () {
    test('khứ hồi giữ nguyên mọi trường kể cả lịch sử', () {
      var s = choose(PrivacyState.initial, shareUsage: true, crashReports: false, version: 1, now: t1);
      s = choose(s, shareUsage: false, crashReports: true, version: 2, now: t2);
      final back = PrivacyState.fromJson(jsonDecode(jsonEncode(s.toJson())) as Map<String, Object?>);
      expect((back.shareUsage, back.crashReports, back.version), (s.shareUsage, s.crashReports, s.version));
      expect([for (final h in back.history) (h.at, h.shareUsage, h.crashReports, h.version)], [for (final h in s.history) (h.at, h.shareUsage, h.crashReports, h.version)]);
    });

    test('dữ liệu hỏng/thiếu/sai kiểu: về trạng thái ban đầu AN TOÀN (chưa chọn, không gửi gì), không sập', () {
      for (final bad in <Map<String, Object?>>[{}, {'shareUsage': 'có'}, {'version': 'x', 'shareUsage': true}, {'history': 5}]) {
        final s = PrivacyState.fromJson(bad);
        expect(canSendAnalytics(s, currentVersion: 1, flags: none), isFalse, reason: '$bad');
      }
      expect(PrivacyState.tryParse('không phải json').version, isNull);
      expect(PrivacyState.tryParse(null).version, isNull);
    });

    test('lịch sử có mục hỏng: bỏ mục hỏng, giữ mục tốt', () {
      final s = PrivacyState.fromJson({
        'version': 1,
        'shareUsage': true,
        'crashReports': false,
        'history': [
          {'at': '2026-11-01T00:00:00.000Z', 'shareUsage': true, 'crashReports': false, 'version': 1},
          'rác',
          {'at': 'không-phải-ngày'},
        ],
      });
      expect(s.history.length, 1);
    });
  });

  group('công tắc từ xa (RemoteFlags)', () {
    test('đọc từ bản đồ: cờ đo lường, cờ báo lỗi, tính năng bị tắt; khóa lạ bị bỏ qua; sai kiểu coi như không tắt', () {
      final f = RemoteFlags.fromMap({'analyticsKilled': true, 'crashReportsKilled': 'có', 'disabledFeatures': ['gcal', 'sync', 5], 'khoaLa': 1});
      expect(f.analyticsKilled, isTrue);
      expect(f.crashReportsKilled, isFalse);
      expect(f.disabledFeatures, {'gcal', 'sync'});
      for (final bad in ['có', 1, 'true', [], {}]) {
        final g = RemoteFlags.fromMap({'analyticsKilled': bad, 'crashReportsKilled': bad});
        expect((g.analyticsKilled, g.crashReportsKilled), (false, false), reason: '$bad');
      }
    });

    test('featureAvailable: tính năng bị tắt từ xa thì không khả dụng; tính năng khác không ảnh hưởng', () {
      const f = RemoteFlags(disabledFeatures: {'gcal'});
      expect(f.featureAvailable('gcal'), isFalse);
      expect(f.featureAvailable('notes'), isTrue);
      expect(RemoteFlags.none.featureAvailable('gcal'), isTrue);
    });

    test('không có cờ (chưa tải được, lần đầu ngoại tuyến): không tắt gì; nhưng đo lường vẫn cần đồng ý nên vẫn không gửi', () {
      expect(RemoteFlags.none.analyticsKilled, isFalse);
      expect(canSendAnalytics(PrivacyState.initial, currentVersion: 1, flags: RemoteFlags.none), isFalse);
    });

    test('khứ hồi JSON và dữ liệu hỏng về "không tắt gì"', () {
      const f = RemoteFlags(analyticsKilled: true, disabledFeatures: {'sync'});
      final back = RemoteFlags.fromMap(jsonDecode(jsonEncode(f.toJson())) as Map<String, Object?>);
      expect((back.analyticsKilled, back.crashReportsKilled), (true, false));
      expect(back.disabledFeatures, {'sync'});
      expect(RemoteFlags.tryParse('hỏng').analyticsKilled, isFalse);
      expect(RemoteFlags.tryParse(null).disabledFeatures, isEmpty);
    });
  });
}
