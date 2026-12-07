import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Q55: mọi khai báo công khai ở cấp tệp trong `lib/data/editing/` phải có chỗ gọi ở NƠI KHÁC trong `lib/` (không tính test và không tính chính tệp đó),
/// để không giữ mã chết "phòng khi cần". Mã chưa có chỗ dùng thì xóa.
void main() {
  final decl = RegExp(r'^(?:abstract\s+)?(?:class|enum|typedef|mixin|extension)\s+([A-Za-z]\w*)|^(?:[\w<>?,() ]+?)\s+([A-Za-z]\w*)\s*\([^;{]*\)\s*(?:=>|\{)', multiLine: true);
  final files = [for (final f in Directory('lib/data/editing').listSync()) if (f is File && f.path.endsWith('.dart')) f];
  final others = [for (final f in Directory('lib').listSync(recursive: true)) if (f is File && f.path.endsWith('.dart')) f];

  test('có tệp để kiểm', () => expect(files, isNotEmpty));

  for (final f in files) {
    final src = f.readAsStringSync();
    final names = <String>{
      for (final m in decl.allMatches(src))
        if (!(m.group(1) ?? m.group(2))!.startsWith('_') && !const {'if', 'for', 'while', 'switch', 'return', 'get'}.contains(m.group(1) ?? m.group(2))) (m.group(1) ?? m.group(2))!,
    };
    bool usedElsewhere(String n) => others.where((o) => o.path != f.path).any((o) => RegExp('\\b$n\\b').hasMatch(o.readAsStringSync()));
    for (final n in names) {
      test('${f.path}: $n có chỗ gọi ngoài tệp (không tính test)', () {
        // Kiểu chỉ xuất hiện trong chữ ký của một hàm công khai đang được dùng (ví dụ RemoteApply là kết quả của applyRemoteEdit) cũng tính là đang dùng.
        final viaSignature = names.where((o) => o != n && usedElsewhere(o)).any((o) => RegExp('^.*\\b$n\\b.*\\b$o\\s*\\(', multiLine: true).hasMatch(src));
        final used = usedElsewhere(n) || viaSignature;
        expect(used, isTrue, reason: '$n chỉ được dùng trong test hoặc không dùng: nối vào nơi dùng thật hoặc xóa');
      });
    }
  }
}
