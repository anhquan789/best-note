import 'package:best_note/data/privacy/crash_report.dart';
import 'package:best_note/data/privacy/remote_flags.dart';
import 'package:flutter_test/flutter_test.dart';

final t0 = DateTime.utc(2026, 12, 5, 9);

const stack = '''
#0      NoteRepo.save (package:best_note/data/notes_repo.dart:42:7)
#1      _EditorState.onSave (package:best_note/features/editor/editor_page.dart:118:5)
#2      _rootRunUnary (dart:async/zone.dart:1407:47)
''';

CrashReport build(Object error, {String s = stack, Set<String> secrets = const {}}) =>
    buildCrashReport(id: 'r1', error: error, stack: s, appVersion: '0.1.0+5', os: 'iOS 26.5', device: 'iPhone 17 Pro', now: t0, anonId: 'anon-7f3a', privateStrings: secrets);

/// SCR-PRIV-CRASH: báo lỗi chỉ có dấu vết kỹ thuật, không bao giờ có nội dung/tiêu đề/email/token.
void main() {
  group('buildCrashReport', () {
    test('giữ trường kỹ thuật: phiên bản, hệ điều hành, mẫu máy, loại lỗi, hàm + dòng, giờ, mã ẩn danh', () {
      final r = build(StateError('x'));
      expect((r.appVersion, r.os, r.device, r.anonId, r.atUtc), ('0.1.0+5', 'iOS 26.5', 'iPhone 17 Pro', 'anon-7f3a', t0));
      expect(r.errorType, 'StateError');
      expect(r.frames.first, 'NoteRepo.save notes_repo.dart:42');
      expect(r.frames.length, 3);
    });
    test('thông điệp lỗi chứa tiêu đề, nội dung, email, token: KHÔNG có trong báo lỗi', () {
      final e = StateError('Không lưu được "Họp ngân sách quý 1": Chốt 120 triệu cho Kuma, gửi quan@example.com, token=eyJhbGciOiJIUzI1NiJ9.abc.def');
      final text = reportText(build(e));
      for (final leak in ['Họp ngân sách', 'Chốt 120', 'Kuma', 'quan@example.com', 'eyJhbGci', 'token=']) {
        expect(text.contains(leak), isFalse, reason: leak);
      }
    });
    test('loại lỗi tùy biến mang nội dung (toString lạ) vẫn không lọt: chỉ dùng tên kiểu', () {
      final r = build(_Weird('Ghi chú bí mật của Linh'));
      expect(r.errorType, '_Weird');
      expect(reportText(r).contains('bí mật'), isFalse);
    });
    test('dấu vết có chuỗi riêng tư (tên hàm lạ/đường dẫn chứa email): bị che', () {
      final r = build(StateError('x'), s: '#0      quan@example.com.save (package:best_note/a.dart:1:1)\n', secrets: {'Kuma'});
      expect(reportText(r).contains('quan@example.com'), isFalse);
    });
    test('chuỗi riêng tư đã biết (tiêu đề, tên) bị che dù lọt vào chỗ cho phép', () {
      final r = build(StateError('x'), s: '#0      Kuma.save (package:best_note/a.dart:1:1)\n', secrets: {'Kuma'});
      expect(reportText(r).contains('Kuma'), isFalse);
    });
    test('trường thiết bị bẩn bị làm sạch và cắt ngắn', () {
      final r = buildCrashReport(id: 'r', error: 1, stack: '', appVersion: '1.0', os: 'iOS <script>' * 10, device: 'a@b.c', now: t0, anonId: 'z');
      expect(r.os.length, lessThanOrEqualTo(40));
      expect(r.os.contains('<'), isFalse);
      expect(r.device.contains('@'), isFalse);
    });
    test('dấu vết rỗng hoặc rác: không sập, không có dòng', () {
      expect(build(StateError('x'), s: '').frames, isEmpty);
      expect(build(StateError('x'), s: 'không phải dấu vết\nxyz').frames, isEmpty);
    });
  });

  group('hàng đợi', () {
    CrashReport r(int i) => build(StateError('x')).copyForTest(id: 'r$i');
    test('giữ tối đa N báo lỗi mới nhất, không sửa danh sách gốc', () {
      var q = <CrashReport>[];
      for (var i = 0; i < 25; i++) {
        final before = q;
        q = enqueueReport(q, r(i), maxItems: 20);
        expect(identical(before, q), isFalse);
      }
      expect(q.length, 20);
      expect(q.first.id, 'r5');
      expect(q.last.id, 'r24');
    });
    test('chỉ gửi khi được phép và có mạng; còn lại giữ nguyên trên máy', () {
      final q = [r(1), r(2)];
      expect(flushable(q, canSend: true, offline: false).length, 2);
      expect(flushable(q, canSend: true, offline: true), isEmpty);
      expect(flushable(q, canSend: false, offline: false), isEmpty);
    });
  });

  group('công tắc từ xa', () {
    test('mặc định không tắt gì: mọi tính năng dùng được', () {
      final v = killSwitchView(RemoteFlags.none);
      expect(v.off, isEmpty);
      expect(v.anyOff, isFalse);
      expect(v.working, containsAll(['notes', 'calendar', 'gcal', 'sync']));
    });
    test('tắt gcal: gcal ở danh sách tắt, ghi chú và lịch vẫn dùng được', () {
      final v = killSwitchView(const RemoteFlags(disabledFeatures: {'gcal'}));
      expect(v.off, ['gcal']);
      expect(v.working, containsAll(['notes', 'calendar', 'sync']));
      expect(v.working.contains('gcal'), isFalse);
    });
    test('cờ lạ bị bỏ qua; không thể tắt ghi chú/lịch qua cờ', () {
      final v = killSwitchView(const RemoteFlags(disabledFeatures: {'notes', 'calendar', 'khong-biet'}));
      expect(v.off, isEmpty);
      expect(v.working, containsAll(['notes', 'calendar']));
    });
    test('đọc cờ từ JSON hỏng thì không tắt gì', () => expect(killSwitchView(RemoteFlags.tryParse('{hỏng')).anyOff, isFalse));
  });
}

class _Weird {
  _Weird(this.s);
  final String s;
  @override
  String toString() => s;
}

extension on CrashReport {
  CrashReport copyForTest({String? id}) => CrashReport(id: id ?? this.id, appVersion: appVersion, os: os, device: device, errorType: errorType, frames: frames, atUtc: atUtc, anonId: anonId);
}
