import 'dart:convert';

import 'package:best_note/data/errors/crash_reporter.dart';
import 'package:best_note/data/errors/error_log.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q72: nhật ký lỗi cục bộ có giới hạn, chỉ gồm nguồn, loại lỗi, thời điểm, màn; không bao giờ có nội dung người dùng.
class _SecretError implements Exception {
  _SecretError(this.secret);
  final String secret;
  @override
  String toString() => '_SecretError: ghi chú "$secret" của a@b.com token=abc123';
}

void main() {
  final t0 = DateTime.utc(2026, 12, 11, 8);

  test('vòng 200 mục: mục cũ nhất bị bỏ, thứ tự giữ nguyên', () {
    final log = ErrorLog();
    for (var i = 0; i < 250; i++) {
      log.add(ErrorLogEntry(source: ErrorSource.flutter, type: 'E$i', atUtc: t0.add(Duration(seconds: i)), screen: '/notes'));
    }
    expect(ErrorLog.maxEntries, 200);
    expect(log.entries.length, 200);
    expect(log.entries.first.type, 'E50');
    expect(log.entries.last.type, 'E249');
  });

  test('JSON khứ hồi, và dữ liệu hỏng thì cho nhật ký rỗng (không sập)', () {
    final log = ErrorLog()..add(ErrorLogEntry(source: ErrorSource.zone, type: 'StateError', atUtc: t0, screen: '/notes/edit/:id'));
    final back = ErrorLog.fromJson(log.toJson());
    expect(back.entries.single.source, ErrorSource.zone);
    expect(back.entries.single.type, 'StateError');
    expect(back.entries.single.atUtc, t0);
    expect(back.entries.single.screen, '/notes/edit/:id');
    expect(ErrorLog.fromJson('không phải json').entries, isEmpty);
    expect(ErrorLog.fromJson('{"a":1}').entries, isEmpty);
    expect(ErrorLog.fromJson(null).entries, isEmpty);
  });

  test('screenOf: giữ tên màn, thay mã/id/token bằng :id', () {
    expect(screenOf('/notes'), '/notes');
    expect(screenOf('/notes/edit/n2/comments'), '/notes/edit/:id/comments');
    expect(screenOf('/i/AbCdEfGhIjKlMnOpQr'), '/i/:id');
    expect(screenOf('/calendar/event/e1?occ=2026-12-01'), '/calendar/event/:id');
    expect(screenOf(''), '/');
  });

  test('LocalCrashReporter chỉ ghi nguồn, loại lỗi, giờ, màn; nội dung lỗi và ngăn xếp không vào nhật ký', () {
    final log = ErrorLog();
    final saved = <String>[];
    final r = LocalCrashReporter(log: log, now: () => t0, currentScreen: () => '/notes/edit/BÍ-MẬT-123', onChanged: (l) => saved.add(l.toJson()));
    r.record(ErrorSource.flutter, _SecretError('BÍ-MẬT-123'), StackTrace.fromString('#0 BÍ-MẬT-123 (package:x/y.dart:1:1)'));
    final e = log.entries.single;
    expect((e.source, e.type, e.atUtc, e.screen), (ErrorSource.flutter, '_SecretError', t0, '/:id'.isEmpty ? '' : screenOf('/notes/edit/BÍ-MẬT-123')));
    final everything = jsonEncode([log.toJson(), saved]);
    for (final s in ['BÍ-MẬT-123', 'a@b.com', 'abc123', 'ghi chú']) {
      expect(everything.toLowerCase().contains(s.toLowerCase()), isFalse, reason: 'nhật ký không được chứa "$s"');
    }
    expect(saved, hasLength(1));
  });

  test('currentScreen lỗi thì vẫn ghi (màn "?"), reporter không bao giờ ném', () {
    final log = ErrorLog();
    final r = LocalCrashReporter(log: log, now: () => t0, currentScreen: () => throw StateError('x'));
    expect(() => r.record(ErrorSource.platform, 'chuỗi', null), returnsNormally);
    expect(log.entries.single.type, 'String');
    expect(log.entries.single.screen, '?');
  });
}
