import 'package:best_note/data/meeting/meeting_agenda.dart';
import 'package:best_note/data/meeting/meeting_timer.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:flutter_test/flutter_test.dart';

int _n = 0;
String nid() => 'n${_n++}';
DocBlock b(DocBlockKind k, [String t = '']) => DocBlock(id: 'b${_n++}', kind: k, text: t);
NoteDocument doc(List<DocBlock> bs, {String title = 'Họp quý 4'}) => NoteDocument(id: 'd', title: title, blocks: bs);
Duration mins(int n) => Duration(minutes: n);

void main() {
  setUp(() => _n = 0);
  group('parseAgenda', () {
    test('mỗi dòng dưới "Chương trình" là một mục; thời lượng ở cuối dòng nhiều kiểu; mặc định 10 phút', () {
      final d = doc([
        b(DocBlockKind.heading, 'Chương trình'),
        b(DocBlockKind.paragraph, 'Mở đầu (15 phút)'),
        b(DocBlockKind.paragraph, 'Ngân sách — 20 phút'),
        b(DocBlockKind.paragraph, 'Nhân sự · 5p'),
        b(DocBlockKind.paragraph, "Hỏi đáp 8'"),
        b(DocBlockKind.paragraph, 'Kết thúc'),
        b(DocBlockKind.heading, 'Ghi chú'),
        b(DocBlockKind.paragraph, 'không phải chương trình'),
      ]);
      final a = parseAgenda(d);
      expect(a.map((x) => x.title).toList(), ['Mở đầu', 'Ngân sách', 'Nhân sự', 'Hỏi đáp', 'Kết thúc']);
      expect(a.map((x) => x.planned).toList(), [mins(15), mins(20), mins(5), mins(8), mins(10)]);
      expect(a.first.id, d.blocks[1].id);
    });
    test('bỏ dòng trống; thời lượng ngoài 1–240 phút hoặc 0 thì dùng mặc định và giữ nguyên chữ', () {
      final d = doc([b(DocBlockKind.heading, 'Chương trình'), b(DocBlockKind.paragraph), b(DocBlockKind.paragraph, '  '), b(DocBlockKind.paragraph, 'A (0 phút)'), b(DocBlockKind.paragraph, 'B (999 phút)')]);
      final a = parseAgenda(d);
      expect(a.map((x) => x.title).toList(), ['A (0 phút)', 'B (999 phút)']);
      expect(a.every((x) => x.planned == mins(10)), isTrue);
    });
    test('không có đề mục Chương trình hoặc chương trình rỗng: rỗng', () {
      expect(parseAgenda(doc([b(DocBlockKind.paragraph, 'x')])), isEmpty);
      expect(parseAgenda(doc([b(DocBlockKind.heading, 'Chương trình'), b(DocBlockKind.paragraph)])), isEmpty);
    });
    test('agendaOrDefault: rỗng thì một mục cả buổi 60 phút mang tên ghi chú; tên trống thì "Cuộc họp"', () {
      final a = agendaOrDefault(doc([b(DocBlockKind.paragraph, 'x')]));
      expect((a.single.title, a.single.planned), ('Họp quý 4', mins(60)));
      expect(agendaOrDefault(doc(const [], title: ' ')).single.title, 'Cuộc họp');
    });
  });

  group('tóm tắt', () {
    final items = [AgendaItem(id: 'a', title: 'Mở đầu', planned: mins(10)), AgendaItem(id: 'b', title: 'Ngân sách', planned: mins(5))];
    test('liệt kê thời gian từng mục, báo quá giờ, tổng và số quyết định/việc', () {
      final s = summaryText('Họp quý 4', items, [mins(12), mins(5)], decisions: 2, tasks: 1);
      expect(s.split('\n'), [
        'Tóm tắt buổi họp: Họp quý 4',
        'Tổng thời gian: 17 phút',
        '• Mở đầu — 12 phút (kế hoạch 10, quá 2)',
        '• Ngân sách — 5 phút (kế hoạch 5)',
        'Quyết định: 2 · Việc: 1',
      ]);
    });
    test('mục chưa tới: 0 phút; làm tròn giây', () {
      final s = summaryText('H', items, [const Duration(seconds: 100), Duration.zero]);
      expect(s, contains('• Mở đầu — 2 phút (kế hoạch 10)'));
      expect(s, contains('• Ngân sách — 0 phút (kế hoạch 5)'));
      expect(s, contains('Quyết định: 0 · Việc: 0'));
    });
    test('appendSummary: thêm đề mục + từng dòng ở cuối; gọi lại thì thay, không nhân đôi', () {
      final d0 = doc([b(DocBlockKind.paragraph, 'x')]);
      final d1 = appendSummary(d0, 'Tiêu đề\nDòng 1\nDòng 2', newId: nid);
      expect([for (final x in d1.blocks) '${x.kind.name}:${x.text}'], ['paragraph:x', 'heading:Tóm tắt buổi họp', 'paragraph:Tiêu đề', 'paragraph:Dòng 1', 'paragraph:Dòng 2']);
      final d2 = appendSummary(d1, 'Mới', newId: nid);
      expect([for (final x in d2.blocks) x.text], ['x', 'Tóm tắt buổi họp', 'Mới']);
      expect(d0.blocks, hasLength(1));
    });
    test('appendSummary giữ phần sau đề mục tóm tắt cũ nếu có đề mục khác tiếp theo', () {
      final d = doc([b(DocBlockKind.heading, 'Tóm tắt buổi họp'), b(DocBlockKind.paragraph, 'cũ'), b(DocBlockKind.heading, 'Phụ lục'), b(DocBlockKind.paragraph, 'giữ')]);
      expect([for (final x in appendSummary(d, 'mới', newId: nid).blocks) x.text], ['Phụ lục', 'giữ', 'Tóm tắt buổi họp', 'mới']);
    });
  });
}
