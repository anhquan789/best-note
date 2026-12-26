import 'package:best_note/core/utils/note_outline.dart';
import 'package:flutter_test/flutter_test.dart';

OutlineBlock h(String id, String t) => OutlineBlock(id, t, isHeading: true);
OutlineBlock p(String id, String t) => OutlineBlock(id, t);

void main() {
  group('outlineOf', () {
    test('ít hơn 3 tiêu đề: không có mục lục', () {
      expect(outlineOf([h('a', 'Một'), p('b', 'nội dung'), h('c', 'Hai')]), isEmpty);
      expect(outlineOf(const []), isEmpty);
    });

    test('đúng 3 tiêu đề: có mục lục theo thứ tự, mang id khối', () {
      final o = outlineOf([h('a', 'Ngày 1'), p('x', 'nội dung'), h('b', 'Ngày 2'), h('c', 'Tuần 1')]);
      expect(o.map((e) => e.title), ['Ngày 1', 'Ngày 2', 'Tuần 1']);
      expect(o.map((e) => e.blockId), ['a', 'b', 'c']);
    });

    test('bỏ tiêu đề rỗng/chỉ có khoảng trắng; còn dưới 3 thì không có mục lục', () {
      expect(outlineOf([h('a', 'Một'), h('b', '   '), h('c', 'Ba'), h('d', '')]), isEmpty);
      expect(outlineOf([h('a', 'Một'), h('b', '  '), h('c', 'Ba'), h('d', 'Bốn')]).map((e) => e.title), ['Một', 'Ba', 'Bốn']);
    });

    test('cắt khoảng trắng hai đầu, không đổi chữ; hỗ trợ tiếng Việt và tiếng Nhật', () {
      final o = outlineOf([h('a', '  Ngày 1: tài khoản  '), h('b', '顧客インタビュー'), h('c', 'Tuần 2')]);
      expect(o.first.title, 'Ngày 1: tài khoản');
      expect(o[1].title, '顧客インタビュー');
    });

    test('khối không phải tiêu đề không bao giờ vào mục lục dù chữ giống tiêu đề', () {
      expect(outlineOf([p('a', 'A'), p('b', 'B'), p('c', 'C')]), isEmpty);
    });
  });

  group('readStats', () {
    test('rỗng: 0 từ, 0 phút', () {
      final s = readStats(const []);
      expect((s.words, s.minutes), (0, 0));
      expect(readStats(const ['', '   ', '\n']).words, 0);
    });

    test('tiếng Việt: đếm theo từ, ít hơn 1 phút vẫn là 1 phút', () {
      final s = readStats(const ['Xin chào mọi người', 'Hôm nay họp lúc 9 giờ']);
      expect(s.words, 10);
      expect(s.minutes, 1);
    });

    test('200 từ/phút, làm tròn lên', () {
      String words(int n) => List.filled(n, 'từ').join(' ');
      expect(readStats([words(200)]).minutes, 1);
      expect(readStats([words(201)]).minutes, 2);
      expect(readStats([words(400)]).minutes, 2);
      expect(readStats([words(401)]).minutes, 3);
    });

    test('tiếng Nhật: mỗi ký tự là một đơn vị, 500 ký tự/phút', () {
      expect(readStats(const ['顧客インタビューまとめ']).words, 11);
      expect(readStats(const ['顧客インタビューまとめ']).minutes, 1);
      expect(readStats([List.filled(500, '字').join()]).minutes, 1);
      expect(readStats([List.filled(501, '字').join()]).minutes, 2);
      expect(readStats([List.filled(1000, 'あ').join()]).minutes, 2);
    });

    test('lẫn Việt và Nhật cộng cả hai', () {
      final s = readStats(const ['Họp 顧客 meeting']);
      expect(s.words, 4);
    });

    test('dấu câu đứng riêng không tính là từ; số và ngày tính là một từ', () {
      expect(readStats(const ['… — ! ?']).words, 0);
      expect(readStats(const ['15/12 và 9:30']).words, 3);
    });

    test('nhiều khối được cộng dồn', () {
      expect(readStats(const ['a b', 'c d e']).words, 5);
    });

    test('chữ có dấu tổ hợp (NFD) vẫn là một từ', () {
      expect(readStats(const ['Người dùng']).words, 2);
    });
  });
}
