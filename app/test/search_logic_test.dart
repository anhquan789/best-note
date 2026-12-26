import 'package:best_note/core/utils/note_time.dart';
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
    final onlyKh = searchNotes(notes, '', folder: 'f3');
    expect(onlyKh.every((h) => h.note.folderId == 'f3'), isTrue);
    expect(searchNotes(notes, '', tag: 't5').single.note.title, 'Retro sprint 12');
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

  NoteItem n(String title, {String preview = ''}) => NoteItem(
        id: title,
        title: title,
        preview: preview,
        time: NoteTime.none,
        pinned: false,
        folderId: '',
        tagIds: const [],
        by: const NoteUser('A', 'A', 0),
        collab: 0,
        colorIndex: 0,
      );

  test('cùng điểm thì giữ thứ tự gốc, ổn định qua các lần gõ', () {
    final list = [for (var i = 0; i < 30; i++) n('họp $i')];
    final order = list.map((e) => e.title).toList();
    for (final q in ['hop', 'họp', 'HOP']) {
      expect(searchNotes(list, q).map((h) => h.note.title), order, reason: q);
    }
    // điểm cao hơn vẫn lên trước
    final mixed = [n('abc', preview: 'hop'), n('hop'), n('xyz', preview: 'hop')];
    expect(searchNotes(mixed, 'hop').map((h) => h.note.title), ['hop', 'abc', 'xyz']);
  });

  test('cặp thay thế (emoji, 𠮷): khoảng khớp bao trọn ký tự, không cắt giữa', () {
    const text = 'a😀b 𠮷野家 c';
    final f = foldText(text);
    final e = findRanges(f, '😀').single;
    expect(text.substring(e.$1, e.$2), '😀');
    final k = findRanges(f, '𠮷').single;
    expect(text.substring(k.$1, k.$2), '𠮷');
    final b = findRanges(f, 'b').single;
    expect(text.substring(b.$1, b.$2), 'b');
    expect(findRanges(foldText('Họp 😀 nhóm'), 'nhom').single, (7, 11));
    final hits = searchNotes([n('Vui 😀 họp', preview: '𠮷野家で会議')], '𠮷');
    expect(hits, hasLength(1));
    final (a, z) = hits.single.bodyRanges.single;
    expect('𠮷野家で会議'.substring(a, z), '𠮷');
  });

  test('đoạn trích không cắt giữa cặp thay thế', () {
    for (var pad = 20; pad < 40; pad++) {
      final body = '${'x' * pad}😀${'y' * 5}nhom${'😀' * 60}';
      final f = foldText(body);
      final r = mergeRanges(findRanges(f, 'nhom'));
      final s = snippet(body, r);
      expect(() => s.text.runes.toList(), returnsNormally);
      // chuỗi hợp lệ UTF-16: không có đơn vị thay thế lẻ
      final units = s.text.codeUnits;
      for (var i = 0; i < units.length; i++) {
        final hi = units[i] >= 0xD800 && units[i] <= 0xDBFF;
        final lo = units[i] >= 0xDC00 && units[i] <= 0xDFFF;
        if (hi) expect(i + 1 < units.length && units[i + 1] >= 0xDC00 && units[i + 1] <= 0xDFFF, isTrue, reason: 'pad=$pad hi lẻ ở $i');
        if (lo) expect(i > 0 && units[i - 1] >= 0xD800 && units[i - 1] <= 0xDBFF, isTrue, reason: 'pad=$pad lo lẻ ở $i');
      }
      for (final (a, z) in s.ranges) {
        expect(s.text.substring(a, z), 'nhom');
      }
    }
  });
}
