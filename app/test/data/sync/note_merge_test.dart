import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/sync/note_merge.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:flutter_test/flutter_test.dart';

DocBlock b(String id, String text, {DocBlockKind kind = DocBlockKind.paragraph, bool done = false}) => DocBlock(id: id, kind: kind, text: text, done: done);
NoteDocument doc(List<DocBlock> blocks, {String title = 'Họp', String folder = '', int revision = 1}) => NoteDocument(id: 'n1', title: title, folderId: folder, blocks: blocks, revision: revision);
List<String> texts(NoteDocument d) => [for (final x in d.blocks) x.text];

void main() {
  group('documentFromPayload', () {
    test('khứ hồi với documentPayload: giữ tiêu đề, thư mục, khối, thứ tự, trạng thái xong', () {
      final d = doc([b('a', 'Mục tiêu', kind: DocBlockKind.heading), b('b', 'Việc', kind: DocBlockKind.task, done: true), b('c', '田中さん')], title: 'Họp 🎯', folder: 'f1');
      final back = documentFromPayload(documentPayload(d), revision: 7);
      expect((back.id, back.title, back.folderId, back.revision), ('n1', 'Họp 🎯', 'f1', 7));
      expect([for (final x in back.blocks) (x.id, x.kind, x.text, x.done)], [for (final x in d.blocks) (x.id, x.kind, x.text, x.done)]);
    });

    test('dữ liệu thiếu hoặc sai kiểu: không sập, dùng giá trị mặc định an toàn', () {
      final d = documentFromPayload({'id': 'x', 'blocks': [{'id': 'a', 'kind': 'la-hoac', 'text': 5}, 'rác', {'text': 'thiếu id'}]}, revision: 0);
      expect(d.title, '');
      expect(d.folderId, '');
      expect(d.blocks.first.kind, DocBlockKind.paragraph);
      expect(d.blocks.first.text, '');
      expect(d.blocks.length, 1, reason: 'bỏ qua khối không hợp lệ (không phải bản đồ hoặc thiếu id)');
      expect(documentFromPayload(const {}, revision: 0).blocks, isEmpty);
    });
  });

  group('mergeDocuments: phát hiện chỗ trùng', () {
    test('hai bản giống hệt: không xung đột, giữ nguyên', () {
      final r = mergeDocuments(doc([b('a', 'x'), b('b', 'y')]), doc([b('a', 'x'), b('b', 'y')]));
      expect(r.conflictCount, 0);
      expect(texts(applyMerge(r, const {})), ['x', 'y']);
    });

    test('mỗi bên thêm khối riêng: tự gộp cả hai, không xung đột', () {
      final mine = doc([b('a', 'x'), b('m', 'chỉ của tôi')]);
      final theirs = doc([b('a', 'x'), b('t', 'chỉ của họ')]);
      final r = mergeDocuments(mine, theirs);
      expect(r.conflictCount, 0);
      expect(texts(applyMerge(r, const {})).toSet(), {'x', 'chỉ của tôi', 'chỉ của họ'});
      expect(r.autoMerged, 2);
    });

    test('cùng một khối sửa khác nhau: là một chỗ trùng, kèm hai bản', () {
      final r = mergeDocuments(doc([b('a', 'bản của tôi')]), doc([b('a', 'bản của họ')]));
      expect(r.conflictCount, 1);
      final c = r.segments.whereType<ConflictBlock>().single;
      expect((c.blockId, c.mine.text, c.theirs.text), ('a', 'bản của tôi', 'bản của họ'));
    });

    test('cùng chữ nhưng khác trạng thái xong hoặc loại khối cũng là chỗ trùng', () {
      expect(mergeDocuments(doc([b('a', 'x', kind: DocBlockKind.task, done: true)]), doc([b('a', 'x', kind: DocBlockKind.task)])).conflictCount, 1);
      expect(mergeDocuments(doc([b('a', 'x', kind: DocBlockKind.heading)]), doc([b('a', 'x')])).conflictCount, 1);
    });

    test('tiêu đề khác nhau là một chỗ trùng riêng; giống nhau thì không', () {
      expect(mergeDocuments(doc([], title: 'A'), doc([], title: 'B')).conflictCount, 1);
      expect(mergeDocuments(doc([], title: 'A'), doc([], title: 'A')).conflictCount, 0);
      expect(mergeDocuments(doc([], title: 'A'), doc([], title: 'B')).titleConflict, isTrue);
    });

    test('nhiều chỗ trùng đếm đúng, kể cả tiêu đề', () {
      final r = mergeDocuments(doc([b('a', '1'), b('b', '2'), b('c', 'giống')], title: 'A'), doc([b('a', '1x'), b('b', '2x'), b('c', 'giống')], title: 'B'));
      expect(r.conflictCount, 3);
    });
  });

  group('applyMerge: áp dụng lựa chọn', () {
    final r = mergeDocuments(doc([b('a', 'mine-A'), b('s', 'chung'), b('c', 'mine-C')]), doc([b('a', 'theirs-A'), b('s', 'chung'), b('c', 'theirs-C')]));

    test('mặc định (không chọn) là giữ cả hai: không mất chữ nào', () {
      final out = texts(applyMerge(r, const {}));
      expect(out, containsAll(['mine-A', 'theirs-A', 'chung', 'mine-C', 'theirs-C']));
      expect(out.length, 5);
    });

    test('chọn của tôi / của họ cho từng chỗ', () {
      expect(texts(applyMerge(r, const {'a': MergeChoice.mine, 'c': MergeChoice.theirs})), ['mine-A', 'chung', 'theirs-C']);
      expect(texts(applyMerge(r, const {'a': MergeChoice.theirs, 'c': MergeChoice.mine})), ['theirs-A', 'chung', 'mine-C']);
    });

    test('giữ cả hai: hai khối liền nhau (của tôi trước, của họ sau), id không trùng', () {
      final d = applyMerge(r, const {'a': MergeChoice.both});
      expect(texts(d).take(2), ['mine-A', 'theirs-A']);
      expect({for (final x in d.blocks) x.id}.length, d.blocks.length, reason: 'id khối phải duy nhất');
    });

    test('giữ cả hai khi chỉ khác trạng thái xong: một khối, xong nếu một trong hai đã xong', () {
      final rr = mergeDocuments(doc([b('a', 'x', kind: DocBlockKind.task, done: true)]), doc([b('a', 'x', kind: DocBlockKind.task)]));
      final d = applyMerge(rr, const {});
      expect(d.blocks.length, 1);
      expect(d.blocks.single.done, isTrue);
      final rr2 = mergeDocuments(doc([b('a', 'x', kind: DocBlockKind.task)]), doc([b('a', 'x', kind: DocBlockKind.task, done: true)]));
      expect(applyMerge(rr2, const {}).blocks.single.done, isTrue);
    });

    test('lựa chọn cho id không tồn tại bị bỏ qua', () {
      expect(texts(applyMerge(r, const {'khong-co': MergeChoice.mine})).length, 5);
    });

    test('tiêu đề: của tôi / của họ / giữ cả hai (ghép bằng " / ")', () {
      final t = mergeDocuments(doc([], title: 'Của tôi'), doc([], title: 'Của họ'));
      expect(applyMerge(t, const {}, title: MergeChoice.mine).title, 'Của tôi');
      expect(applyMerge(t, const {}, title: MergeChoice.theirs).title, 'Của họ');
      expect(applyMerge(t, const {}).title, 'Của tôi / Của họ');
    });

    test('bản gộp mang id và thư mục của bản máy chủ, revision của bản máy chủ (để lưu tiếp không xung đột)', () {
      final m = mergeDocuments(doc([b('a', 'x')], folder: 'f-mine', revision: 3), doc([b('a', 'x')], folder: 'f-theirs', revision: 9));
      final d = applyMerge(m, const {});
      expect((d.id, d.folderId, d.revision), ('n1', 'f-theirs', 9));
    });
  });

  group('thứ tự khối', () {
    test('khối chỉ có ở bản của tôi được chèn ngay sau khối đứng trước nó trong bản của tôi', () {
      final r = mergeDocuments(doc([b('a', 'A'), b('m', 'M'), b('b', 'B')]), doc([b('a', 'A'), b('b', 'B'), b('t', 'T')]));
      expect(texts(applyMerge(r, const {})), ['A', 'M', 'B', 'T']);
    });

    test('khối chỉ có ở bản của tôi và đứng đầu: lên đầu', () {
      final r = mergeDocuments(doc([b('m', 'M'), b('a', 'A')]), doc([b('a', 'A')]));
      expect(texts(applyMerge(r, const {})), ['M', 'A']);
    });

    test('mỗi bên thêm cùng chỗ: không mất khối nào, kết quả ổn định (gọi hai lần giống nhau)', () {
      final mine = doc([b('a', 'A'), b('m1', 'M1'), b('m2', 'M2')]);
      final theirs = doc([b('a', 'A'), b('t1', 'T1')]);
      final x = texts(applyMerge(mergeDocuments(mine, theirs), const {}));
      final y = texts(applyMerge(mergeDocuments(mine, theirs), const {}));
      expect(x, y);
      expect(x.toSet(), {'A', 'M1', 'M2', 'T1'});
      expect(x.indexOf('M1') < x.indexOf('M2'), isTrue, reason: 'giữ thứ tự tương đối trong cùng một bên');
    });

    test('ghi chú rỗng ở một hoặc hai bên', () {
      expect(texts(applyMerge(mergeDocuments(doc([]), doc([b('a', 'x')])), const {})), ['x']);
      expect(texts(applyMerge(mergeDocuments(doc([b('a', 'x')]), doc([])), const {})), ['x']);
      expect(applyMerge(mergeDocuments(doc([]), doc([])), const {}).blocks, isEmpty);
    });
  });

  test('hiệu năng: 2000 khối mỗi bên, một nửa khác nhau, hoàn tất dưới 2 giây', () {
    final mine = doc([for (var i = 0; i < 2000; i++) b('b$i', i.isEven ? 'giống $i' : 'mine $i')]);
    final theirs = doc([for (var i = 0; i < 2000; i++) b('b$i', i.isEven ? 'giống $i' : 'theirs $i')]);
    final sw = Stopwatch()..start();
    final r = mergeDocuments(mine, theirs);
    final out = applyMerge(r, const {});
    expect(sw.elapsedMilliseconds, lessThan(2000));
    expect(r.conflictCount, 1000);
    expect(out.blocks.length, 3000);
  });
}
