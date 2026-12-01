import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

import 'db_helper.dart';

void main() {
  test('copyWith đổi đúng trường được yêu cầu và giữ phần còn lại', () {
    final n = note('n1', tagIds: ['t1'], pinned: true, colorIndex: 4);
    final c = n.copyWith(pinned: false, colorIndex: 1, updatedAt: t0.add(const Duration(hours: 1)), tagIds: ['t2'], doc: n.doc.copyWith(title: 'Mới'));
    expect((c.pinned, c.colorIndex, c.doc.title, c.authorId, c.id), (false, 1, 'Mới', 'u1', 'n1'));
    expect(c.tagIds, ['t2']);
    expect(c.updatedAt, t0.add(const Duration(hours: 1)));
    expect(n.pinned, isTrue, reason: 'bản gốc không đổi');
  });

  test('xóa mềm: copyWith(deletedAt, deletedBy) rồi clearDeleted đưa về còn hoạt động', () {
    final n = note('n1');
    expect(n.isTrashed, isFalse);
    final t = n.copyWith(deletedAt: t0, deletedBy: 'u2');
    expect((t.isTrashed, t.deletedAt, t.deletedBy), (true, t0, 'u2'));
    final r = t.copyWith(clearDeleted: true);
    expect((r.isTrashed, r.deletedAt, r.deletedBy), (false, null, ''));
  });

  test('NoteDocument không khối: danh sách khối rỗng', () {
    expect(note('n1', blocks: const <DocBlock>[]).doc.blocks, isEmpty);
  });
}
