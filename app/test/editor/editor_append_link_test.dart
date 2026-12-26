import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:flutter_test/flutter_test.dart';

import 'editor_notifier_test.dart' show existing, open;

/// Thêm liên kết [[tiêu đề]] vào cuối ghi chú từ màn Liên kết giữa ghi chú.
void main() {
  List<DocBlock> blocks(dynamic c) => c.read(editorProvider(existing)).requireValue.doc.blocks as List<DocBlock>;

  test('khối cuối là việc cần làm: tạo đoạn mới chứa liên kết và trả id khối đó', () async {
    final (c, _, n) = await open(existing);
    final id = n.appendLink('Họp kế hoạch');
    final b = blocks(c);
    expect(b, hasLength(3));
    expect((b.last.id, b.last.kind, b.last.text), (id, DocBlockKind.paragraph, '[[Họp kế hoạch]]'));
  });

  test('khối cuối là đoạn chữ có nội dung: nối thêm vào cuối đoạn, không tạo khối mới', () async {
    final (c, _, n) = await open(existing);
    n.appendLink('A');
    final id = n.appendLink('B');
    final b = blocks(c);
    expect(b, hasLength(3));
    expect((b.last.id, b.last.text), (id, '[[A]] [[B]]'));
  });

  test('đoạn cuối trống: chỉ đặt liên kết', () async {
    final (c, _, n) = await open(existing);
    n.setText('a', '');
    n.remove('b');
    n.appendLink('Retro');
    expect(blocks(c).single.text, '[[Retro]]');
  });

  test('tiêu đề rỗng hoặc người xem: không đổi gì và trả null', () async {
    final (c, _, n) = await open(existing);
    expect(n.appendLink('   '), isNull);
    expect(blocks(c), hasLength(2));
    final (c2, _, n2) = await open(existing, role: WorkspaceRole.viewer);
    expect(n2.appendLink('Retro'), isNull);
    expect(blocks(c2), hasLength(2));
  });
}
