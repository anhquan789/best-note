import 'package:best_note/data/providers/editor_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import '../editor/editor_notifier_test.dart' show Repo, existing, open, wait;

/// SCR-EDIT-IME: lúc đang soạn dấu/âm, bộ soạn thảo không lưu tự động (không chen vào vùng soạn).
void main() {
  test('đang soạn: chữ vào ngay nhưng chưa lưu; soạn xong thì lưu theo nhịp thường', () async {
    final (c, repo, n) = await open(existing);
    n.setText('a', 'tiế', composing: true);
    expect(c.read(editorProvider(existing)).requireValue.doc.blocks.first.text, 'tiế');
    await wait(autosaveDelay.inMilliseconds + 300);
    expect(repo.saved, isEmpty, reason: 'đang soạn thì chưa lưu');
    n.setText('a', 'tiếng');
    await wait(autosaveDelay.inMilliseconds + 300);
    expect(repo.saved.single.blocks.first.text, 'tiếng');
  });

  test('soạn dở quá lâu (bộ gõ không báo kết thúc): vẫn lưu sau ngưỡng an toàn, không mất chữ', () async {
    final (c, repo, n) = await open(existing);
    n.setText('a', 'にほん', composing: true);
    await wait(composeMaxDefer.inMilliseconds + 400);
    expect(repo.saved, isNotEmpty);
    expect(repo.saved.last.blocks.first.text, 'にほん');
    expect(c.read(editorProvider(existing)).requireValue.doc.blocks.first.text, 'にほん');
  });

  test('ngưỡng an toàn dài hơn nhịp lưu thường', () => expect(composeMaxDefer, greaterThan(autosaveDelay)));
}
