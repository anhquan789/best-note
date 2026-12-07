import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/note_merge.dart';
import 'package:best_note/data/sync/three_way_merge.dart';
import 'package:flutter_test/flutter_test.dart';

DocBlock p(String id, String text) => DocBlock(id: id, kind: DocBlockKind.paragraph, text: text);
NoteDocument doc(List<DocBlock> b, {String title = 'Họp quý 4'}) => NoteDocument(id: 'n1', title: title, blocks: b, revision: 1);

String text(NoteDocument d) => d.blocks.map((b) => b.text).join('|');

/// SCR-EDIT-OFFLINE: sửa ngoại tuyến rồi gộp theo khối, không mất chữ của bên nào.
void main() {
  final base = doc([p('a', 'Mục tiêu'), p('b', 'Ngày beta: 15/12'), p('c', 'Việc cần làm')]);

  test('hai bên sửa HAI KHỐI KHÁC NHAU: gộp tự động, không xung đột, không mất chữ', () {
    final mine = doc([p('a', 'Mục tiêu quý 4'), p('b', 'Ngày beta: 15/12'), p('c', 'Việc cần làm')]);
    final theirs = doc([p('a', 'Mục tiêu'), p('b', 'Ngày beta: 15/12'), p('c', 'Việc cần làm và gửi báo giá')]);
    final r = mergeThreeWay(base, mine, theirs);
    expect(r.conflictCount, 0);
    final merged = applyMerge(r, const {});
    expect(text(merged), 'Mục tiêu quý 4|Ngày beta: 15/12|Việc cần làm và gửi báo giá');
  });

  test('cùng một khối bị sửa khác nhau: xung đột, cho chọn giữ bản nào', () {
    final mine = doc([p('a', 'Mục tiêu'), p('b', 'Ngày beta: 10/12'), p('c', 'Việc cần làm')]);
    final theirs = doc([p('a', 'Mục tiêu'), p('b', 'Ngày beta: 20/12'), p('c', 'Việc cần làm')]);
    final r = mergeThreeWay(base, mine, theirs);
    expect(r.conflictCount, 1);
    expect(r.segments.whereType<ConflictBlock>().single.blockId, 'b');
    expect(text(applyMerge(r, const {'b': MergeChoice.mine})), 'Mục tiêu|Ngày beta: 10/12|Việc cần làm');
    expect(text(applyMerge(r, const {'b': MergeChoice.theirs})), 'Mục tiêu|Ngày beta: 20/12|Việc cần làm');
    final both = applyMerge(r, const {'b': MergeChoice.both});
    expect(text(both), contains('10/12'));
    expect(text(both), contains('20/12'), reason: 'giữ cả hai thì không mất chữ nào');
  });

  test('cùng sửa giống hệt nhau: không xung đột', () {
    final same = doc([p('a', 'Mục tiêu'), p('b', 'Ngày beta: 18/12'), p('c', 'Việc cần làm')]);
    expect(mergeThreeWay(base, same, same).conflictCount, 0);
  });

  test('chỉ một bên sửa một khối: lấy bản đã sửa (không tính là xung đột)', () {
    final theirs = doc([p('a', 'Mục tiêu'), p('b', 'Ngày beta: 20/12'), p('c', 'Việc cần làm')]);
    final r = mergeThreeWay(base, base, theirs);
    expect(r.conflictCount, 0);
    expect(text(applyMerge(r, const {})), 'Mục tiêu|Ngày beta: 20/12|Việc cần làm');
  });

  test('một bên xóa khối mà bên kia không đụng tới: khối bị xóa; bên kia có sửa: GIỮ lại (không mất chữ)', () {
    final mineDeletes = doc([p('a', 'Mục tiêu'), p('c', 'Việc cần làm')]);
    final theirsUntouched = base;
    expect(text(applyMerge(mergeThreeWay(base, mineDeletes, theirsUntouched), const {})), 'Mục tiêu|Việc cần làm');
    final theirsEdits = doc([p('a', 'Mục tiêu'), p('b', 'Ngày beta: 20/12'), p('c', 'Việc cần làm')]);
    expect(text(applyMerge(mergeThreeWay(base, mineDeletes, theirsEdits), const {})), contains('20/12'));
  });

  test('cả hai thêm khối mới ở chỗ khác nhau: giữ cả hai', () {
    final mine = doc([...base.blocks, p('m1', 'Của tôi')]);
    final theirs = doc([p('t1', 'Của Linh'), ...base.blocks]);
    final t = text(applyMerge(mergeThreeWay(base, mine, theirs), const {}));
    expect(t, contains('Của tôi'));
    expect(t, contains('Của Linh'));
  });

  test('tiêu đề: chỉ một bên đổi thì không xung đột; cả hai đổi khác nhau thì xung đột', () {
    final mineT = doc(base.blocks, title: 'Họp quý 4 (bản của tôi)');
    final r1 = mergeThreeWay(base, mineT, base);
    expect(r1.titleConflict, isFalse);
    expect(applyMerge(r1, const {}).title, 'Họp quý 4 (bản của tôi)');
    final theirsT = doc(base.blocks, title: 'Họp quý 4 — Linh');
    final r2 = mergeThreeWay(base, mineT, theirsT);
    expect(r2.titleConflict, isTrue);
  });

  test('chỉ trạng thái xong của việc đổi ở một bên được giữ', () {
    final b = doc([const DocBlock(id: 'k', kind: DocBlockKind.task, text: 'Gửi báo giá')]);
    final theirs = doc([const DocBlock(id: 'k', kind: DocBlockKind.task, text: 'Gửi báo giá', done: true)]);
    final r = mergeThreeWay(b, b, theirs);
    expect(r.conflictCount, 0);
    expect(applyMerge(r, const {}).blocks.single.done, isTrue);
  });
}
