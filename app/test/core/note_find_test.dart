import 'package:best_note/core/utils/note_find.dart';
import 'package:flutter_test/flutter_test.dart';

String show(List<FindMatch> m) => m.map((x) => '${x.blockId}:${x.start}-${x.end}').join(' ');

/// SCR-NOTE-FIND: tìm trong một ghi chú.
void main() {
  const blocks = [
    FindBlock('h1', 'Ngày 1: tài khoản và thiết bị'),
    FindBlock('p1', 'Tạo email công ty. Người phụ trách IT kiểm tra từng mục.'),
    FindBlock('p2', 'Người hướng dẫn chuẩn bị sơ đồ. NGƯỜI mới đọc tài liệu.'),
  ];

  group('findInNote', () {
    test('rỗng khi không có từ khóa', () {
      expect(findInNote(blocks, ''), isEmpty);
    });

    test('không dấu khớp có dấu, không phân biệt hoa/thường, theo thứ tự khối rồi vị trí', () {
      final m = findInNote(blocks, 'nguoi');
      expect(show(m), 'p1:19-24 p2:0-5 p2:32-37');
    });

    test('có dấu chỉ khớp đúng chữ có dấu', () {
      expect(show(findInNote(blocks, 'tài khoản')), 'h1:8-17');
      expect(findInNote(blocks, 'tài khoan'), hasLength(1));
    });

    test('bỏ dấu cả chữ đ và dấu rời (NFD)', () {
      const b = [FindBlock('a', 'Điều khoản'), FindBlock('b', 'diều')];
      expect(findInNote(b, 'dieu'), hasLength(2));
    });

    test('phân biệt hoa/thường khi bật matchCase (và phân biệt dấu)', () {
      expect(show(findInNote(blocks, 'Người', matchCase: true)), 'p1:19-24 p2:0-5');
      expect(findInNote(blocks, 'nguoi', matchCase: true), isEmpty);
    });

    test('tiếng Nhật: khớp theo chuỗi ký tự, toàn chiều khớp bán chiều', () {
      const b = [FindBlock('j', '新入社員のオンボーディング。ＩＴ担当'), FindBlock('k', 'it')];
      expect(show(findInNote(b, '新入社員')), 'j:0-4');
      expect(show(findInNote(b, 'オンボーディング')), 'j:5-13');
      expect(show(findInNote(b, 'IT')), 'j:14-16 k:0-2');
    });

    test('khoảng khớp không cắt giữa cặp thay thế (emoji, chữ Hán hiếm)', () {
      const b = [FindBlock('e', 'a😀b𠮷c')];
      expect(show(findInNote(b, '😀')), 'e:1-3');
      expect(show(findInNote(b, '𠮷')), 'e:4-6');
    });

    test('từ khóa chứa khoảng trắng được tìm như một cụm', () {
      expect(show(findInNote(blocks, 'từng mục')), 'p1:47-55');
      expect(findInNote(blocks, 'mục từng'), isEmpty);
    });

    test('không chồng lấn: "aa" trong "aaaa" cho 2 kết quả', () {
      expect(show(findInNote(const [FindBlock('x', 'aaaa')], 'aa')), 'x:0-2 x:2-4');
    });

    test('giới hạn số kết quả', () {
      final many = [FindBlock('x', 'a' * 1000)];
      expect(findInNote(many, 'a'), hasLength(500));
      expect(findInNote(many, 'a', limit: 3), hasLength(3));
    });

    test('từ khóa chỉ gồm dấu rời không khớp gì (không lặp vô hạn)', () {
      expect(findInNote(blocks, '̀'), isEmpty);
    });
  });

  group('stepMatch', () {
    test('đi tới/lùi theo vòng tròn', () {
      expect(stepMatch(0, 3, 1), 1);
      expect(stepMatch(2, 3, 1), 0);
      expect(stepMatch(0, 3, -1), 2);
      expect(stepMatch(1, 3, -1), 0);
    });

    test('không có kết quả thì luôn 0; chỉ số cũ vượt số lượng được đưa về trong khoảng', () {
      expect(stepMatch(5, 0, 1), 0);
      expect(stepMatch(7, 3, 1), 2);
      expect(stepMatch(0, 1, 1), 0);
    });
  });
}
