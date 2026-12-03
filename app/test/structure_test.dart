import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Quy tắc cấu trúc (docs/APP-FLOW-AND-STRUCTURE.md): feature KHÔNG import feature khác, chỉ qua `core` hoặc `data`;
/// widget dùng ≥ 2 feature thì đưa lên `core/widgets`.
/// Danh sách `legacy` là NỢ có sẵn từ trước test này (ghi lại để không tăng thêm); xóa dòng khi gỡ được import. Không được thêm dòng mới.
const legacy = {
  'settings/settings_page.dart -> auth',
  'workspace/workspace_routes.dart -> members',
  'members/members_page.dart -> search',
  'editor/editor_page.dart -> share',
};

void main() {
  final root = Directory('lib/features');
  final files = [for (final f in root.listSync(recursive: true)) if (f is File && f.path.endsWith('.dart')) f];
  final pattern = RegExp(r'''^import\s+['"](?:\.\./)+(\w+)/''', multiLine: true);

  /// Mọi import tương đối trỏ sang thư mục feature khác (../x/...), dạng "feature/tệp -> feature khác".
  Set<String> crossImports() {
    final out = <String>{};
    for (final f in files) {
      final rel = f.path.substring('lib/features/'.length);
      final own = rel.split('/').first;
      for (final m in pattern.allMatches(f.readAsStringSync())) {
        final target = m.group(1)!;
        // `../../core/...` và `../../data/...` được phép; `../<feature>/...` là feature anh em khi số cấp đi lên đúng bằng độ sâu của tệp trong thư mục features.
        final line = m.group(0)!;
        final ups = '../'.allMatches(line).length;
        final depth = rel.split('/').length - 1; // số cấp thư mục của tệp bên dưới lib/features (editor/x.dart = 1)
        if (ups == depth && target != own && target != 'core' && target != 'data') out.add('$rel -> $target');
      }
    }
    return out;
  }

  test('feature không import feature khác (ngoài nợ cũ đã ghi)', () {
    final found = crossImports();
    final fresh = found.where((e) => !legacy.any((l) => e.startsWith(l.split(' -> ').first) && e.endsWith(' -> ${l.split(' -> ').last}'))).toList()..sort();
    expect(fresh, isEmpty, reason: 'import chéo mới: $fresh — đưa phần dùng chung lên core/widgets hoặc data/providers');
  });

  test('nợ cũ không còn tồn tại thì phải xóa khỏi danh sách (không để danh sách phình ra vô nghĩa)', () {
    final found = crossImports();
    for (final l in legacy) {
      final file = l.split(' -> ').first, target = l.split(' -> ').last;
      expect(found.any((e) => e.startsWith(file) && e.endsWith(' -> $target')), isTrue, reason: '$l đã được gỡ: xóa khỏi `legacy`');
    }
  });

  test('bộ dò thật sự bắt được import chéo (kiểm chứng trên chuỗi mẫu)', () {
    expect(pattern.hasMatch("import '../calendar/assign_task_sheet.dart';"), isTrue);
    expect(pattern.firstMatch("import '../../core/theme/tokens.dart';")!.group(1), 'core');
  });
}
