import 'dart:math';

import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/versions/doc_diff.dart';
import 'package:flutter_test/flutter_test.dart';

DocBlock b(String id, String text, {DocBlockKind kind = DocBlockKind.paragraph, bool done = false}) => DocBlock(id: id, kind: kind, text: text, done: done);
NoteDocument doc(List<DocBlock> blocks, {String title = 'Họp'}) => NoteDocument(id: 'n1', title: title, blocks: blocks);

String ops(List<DiffSpan> s) => s.map((x) => '${switch (x.op) { DiffOp.equal => '=', DiffOp.insert => '+', DiffOp.delete => '-' }}${x.text}').join('|');
String before(List<DiffSpan> s) => s.where((x) => x.op != DiffOp.insert).map((x) => x.text).join();
String after(List<DiffSpan> s) => s.where((x) => x.op != DiffOp.delete).map((x) => x.text).join();

void main() {
  group('textDiff: khác biệt theo từ', () {
    test('giống hệt: một đoạn "equal"; rỗng: không có đoạn nào', () {
      expect(ops(textDiff('Ra bản beta', 'Ra bản beta')), '=Ra bản beta');
      expect(textDiff('', ''), isEmpty);
    });

    test('chèn, xóa, thay một từ', () {
      expect(ops(textDiff('ra bản beta', 'ra bản beta mới')), '=ra bản beta| mới'.replaceFirst('| mới', '|+ mới'));
      expect(ops(textDiff('ra bản beta mới', 'ra bản beta')), '=ra bản beta|- mới');
      expect(ops(textDiff('hạn 10/12 nhé', 'hạn 15/12 nhé')), contains('-10'));
      expect(ops(textDiff('hạn 10/12 nhé', 'hạn 15/12 nhé')), contains('+15'));
    });

    test('một bên rỗng: toàn bộ là chèn hoặc xóa', () {
      expect(ops(textDiff('', 'mới')), '+mới');
      expect(ops(textDiff('cũ', '')), '-cũ');
    });

    test('tiếng Việt có dấu: dấu là một phần của từ ("bản" khác "ban")', () {
      final d = textDiff('bản beta', 'ban beta');
      expect(ops(d), contains('-bản'));
      expect(ops(d), contains('+ban'));
    });

    test('tiếng Nhật không có khoảng trắng: so từng ký tự; emoji (cặp thay thế) không bị cắt đôi', () {
      final jp = textDiff('田中さんに依頼', '田中さんへ依頼');
      expect(ops(jp), contains('-に'));
      expect(ops(jp), contains('+へ'));
      final em = textDiff('xong 🎯 rồi', 'xong 🚀 rồi');
      expect(ops(em), contains('-🎯'));
      expect(ops(em), contains('+🚀'));
    });

    test('bất biến: nối "equal"+"delete" ra bản cũ, "equal"+"insert" ra bản mới (400 cặp ngẫu nhiên, seed cố định)', () {
      final rng = Random(3);
      const words = ['ra', 'bản', 'beta', '10/12', '田中', 'さん', '🎯', 'họp', 'việc', ' ', '  ', '\n', ',', '.'];
      String gen() => List.generate(rng.nextInt(12), (_) => words[rng.nextInt(words.length)]).join();
      for (var i = 0; i < 400; i++) {
        final a = gen(), z = gen();
        final d = textDiff(a, z);
        expect(before(d), a, reason: '"$a" → "$z"');
        expect(after(d), z, reason: '"$a" → "$z"');
      }
    });

    test('các đoạn liền nhau cùng loại được gộp (không có hai "equal" liên tiếp)', () {
      final d = textDiff('a b c d e', 'a b X d e');
      for (var i = 1; i < d.length; i++) {
        expect(d[i].op == d[i - 1].op && d[i].op == DiffOp.equal, isFalse);
      }
    });

    test('văn bản rất dài khác hẳn nhau: không tốn bộ nhớ/thời gian (quay về "xóa hết rồi chèn hết") và vẫn đúng bất biến', () {
      final a = List.generate(6000, (i) => 'từ$i').join(' '), z = List.generate(6000, (i) => 'khác$i').join(' ');
      final sw = Stopwatch()..start();
      final d = textDiff(a, z);
      expect(sw.elapsedMilliseconds, lessThan(2000));
      expect(before(d), a);
      expect(after(d), z);
    });

    test('văn bản dài chỉ khác một từ ở giữa: vẫn ra khác biệt nhỏ (cắt phần đầu/cuối giống nhau trước)', () {
      final words = List.generate(6000, (i) => 'w$i');
      final a = words.join(' '), z = [...words.sublist(0, 3000), 'MOI', ...words.sublist(3001)].join(' ');
      final d = textDiff(a, z);
      expect(d.where((x) => x.op == DiffOp.delete).map((x) => x.text).join(), 'w3000');
      expect(d.where((x) => x.op == DiffOp.insert).map((x) => x.text).join(), 'MOI');
    });
  });

  group('diffDocuments: khác biệt theo khối', () {
    test('hai bản giống nhau: rỗng, không có khối thay đổi', () {
      final d = diffDocuments(doc([b('a', 'x'), b('b', 'y')]), doc([b('a', 'x'), b('b', 'y')]));
      expect(d.isEmpty, isTrue);
      expect((d.added, d.removed, d.changed), (0, 0, 0));
      expect(d.blocks.every((x) => x.change == BlockChange.unchanged), isTrue);
    });

    test('thêm, xóa, sửa khối: đếm đúng và gắn đúng id', () {
      final d = diffDocuments(doc([b('a', 'giữ'), b('b', 'sẽ xóa'), b('c', 'ra bản beta trước 10/12')]), doc([b('a', 'giữ'), b('c', 'ra bản beta trước 15/12'), b('d', 'mới')]));
      expect((d.added, d.removed, d.changed), (1, 1, 1));
      final byId = {for (final x in d.blocks) x.blockId: x};
      expect(byId['b']!.change, BlockChange.removed);
      expect(byId['d']!.change, BlockChange.added);
      expect(byId['c']!.change, BlockChange.changed);
      expect(ops(byId['c']!.spans), contains('-10'));
      expect(ops(byId['c']!.spans), contains('+15'));
      expect(byId['a']!.change, BlockChange.unchanged);
    });

    test('khối bị xóa nằm ngay sau khối đứng trước nó ở bản cũ; thứ tự còn lại theo bản mới', () {
      final d = diffDocuments(doc([b('a', '1'), b('b', '2'), b('c', '3')]), doc([b('a', '1'), b('c', '3')]));
      expect(d.blocks.map((x) => x.blockId), ['a', 'b', 'c']);
      expect(d.blocks[1].change, BlockChange.removed);
    });

    test('khối bị xóa đứng đầu bản cũ nằm đầu danh sách', () {
      final d = diffDocuments(doc([b('a', '1'), b('b', '2')]), doc([b('b', '2')]));
      expect(d.blocks.map((x) => x.blockId), ['a', 'b']);
    });

    test('đổi loại khối hoặc trạng thái xong cũng là thay đổi, kèm cờ riêng', () {
      final d = diffDocuments(doc([b('a', 'việc', kind: DocBlockKind.task)]), doc([b('a', 'việc', kind: DocBlockKind.task, done: true)]));
      expect(d.changed, 1);
      expect((d.blocks.single.doneChanged, d.blocks.single.kindChanged), (true, false));
      final k = diffDocuments(doc([b('a', 'x')]), doc([b('a', 'x', kind: DocBlockKind.heading)]));
      expect((k.blocks.single.kindChanged, k.blocks.single.doneChanged), (true, false));
    });

    test('đổi tiêu đề: có khác biệt theo từ của tiêu đề; cùng tiêu đề thì không', () {
      final d = diffDocuments(doc([], title: 'Họp kế hoạch'), doc([], title: 'Họp kế hoạch quý 4'));
      expect(d.titleChanged, isTrue);
      expect(ops(d.titleSpans), contains('+ quý 4'));
      expect(d.isEmpty, isFalse);
      expect(diffDocuments(doc([], title: 'A'), doc([], title: 'A')).titleChanged, isFalse);
    });

    test('đổi thứ tự khối: báo "reordered" (nội dung từng khối không đổi)', () {
      final d = diffDocuments(doc([b('a', '1'), b('b', '2')]), doc([b('b', '2'), b('a', '1')]));
      expect(d.reordered, isTrue);
      expect((d.added, d.removed, d.changed), (0, 0, 0));
      expect(d.isEmpty, isFalse, reason: 'đổi thứ tự vẫn là thay đổi');
    });

    test('ghi chú rỗng ở một hoặc hai bên', () {
      expect(diffDocuments(doc([]), doc([b('a', 'x')])).added, 1);
      expect(diffDocuments(doc([b('a', 'x')]), doc([])).removed, 1);
      expect(diffDocuments(doc([]), doc([])).isEmpty, isTrue);
    });

    test('hiệu năng: 3000 khối, một nửa bị sửa, dưới 2 giây', () {
      final a = doc([for (var i = 0; i < 3000; i++) b('b$i', 'nội dung số $i của khối')]);
      final z = doc([for (var i = 0; i < 3000; i++) b('b$i', i.isEven ? 'nội dung số $i của khối' : 'nội dung mới số $i của khối')]);
      final sw = Stopwatch()..start();
      final d = diffDocuments(a, z);
      expect(sw.elapsedMilliseconds, lessThan(2000));
      expect(d.changed, 1500);
    });
  });
}
