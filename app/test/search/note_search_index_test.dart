import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/search/note_search_index.dart';
import 'package:flutter_test/flutter_test.dart';

DocBlock b(String id, String text, {DocBlockKind kind = DocBlockKind.paragraph}) => DocBlock(id: id, kind: kind, text: text);

NoteRecord rec(String id, String title, List<String> body, {bool pinned = false, DateTime? at, String folder = '', List<String> tags = const [], DateTime? deletedAt}) => NoteRecord(
      doc: NoteDocument(id: id, title: title, folderId: folder, blocks: [for (var i = 0; i < body.length; i++) b('$id-$i', body[i])]),
      updatedAt: at ?? DateTime.utc(2026, 11, 1),
      pinned: pinned,
      tagIds: tags,
      deletedAt: deletedAt,
    );

List<String> ids(List<NoteHit> h) => [for (final x in h) x.note.id];

void main() {
  group('tìm trong TOÀN BỘ nội dung', () {
    test('thấy chữ nằm sâu ở khối thứ 10 (không chỉ tiêu đề/xem trước)', () {
      final idx = NoteSearchIndex.build([rec('n1', 'Họp', [for (var i = 0; i < 9; i++) 'dòng $i', 'chốt ngân sách quý 4'])]);
      expect(ids(idx.search('ngân sách')), ['n1']);
    });

    test('chỉ mục rỗng và truy vấn không khớp: không có kết quả', () {
      expect(NoteSearchIndex.build(const []).search('x'), isEmpty);
      expect(NoteSearchIndex.build([rec('n1', 'Họp', ['abc'])]).search('khong-co-tu-nay'), isEmpty);
    });

    test('ký tự đặc biệt của biểu thức chính quy trong truy vấn được hiểu nghĩa đen', () {
      final idx = NoteSearchIndex.build([rec('n1', 'a(b) [c] *d* +e?', ['x.y'])]);
      expect(ids(idx.search('(b)')), ['n1']);
      expect(ids(idx.search('[c]')), ['n1']);
      expect(ids(idx.search('*d*')), ['n1']);
      expect(ids(idx.search('x.y')), ['n1']);
      expect(idx.search('.*'), isEmpty);
    });
  });

  group('tiếng Việt, tiếng Nhật, emoji', () {
    final idx = NoteSearchIndex.build([
      rec('n1', 'Họp kế hoạch quý 4', ['Đồng bộ ngoại tuyến cho khách']),
      rec('n2', '顧客インタビューまとめ', ['田中さんに日本語UIの確認を依頼 🎯']),
    ]);

    test('gõ không dấu vẫn tìm ra bản có dấu (kể cả đ → d) và báo "đã bỏ dấu"; gõ có dấu cũng khớp', () {
      expect(ids(idx.search('ke hoach')), ['n1']);
      expect(idx.search('ke hoach').single.foldedMatch, isTrue);
      expect(ids(idx.search('dong bo')), ['n1']);
      expect(ids(idx.search('đồng bộ')), ['n1']);
      expect(idx.search('đồng bộ').single.foldedMatch, isFalse);
      expect(ids(idx.search('HOP')), ['n1']);
    });

    test('tiếng Nhật: tìm một phần của chuỗi không có khoảng trắng', () {
      expect(ids(idx.search('田中')), ['n2']);
      expect(ids(idx.search('依頼')), ['n2']);
      expect(ids(idx.search('インタビュー')), ['n2']);
      expect(idx.search('山田'), isEmpty);
    });

    test('emoji và toàn chiều → bán chiều (ＵＩ tìm ra UI)', () {
      expect(ids(idx.search('🎯')), ['n2']);
      expect(ids(idx.search('ＵＩ')), ['n2']);
    });
  });

  group('nhiều từ khóa và xếp hạng', () {
    test('mọi từ khóa phải khớp (ở tiêu đề, nội dung hoặc thẻ); thiếu một từ thì loại', () {
      final idx = NoteSearchIndex.build([rec('n1', 'Beta', ['hạn 15/12']), rec('n2', 'Beta', ['hạn 10/12']), rec('n3', 'Khác', ['15/12'])]);
      expect(ids(idx.search('beta 15/12')), ['n1']);
      expect(ids(idx.search('15/12 beta')), ['n1']);
    });

    test('tiêu đề điểm cao hơn nội dung; nhiều lần xuất hiện điểm cao hơn; thẻ cộng điểm', () {
      final idx = NoteSearchIndex.build([
        rec('body', 'Khác', ['có chữ beta ở đây']),
        rec('title', 'Beta', ['không có']),
        rec('many', 'Khác', ['beta beta beta']),
      ]);
      expect(ids(idx.search('beta')).first, 'title');
      expect(ids(idx.search('beta')).indexOf('many') < ids(idx.search('beta')).indexOf('body'), isTrue);
      final withTag = NoteSearchIndex.build([rec('a', 'Khác', ['beta']), rec('b', 'Khác', ['beta'], tags: ['t1'])], tagNames: const {'t1': 'beta-retro'});
      expect(ids(withTag.search('beta')).first, 'b');
    });

    test('tiêu đề BẮT ĐẦU bằng từ khóa xếp trên tiêu đề chỉ chứa từ khóa', () {
      final idx = NoteSearchIndex.build([rec('mid', 'Họp beta lần 2', ['x']), rec('start', 'Beta lần 1', ['x'])]);
      expect(ids(idx.search('beta')), ['start', 'mid']);
    });

    test('cùng điểm thì giữ thứ tự gốc (ghim, mới sửa trước, id), ổn định qua các lần gọi', () {
      final idx = NoteSearchIndex.build([
        rec('c', 'Họp', ['x'], at: DateTime.utc(2026, 11, 3)),
        rec('a', 'Họp', ['x'], at: DateTime.utc(2026, 11, 3)),
        rec('b', 'Họp', ['x'], at: DateTime.utc(2026, 11, 5)),
        rec('p', 'Họp', ['x'], at: DateTime.utc(2026, 10, 1), pinned: true),
      ]);
      expect(ids(idx.search('họp')), ['p', 'b', 'a', 'c']);
      expect(ids(idx.search('họp')), ids(idx.search('họp')));
    });

    test('rất nhiều kết quả cùng điểm (200): vẫn giữ đúng thứ tự gốc (List.sort của Dart không đảm bảo ổn định nên phải tự giữ)', () {
      final notes = [for (var i = 0; i < 200; i++) rec('n${i.toString().padLeft(3, '0')}', 'Họp', ['x'], at: DateTime.utc(2026, 1, 1).add(Duration(hours: i)))];
      final got = ids(NoteSearchIndex.build(notes).search('họp'));
      expect(got, [for (var i = 199; i >= 0; i--) 'n${i.toString().padLeft(3, '0')}']);
    });

    test('giới hạn số kết quả', () {
      final idx = NoteSearchIndex.build([for (var i = 0; i < 20; i++) rec('n$i', 'Họp $i', ['x'])]);
      expect(idx.search('họp', limit: 5).length, 5);
    });
  });

  group('truy vấn rỗng, bộ lọc, thùng rác', () {
    final all = [
      rec('n1', 'A', ['x'], folder: 'f1', tags: ['t1'], at: DateTime.utc(2026, 11, 2)),
      rec('n2', 'B', ['x'], folder: 'f2', tags: ['t2'], at: DateTime.utc(2026, 11, 3)),
      rec('n3', 'C', ['x'], folder: 'f1', at: DateTime.utc(2026, 11, 4), pinned: true),
      rec('n4', 'D', ['x'], deletedAt: DateTime.utc(2026, 11, 10)),
    ];

    test('truy vấn rỗng hoặc chỉ khoảng trắng: trả toàn bộ ghi chú còn hoạt động theo thứ tự gốc (ghim trước, mới sửa trước)', () {
      final idx = NoteSearchIndex.build(all);
      expect(ids(idx.search('')), ['n3', 'n2', 'n1']);
      expect(ids(idx.search('   ')), ['n3', 'n2', 'n1']);
    });

    test('lọc theo thư mục và thẻ (kết hợp được)', () {
      final idx = NoteSearchIndex.build(all);
      expect(ids(idx.search('', folderId: 'f1')), ['n3', 'n1']);
      expect(ids(idx.search('', tagId: 't2')), ['n2']);
      expect(ids(idx.search('', folderId: 'f1', tagId: 't1')), ['n1']);
      expect(idx.search('', folderId: 'khong-co'), isEmpty);
    });

    test('ghi chú trong thùng rác bị loại, trừ khi bật includeTrashed', () {
      final idx = NoteSearchIndex.build(all);
      expect(ids(idx.search('D')), isEmpty);
      expect(ids(idx.search('D', includeTrashed: true)), ['n4']);
    });
  });

  group('cập nhật từng phần (không dựng lại): thêm, sửa, xóa, khôi phục', () {
    test('sửa nội dung: chữ cũ không còn tìm thấy, chữ mới tìm thấy; chỉ mục cũ KHÔNG bị đổi (bất biến)', () {
      final v1 = NoteSearchIndex.build([rec('n1', 'Họp', ['ngân sách'])]);
      final v2 = v1.withNote(rec('n1', 'Họp', ['lịch trình']));
      expect(ids(v2.search('ngân sách')), isEmpty);
      expect(ids(v2.search('lịch trình')), ['n1']);
      expect(ids(v1.search('ngân sách')), ['n1']);
      expect(v2.length, 1);
    });

    test('thêm ghi chú mới và xóa hẳn một ghi chú', () {
      final v1 = NoteSearchIndex.build([rec('n1', 'A', ['x'])]);
      final v2 = v1.withNote(rec('n2', 'B', ['y']));
      expect(v2.length, 2);
      expect(ids(v2.search('y')), ['n2']);
      final v3 = v2.withoutNote('n1');
      expect(ids(v3.search('x')), isEmpty);
      expect(v3.length, 1);
      expect(v3.withoutNote('khong-co').length, 1);
    });

    test('vào thùng rác thì biến mất khỏi kết quả; khôi phục thì xuất hiện lại', () {
      final live = rec('n1', 'Họp beta', ['x']);
      final idx = NoteSearchIndex.build([live]);
      final trashed = idx.withNote(rec('n1', 'Họp beta', ['x'], deletedAt: DateTime.utc(2026, 11, 10)));
      expect(ids(trashed.search('beta')), isEmpty);
      final restored = trashed.withNote(live);
      expect(ids(restored.search('beta')), ['n1']);
    });

    test('kết quả sau chuỗi cập nhật giống hệt dựng lại từ đầu', () {
      final notes = [for (var i = 0; i < 30; i++) rec('n$i', 'Ghi chú $i', ['nội dung $i'], at: DateTime.utc(2026, 11, 1 + i % 20))];
      var idx = NoteSearchIndex.build(notes.take(10));
      for (final n in notes.skip(10)) {
        idx = idx.withNote(n);
      }
      idx = idx.withoutNote('n3').withoutNote('n20');
      final fresh = NoteSearchIndex.build(notes.where((n) => n.id != 'n3' && n.id != 'n20'));
      expect(ids(idx.search('ghi chú')), ids(fresh.search('ghi chú')));
      expect(ids(idx.search('')), ids(fresh.search('')));
    });
  });

  group('khoảng khớp và đoạn trích', () {
    test('khoảng khớp trỏ về đúng chữ trong bản gốc có dấu (tiêu đề và nội dung ghép)', () {
      final idx = NoteSearchIndex.build([rec('n1', 'Họp kế hoạch', ['dòng một', 'ra Bản Beta trước'])]);
      final h = idx.search('ke hoach beta').single;
      expect(h.titleRanges.map((r) => 'Họp kế hoạch'.substring(r.$1, r.$2)), ['kế', 'hoạch']);
      expect(h.bodyRanges.map((r) => h.body.substring(r.$1, r.$2)), ['Beta']);
    });

    test('đoạn trích quanh chỗ khớp đầu tiên, không cắt giữa cặp thay thế (emoji)', () {
      final idx = NoteSearchIndex.build([rec('n1', 'x', ['${'🎯' * 40} beta ${'🎯' * 40}'])]);
      final s = idx.search('beta').single.snippetText;
      expect(s, contains('beta'));
      expect(s.contains('�'), isFalse);
      expect(() => s.runes.toList(), returnsNormally);
    });
  });

  group('hiệu năng (5000 ghi chú)', () {
    test('dựng chỉ mục < 3 giây; mỗi lần tìm < 150 ms; cập nhật một ghi chú < 50 ms', () {
      final notes = [for (var i = 0; i < 5000; i++) rec('n$i', 'Ghi chú số $i', [for (var k = 0; k < 5; k++) 'Đoạn $k của ghi chú $i: nội dung khá dài để mô phỏng văn bản thật, có ngân sách và kế hoạch'], at: DateTime.utc(2026, 1 + i % 12, 1 + i % 28))];
      var sw = Stopwatch()..start();
      var idx = NoteSearchIndex.build(notes);
      expect(sw.elapsedMilliseconds, lessThan(3000));
      sw = Stopwatch()..start();
      for (final q in ['ngan sach', 'ke hoach 4999', 'ghi chú số 1234', 'không có từ này']) {
        idx.search(q);
      }
      expect(sw.elapsedMilliseconds / 4, lessThan(150));
      sw = Stopwatch()..start();
      idx = idx.withNote(rec('n7', 'Mới', ['mới']));
      expect(sw.elapsedMilliseconds, lessThan(50));
      expect(ids(idx.search('mới')), ['n7']);
    });
  });
}
