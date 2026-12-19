import 'dart:io';

import 'package:best_note/data/analytics/analytics_sink.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q98: quét mã giữ cho đo lường không bị lạm dụng về sau.
/// (1) Mọi lời gọi `.log(` của `AnalyticsSink` trong `app/lib` dùng tên sự kiện CÓ SẴN trong `analyticsAllowlist`, khóa thuộc tính thuộc danh sách cho phép
///     của sự kiện đó, và giá trị là hằng (chuỗi không nội suy, bool, số, hoặc `điều_kiện ? 'a' : 'b'`); không nội suy chuỗi, không lấy từ nội dung người dùng.
/// (2) Mọi sự kiện trong danh sách cho phép có ít nhất một nơi ghi (không để mục chết).
/// (3) Bảng sự kiện trong `docs/features/analytics-events/README.md` khớp danh sách cho phép.

class Call {
  Call(this.file, this.line, this.args);
  final String file;
  final int line;
  final List<String> args;
}

/// Tách [s] theo dấu phẩy ở mức ngoài cùng (bỏ qua trong chuỗi, ngoặc tròn, ngoặc nhọn, ngoặc vuông).
List<String> splitTop(String s) {
  final out = <String>[];
  var depth = 0, start = 0;
  String? q;
  for (var i = 0; i < s.length; i++) {
    final c = s[i];
    if (q != null) {
      if (c == r'\') {
        i++;
      } else if (c == q) {
        q = null;
      }
      continue;
    }
    if (c == "'" || c == '"') {
      q = c;
    } else if ('({['.contains(c)) {
      depth++;
    } else if (')}]'.contains(c)) {
      depth--;
    } else if (c == ',' && depth == 0) {
      out.add(s.substring(start, i).trim());
      start = i + 1;
    }
  }
  final last = s.substring(start).trim();
  if (last.isNotEmpty) out.add(last);
  return out;
}

/// Các lời gọi `<...>analyticsSinkProvider).log(...)` hoặc `<biến tên có chữ sink>.log(...)` trong [src].
List<Call> analyticsCalls(String file, String src) {
  final out = <Call>[];
  final re = RegExp(r'(analyticsSinkProvider\)|[sS]ink)\s*\.log\(');
  for (final m in re.allMatches(src)) {
    var depth = 1, i = m.end;
    String? q;
    for (; i < src.length && depth > 0; i++) {
      final c = src[i];
      if (q != null) {
        if (c == r'\') {
          i++;
        } else if (c == q) {
          q = null;
        }
        continue;
      }
      if (c == "'" || c == '"') {
        q = c;
      } else if (c == '(') {
        depth++;
      } else if (c == ')') {
        depth--;
      }
    }
    out.add(Call(file, '\n'.allMatches(src.substring(0, m.start)).length + 1, splitTop(src.substring(m.end, i - 1))));
  }
  return out;
}

final _strLit = RegExp(r"^'[^'$\\]*'$");
final _num = RegExp(r'^-?\d+(\.\d+)?$');
final _ternary = RegExp(r"^[\w.]+\s*\?\s*'[^'$\\]*'\s*:\s*'[^'$\\]*'$");

/// Ngoại lệ có chủ đích: giá trị là một biến nhưng biến đó luôn là hằng cố định. Mỗi mục kèm lý do; test chống ngoại lệ thừa ở dưới.
const _identExceptions = <(String, String), String>{
  ('lib/core/router/app_shell.dart', 'id'): 'mã tab chính cố định (notes/calendar/settings/notifications) lấy từ danh sách tab của app',
  ('lib/features/notes/new_note_page.dart', 'kind'): 'cách bắt đầu cố định: blank/checklist/template, truyền từ các nút của màn',
};

const _banned = ['.title', '.name', '.email', '.text', '.body', '.preview', '.label', r'$'];

/// Mọi vi phạm của danh sách lời gọi (rỗng nếu sạch).
List<String> violations(List<Call> calls, {Map<(String, String), String> exceptions = _identExceptions, Set<(String, String)>? used}) {
  final v = <String>[];
  for (final c in calls) {
    String at(String why) => '${c.file}:${c.line}: $why';
    if (c.args.isEmpty) {
      v.add(at('thiếu tên sự kiện'));
      continue;
    }
    final nameLit = c.args.first;
    if (!_strLit.hasMatch(nameLit)) {
      v.add(at('tên sự kiện phải là chuỗi hằng không nội suy: $nameLit'));
      continue;
    }
    final name = nameLit.substring(1, nameLit.length - 1);
    final allowed = analyticsAllowlist[name];
    if (allowed == null) {
      v.add(at('tên sự kiện "$name" không có trong analyticsAllowlist'));
      continue;
    }
    if (c.args.length > 2) v.add(at('chỉ nhận tên và một bản đồ thuộc tính'));
    if (c.args.length < 2) continue;
    final map = c.args[1];
    if (!map.startsWith('{') || !map.endsWith('}')) {
      v.add(at('thuộc tính phải là bản đồ hằng viết thẳng: $map'));
      continue;
    }
    for (final e in splitTop(map.substring(1, map.length - 1))) {
      final km = RegExp(r"^'([^'$\\]*)'\s*:\s*(.+)$", dotAll: true).firstMatch(e);
      if (km == null) {
        v.add(at('khóa thuộc tính phải là chuỗi hằng: $e'));
        continue;
      }
      final key = km.group(1)!, val = km.group(2)!.trim();
      if (!allowed.contains(key)) v.add(at('khóa "$key" không được phép cho "$name"'));
      if (_strLit.hasMatch(val) || val == 'true' || val == 'false' || _num.hasMatch(val) || _ternary.hasMatch(val)) continue;
      if (_banned.any(val.contains)) {
        v.add(at('giá trị "$val" của "$key" lấy từ nội dung hoặc nội suy chuỗi'));
        continue;
      }
      final ex = (c.file, val);
      if (exceptions.containsKey(ex)) {
        used?.add(ex);
        continue;
      }
      v.add(at('giá trị "$val" của "$key" không phải hằng (thêm vào _identExceptions kèm lý do nếu chắc chắn là hằng cố định)'));
    }
  }
  return v;
}

List<File> _dartFiles() => [for (final f in Directory('lib').listSync(recursive: true)) if (f is File && f.path.endsWith('.dart')) f];

void main() {
  group('bộ dò: bắt đúng lời gọi sai trên mã mẫu', () {
    List<String> scan(String src) => violations(analyticsCalls('lib/x.dart', src));
    test('lời gọi đúng: không vi phạm', () {
      expect(scan("ref.read(analyticsSinkProvider).log('app_open');"), isEmpty);
      expect(scan("sink.log('screen_view', {'screen': 'notes'});"), isEmpty);
      expect(scan("sink.log('sync_finished', {'result': ok ? 'ok' : 'error'});"), isEmpty);
    });
    test('tên sự kiện lạ', () => expect(scan("ref.read(analyticsSinkProvider).log('note_title_opened');").single, contains('không có trong analyticsAllowlist')));
    test('nội suy chuỗi từ nội dung người dùng', () {
      expect(scan(r"sink.log('screen_view', {'screen': 'note-$title'});").single, contains('nội suy chuỗi'));
      expect(scan(r"sink.log('screen_view', {'screen': '$title'});"), isNotEmpty);
    });
    test('giá trị lấy từ tên/email/tiêu đề', () {
      expect(scan("sink.log('screen_view', {'screen': note.title});").single, contains('lấy từ nội dung'));
      expect(scan("sink.log('feature_used', {'feature': user.email});").single, contains('lấy từ nội dung'));
      expect(scan("sink.log('feature_used', {'feature': member.name});").single, contains('lấy từ nội dung'));
    });
    test('khóa lạ cho sự kiện, tên là biến, thiếu bản đồ hằng', () {
      expect(scan("sink.log('screen_view', {'title': 'x'});").single, contains('không được phép'));
      expect(scan("sink.log(eventName);").single, contains('chuỗi hằng'));
      expect(scan("sink.log('screen_view', props);").single, contains('bản đồ hằng'));
    });
    test('biến trần không nằm trong ngoại lệ bị bắt', () => expect(scan("sink.log('screen_view', {'screen': tab});").single, contains('không phải hằng')));
    test('dấu phẩy trong chuỗi hoặc ngoặc không làm tách sai', () {
      final c = analyticsCalls('lib/x.dart', "sink.log('screen_view', {'screen': 'a,b'});").single;
      expect(c.args, hasLength(2));
    });
  });

  group('quét mã thật trong app/lib', () {
    final calls = [for (final f in _dartFiles()) ...analyticsCalls(f.path, f.readAsStringSync())];

    test('có lời gọi để kiểm (quét không rỗng)', () => expect(calls.length, greaterThanOrEqualTo(6)));

    test('(1) mọi lời gọi ghi sự kiện hợp lệ: tên trong danh sách cho phép, thuộc tính là hằng', () {
      expect(violations(calls), isEmpty);
    });

    test('(2) mọi sự kiện trong danh sách cho phép có ít nhất một nơi ghi', () {
      final used = {for (final c in calls) if (c.args.isNotEmpty && _strLit.hasMatch(c.args.first)) c.args.first.substring(1, c.args.first.length - 1)};
      final dead = analyticsAllowlist.keys.where((k) => !used.contains(k)).toList();
      expect(dead, isEmpty, reason: 'sự kiện không có nơi ghi: $dead (xóa khỏi danh sách hoặc thêm nơi ghi)');
    });

    test('ngoại lệ biến-hằng không thừa: mỗi mục thật sự được dùng ở đúng tệp', () {
      final used = <(String, String)>{};
      violations(calls, used: used);
      final stale = _identExceptions.keys.where((k) => !used.contains(k)).toList();
      expect(stale, isEmpty, reason: 'ngoại lệ không còn dùng, hãy xóa: $stale');
    });

    test('ngoại lệ không bao giờ cho giá trị lấy từ nội dung', () {
      for (final e in _identExceptions.keys) {
        expect(_banned.any(e.$2.contains), isFalse, reason: '${e.$1}: ${e.$2}');
      }
    });
  });

  group('(3) bảng sự kiện trong README khớp danh sách cho phép', () {
    final readme = File('../docs/features/analytics-events/README.md').readAsStringSync();
    // Hàng bảng: | `sự_kiện` | thuộc tính | ... |
    final rows = [for (final m in RegExp(r'^\| `([a-z_]+)` \| ([^|]*) \|', multiLine: true).allMatches(readme)) (m.group(1)!, m.group(2)!.trim())];

    test('đủ và đúng tập sự kiện', () => expect({for (final r in rows) r.$1}, analyticsAllowlist.keys.toSet()));

    test('khóa thuộc tính ở mỗi sự kiện khớp danh sách cho phép', () {
      final byEvent = <String, Set<String>>{};
      for (final r in rows) {
        final keys = {for (final m in RegExp(r'`([a-z_]+)`\s*=').allMatches(r.$2)) m.group(1)!};
        byEvent.putIfAbsent(r.$1, () => {}).addAll(keys);
      }
      for (final e in analyticsAllowlist.entries) {
        expect(byEvent[e.key], e.value, reason: 'thuộc tính của ${e.key} trong README');
      }
    });
  });
}
