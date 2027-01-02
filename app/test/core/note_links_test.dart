import 'package:best_note/core/utils/note_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('linkToken / parseNoteLinks', () {
    test('linkToken bọc tiêu đề trong [[ ]]', () => expect(linkToken('Họp kế hoạch'), '[[Họp kế hoạch]]'));

    test('tìm các liên kết theo thứ tự, cắt khoảng trắng, đúng vị trí', () {
      const t = 'Xem [[ Họp quý 4 ]] và [[Retro]].';
      final r = parseNoteLinks(t);
      expect([for (final l in r) l.title], ['Họp quý 4', 'Retro']);
      expect(t.substring(r[0].start, r[0].end), '[[ Họp quý 4 ]]');
      expect(t.substring(r[1].start, r[1].end), '[[Retro]]');
    });

    test('bỏ liên kết rỗng, chỉ khoảng trắng, xuống dòng, ngoặc lồng và quá dài', () {
      expect(parseNoteLinks('[[]] [[   ]] [[a\nb]] [[a [[b]] c]]').map((l) => l.title).toList(), ['b']);
      expect(parseNoteLinks('[[${'x' * (noteLinkMaxTitle + 1)}]]'), isEmpty);
      expect(parseNoteLinks('[[${'x' * noteLinkMaxTitle}]]'), hasLength(1));
    });

    test('ngoặc đơn hoặc chưa đóng không phải liên kết; tiếng Nhật được', () {
      expect(parseNoteLinks('[Họp] [[chưa đóng'), isEmpty);
      expect(parseNoteLinks('参照 [[顧客インタビュー]]').single.title, '顧客インタビュー');
    });
  });

  group('resolveLinks', () {
    const notes = [LinkTarget('n1', 'Họp kế hoạch quý 4'), LinkTarget('n2', 'Retro sprint 12')];

    test('tra theo tiêu đề không phân biệt hoa/thường và dấu', () {
      final r = resolveLinks(['xem [[họp ke hoach QUY 4]]'], notes);
      expect(r.single.noteId, 'n1');
      expect(r.single.title, 'họp ke hoach QUY 4');
    });

    test('ghi chú không còn (đã xóa/đổi tên) có noteId null', () {
      final r = resolveLinks(['[[Retro sprint 12]] và [[Bản đã xóa]]'], notes);
      expect(r.map((l) => l.noteId).toList(), ['n2', null]);
    });

    test('mỗi tiêu đề một lần dù nằm ở nhiều khối, giữ thứ tự xuất hiện', () {
      final r = resolveLinks(['[[Retro sprint 12]]', 'lại [[retro SPRINT 12]] và [[Họp kế hoạch quý 4]]'], notes);
      expect(r.map((l) => l.noteId).toList(), ['n2', 'n1']);
    });

    test('không có liên kết thì rỗng', () => expect(resolveLinks(['không có gì'], notes), isEmpty));
  });

  group('backlinksOf', () {
    final sources = [
      const LinkSource(id: 'a', title: 'Retro sprint 12', blocks: ['mở đầu', 'Cần chốt lại trong [[Họp kế hoạch quý 4]] trước thứ 6.']),
      const LinkSource(id: 'b', title: 'Onboarding', blocks: ['[[họp ke hoach quy 4]] có phần phân công buổi đầu']),
      const LinkSource(id: 'c', title: 'Khác', blocks: ['[[Retro sprint 12]]']),
      const LinkSource(id: 'self', title: 'Họp kế hoạch quý 4', blocks: ['tự nhắc [[Họp kế hoạch quý 4]]']),
    ];

    test('liệt kê ghi chú nhắc tới đích, bỏ chính nó, sắp theo tiêu đề', () {
      final r = backlinksOf('self', 'Họp kế hoạch quý 4', sources);
      expect(r.map((b) => b.noteId).toList(), ['b', 'a']);
    });

    test('đoạn trích chứa liên kết và có khoảng tô sáng đúng chỗ', () {
      final r = backlinksOf('self', 'Họp kế hoạch quý 4', sources).last;
      expect(r.snippet, contains('[[Họp kế hoạch quý 4]]'));
      expect(r.ranges, hasLength(1));
      expect(r.snippet.substring(r.ranges.single.$1, r.ranges.single.$2), '[[Họp kế hoạch quý 4]]');
    });

    test('không ai nhắc tới thì rỗng', () => expect(backlinksOf('x', 'Không ai nhắc', sources), isEmpty));

    test('tiêu đề đích rỗng thì không có backlink', () => expect(backlinksOf('x', '  ', sources), isEmpty));
  });
}
