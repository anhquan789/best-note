import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/features/search/search_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late List<NoteItem> notes;
  setUpAll(() async => notes = (await const FakeNotesRepository().loadNotes()).notes);

  test('bỏ dấu tiếng Việt, đ→d, hạ chữ, toàn chiều → bán chiều', () {
    expect(foldText('Họp Nhóm Đường').text, 'hop nhom duong');
    expect(foldText('ＡＢＣ　１２３').text, 'abc 123');
    expect(foldText('会議').text, '会議');
  });

  test('khoảng khớp trỏ về đúng vị trí trong văn bản gốc có dấu', () {
    final f = foldText('Họp nhóm thiết kế');
    final r = findRanges(f, 'nhom');
    expect(r, [(4, 8)]);
    expect('Họp nhóm thiết kế'.substring(r.first.$1, r.first.$2), 'nhóm');
  });

  test('gõ không dấu vẫn tìm ra bản có dấu và đánh dấu foldedMatch', () {
    final hits = searchNotes(notes, 'hop');
    expect(hits.map((h) => h.note.title), contains('Họp kế hoạch quý 4'));
    expect(hits.first.foldedMatch, isTrue);
    expect(searchNotes(notes, 'Họp').first.foldedMatch, isFalse);
  });

  test('mọi từ khóa phải khớp; tiêu đề điểm cao hơn nội dung', () {
    expect(searchNotes(notes, 'hop khongcoday'), isEmpty);
    final h = searchNotes(notes, 'retro');
    expect(h.first.note.title, 'Retro sprint 12');
  });

  test('tìm được tiếng Nhật và lọc theo thư mục / thẻ', () {
    expect(searchNotes(notes, '顧客').map((h) => h.note.title), ['顧客インタビューまとめ']);
    final onlyKh = searchNotes(notes, '', folder: 'Khách hàng');
    expect(onlyKh.every((h) => h.note.folder == 'Khách hàng'), isTrue);
    expect(searchNotes(notes, '', tag: 'retro').single.note.title, 'Retro sprint 12');
  });

  test('truy vấn rỗng trả toàn bộ theo thứ tự gốc', () {
    expect(searchNotes(notes, '').map((h) => h.note.title), notes.map((n) => n.title));
  });

  test('gộp khoảng chồng nhau và dịch khoảng theo đoạn trích', () {
    expect(mergeRanges([(0, 3), (2, 5), (8, 9)]), [(0, 5), (8, 9)]);
    final body = '${'x' * 60}nhóm${'y' * 80}';
    final s = snippet(body, [(60, 64)]);
    expect(s.text.startsWith('…'), isTrue);
    final (a, b) = s.ranges.single;
    expect(s.text.substring(a, b), 'nhóm');
  });
}
