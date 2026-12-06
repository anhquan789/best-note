import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/features/notes/quick_note_logic.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('quickStats', () {
    test('rỗng: 0 ký tự, 0 từ', () {
      final s = quickStats('');
      expect([s.chars, s.words], [0, 0]);
    });
    test('đếm ký tự theo mã ký tự (Unicode), từ theo khoảng trắng', () {
      final s = quickStats('Mua sữa  và\ntrứng ');
      expect(s.words, 4);
      expect(s.chars, 'Mua sữa  và\ntrứng '.runes.length);
    });
    test('chỉ toàn khoảng trắng thì 0 từ', () => expect(quickStats('  \n ').words, 0));
    test('chữ Nhật không có dấu cách vẫn đếm ký tự đúng', () => expect(quickStats('買い物').chars, 3));
  });

  group('quickTitle', () {
    test('lấy dòng đầu không rỗng, bỏ khoảng trắng hai đầu', () => expect(quickTitle('\n  Mua sữa \nGọi anh Hùng'), 'Mua sữa'));
    test('cắt tối đa 40 ký tự (không cắt đôi ký tự Unicode)', () {
      final t = quickTitle('ă' * 60);
      expect(t.runes.length, 40);
    });
    test('rỗng → tiêu đề mặc định', () {
      expect(quickTitle('   \n'), quickDefaultTitle);
      expect(quickTitle(''), 'Ghi chú nhanh');
    });
  });

  group('quickDocument', () {
    var n = 0;
    String id() => 'b${++n}';
    setUp(() => n = 0);

    test('mỗi dòng không rỗng là một khối, id khối mới, id ghi chú rỗng (để repository cấp)', () {
      final d = quickDocument('Mua sữa\n\nGọi anh Hùng', id);
      expect(d.id, '');
      expect(d.title, 'Mua sữa');
      expect(d.blocks.map((b) => b.text), ['Mua sữa', 'Gọi anh Hùng']);
      expect(d.blocks.map((b) => b.id), ['b1', 'b2']);
      expect(d.blocks.every((b) => b.kind == DocBlockKind.paragraph), isTrue);
      expect(d.folderId, '');
    });

    test('dòng bắt đầu bằng ☐ là khối việc chưa xong, ☑ là đã xong, bỏ ký hiệu', () {
      final d = quickDocument('☐ Gửi báo giá\n☑ Đặt phòng', id);
      expect(d.blocks.map((b) => b.kind), [DocBlockKind.task, DocBlockKind.task]);
      expect(d.blocks.map((b) => b.text), ['Gửi báo giá', 'Đặt phòng']);
      expect(d.blocks.map((b) => b.done), [false, true]);
      expect(d.title, '☐ Gửi báo giá');
    });

    test('gạch đầu dòng "• " được giữ nguyên trong đoạn văn', () {
      final d = quickDocument('• một\n• hai', id);
      expect(d.blocks.map((b) => b.text), ['• một', '• hai']);
    });
  });

  group('quickInsert', () {
    final now = DateTime(2026, 12, 4, 9, 5);
    test('thêm công việc vào văn bản rỗng không xuống dòng', () => expect(quickInsert('', QuickToken.task, now), '☐ '));
    test('thêm công việc/gạch đầu dòng sau chữ thì xuống dòng', () {
      expect(quickInsert('Mua sữa', QuickToken.task, now), 'Mua sữa\n☐ ');
      expect(quickInsert('Mua sữa', QuickToken.bullet, now), 'Mua sữa\n• ');
    });
    test('đã ở đầu dòng mới thì không xuống dòng thêm', () => expect(quickInsert('Mua sữa\n', QuickToken.bullet, now), 'Mua sữa\n• '));
    test('giờ HH:mm có số 0 đứng đầu, ngày d/M, không xuống dòng', () {
      expect(quickInsert('họp', QuickToken.time, now), 'họp09:05 ');
      expect(quickInsert('', QuickToken.date, now), '4/12 ');
    });
  });
}
