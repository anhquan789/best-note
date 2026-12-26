import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Q245: chỉ còn hai cách đọc lại danh sách (`SilentReload` và `invalidateSelf`), và provider nào đọc DB cục bộ để dựng danh sách đều phải theo dõi
/// `localWriteTickProvider`, nếu không dữ liệu kéo về từ máy khác chỉ hiện khi provider dựng lại.

/// Provider đọc DB cục bộ nhưng KHÔNG cần theo dõi, kèm lý do. Mục không còn khớp phải bỏ khỏi đây.
const _allowed = <String, String>{
  'noteDocumentProvider': 'một ghi chú, không phải danh sách',
  'noteViewDocProvider': 'một ghi chú, không phải danh sách',
  'dailyNoteProvider': 'một ghi chú, không phải danh sách',
  'editorProvider': 'trình soạn: đọc lại lúc đang gõ sẽ đè chữ; xung đột đi theo đường đồng bộ',
  'noteLinkIndexProvider': 'dựng từ notesProvider (đã theo dõi)',
  'meetingNotesProvider': 'dựng từ lịch, ghi chú, liên kết (đều đã theo dõi)',
  'attachmentsProvider': 'tệp đính kèm chỉ nằm trên máy, chưa đồng bộ',
  'syncQueueProvider': 'theo syncStatusProvider (hàng đợi, không phải dữ liệu nội dung)',
  'sharedRejectedCountProvider': 'theo syncStatusProvider',
  'sharedConflictCountProvider': 'theo syncStatusProvider',
  'noteRejectedProvider': 'theo syncStatusProvider',
  'localStorageUsageProvider': 'theo syncStatusProvider (số đo dung lượng)',
};

final _sources = [
  for (final f in Directory('lib').listSync(recursive: true))
    if (f is File && f.path.endsWith('.dart') && !f.path.startsWith('lib/l10n')) (path: f.path, text: f.readAsStringSync()),
];

/// Đoạn từ dấu mở ngoặc đầu tiên sau [from] tới dấu đóng tương ứng.
String _block(String s, int from, String open, String close) {
  final start = s.indexOf(open, from);
  var depth = 0;
  for (var i = start; i < s.length; i++) {
    if (s[i] == open) depth++;
    if (s[i] == close && --depth == 0) return s.substring(start, i + 1);
  }
  return s.substring(start);
}

/// Tên các provider đưa ra nguồn dữ liệu cục bộ: chính DB, và mọi `Provider<...>` dựng repository Drift.
Set<String> _localSources() {
  final names = {'appDatabaseProvider', 'baseDatabaseProvider'};
  for (final f in _sources) {
    for (final m in RegExp(r'^final (\w+Provider) = Provider<', multiLine: true).allMatches(f.text)) {
      if (RegExp(r'\bDrift\w+\(').hasMatch(_block(f.text, m.end, '(', ')'))) names.add(m[1]!);
    }
  }
  return names;
}

/// (tên provider, mã dựng) của mọi provider bất đồng bộ: thân closure, hoặc cả lớp notifier.
Iterable<(String, String)> _asyncProviders() sync* {
  final decl = RegExp(r'^final (\w+Provider) = (?:AsyncNotifierProvider|FutureProvider|StreamProvider|StreamNotifierProvider)\b[^(\n]*\(', multiLine: true);
  for (final f in _sources) {
    for (final m in decl.allMatches(f.text)) {
      final args = _block(f.text, m.end - 1, '(', ')');
      final notifier = RegExp(r'^\(\s*(\w+)\.new').firstMatch(args)?[1];
      if (notifier == null) {
        yield (m[1]!, args);
      } else {
        final at = f.text.indexOf(RegExp('class $notifier\\b'));
        yield (m[1]!, at < 0 ? '' : _block(f.text, at, '{', '}'));
      }
    }
  }
}

void main() {
  test('bộ quét thấy đủ provider danh sách quen thuộc', () {
    final reading = {
      for (final (name, body) in _asyncProviders())
        if (_localSources().any((s) => body.contains(s))) name,
    };
    expect(reading, containsAll(['foldersProvider', 'tagsProvider', 'calendarProvider', 'tasksProvider', 'templatesProvider', 'trashProvider', 'notesProvider']));
  });

  test('provider dựng từ DB cục bộ phải theo dõi localWriteTickProvider', () {
    final sources = _localSources();
    final missing = <String>[], used = <String>{};
    for (final (name, body) in _asyncProviders()) {
      if (!sources.any((s) => body.contains(s)) || body.contains('localWriteTickProvider')) continue;
      _allowed.containsKey(name) ? used.add(name) : missing.add(name);
    }
    expect(missing, isEmpty);
    expect(_allowed.keys.toSet().difference(used), isEmpty, reason: 'ngoại lệ thừa');
  });

  test('nghe localWriteTickProvider chỉ để gọi SilentReload hoặc invalidateSelf', () {
    final odd = [
      for (final f in _sources)
        for (final m in RegExp(r'ref\.listen\(localWriteTickProvider,.*').allMatches(f.text))
          if (!m[0]!.contains('_reload.request()') && !m[0]!.contains('ref.invalidateSelf()')) '${f.path}: ${m[0]}',
    ];
    expect(odd, isEmpty);
  });
}
