import 'package:best_note/core/utils/note_table.dart';
import 'package:flutter_test/flutter_test.dart';

/// SCR-NOTE-TABLE: logic bảng trong ghi chú.
void main() {
  TableCells t(List<List<String>> r) => r;
  final quote = t([
    ['Hạng mục', 'Số lượng', 'Đơn giá'],
    ['Thiết kế logo', '1', '8.000.000'],
    ['In ấn', '200', '45.000'],
  ]);

  group('newTable', () {
    test('mặc định 3 × 3 ô trống', () {
      final c = newTable();
      expect(c.length, 3);
      expect(c.every((r) => r.length == 3 && r.every((v) => v.isEmpty)), isTrue);
    });
    test('kẹp trong 1..giới hạn', () {
      expect(newTable(rows: 0, cols: 0).length, 1);
      expect(newTable(rows: 0, cols: 0).first.length, 1);
      expect(newTable(rows: 99, cols: 99).length, tableMaxRows);
      expect(newTable(rows: 99, cols: 99).first.length, tableMaxCols);
    });
    test('các hàng độc lập (sửa một ô không đổi ô khác)', () {
      final c = newTable();
      final d = setCell(c, 0, 0, 'x');
      expect(d[0][0], 'x');
      expect(d[1][0], '');
      expect(c[0][0], '', reason: 'không sửa bảng cũ');
    });
  });

  group('thêm hàng/cột', () {
    test('addRow chèn hàng trống SAU hàng đang chọn, giữ số cột', () {
      final c = addRow(quote, 0)!;
      expect(c.length, 4);
      expect(c[0][0], 'Hạng mục');
      expect(c[1], ['', '', '']);
      expect(c[2][0], 'Thiết kế logo');
    });
    test('addRow ở hàng cuối thêm vào cuối', () {
      expect(addRow(quote, 2)![3], ['', '', '']);
    });
    test('addCol chèn cột trống SAU cột đang chọn ở mọi hàng', () {
      final c = addCol(quote, 0)!;
      expect(c.map((r) => r.length).toSet(), {4});
      expect(c[0], ['Hạng mục', '', 'Số lượng', 'Đơn giá']);
      expect(c[2], ['In ấn', '', '200', '45.000']);
    });
    test('đủ giới hạn thì không thêm (null)', () {
      expect(addRow(newTable(rows: tableMaxRows), 0), isNull);
      expect(addCol(newTable(cols: tableMaxCols), 0), isNull);
      expect(addRow(newTable(rows: tableMaxRows - 1), 0)!.length, tableMaxRows);
      expect(addCol(newTable(cols: tableMaxCols - 1), 0)!.first.length, tableMaxCols);
    });
    test('chỉ số ngoài khoảng được kẹp, không ném lỗi', () {
      expect(addRow(quote, 99)!.length, 4);
      expect(addRow(quote, -5)!.length, 4);
      expect(addCol(quote, 99)!.first.length, 4);
    });
  });

  group('xóa hàng/cột', () {
    test('deleteRow bỏ đúng hàng', () {
      final c = deleteRow(quote, 1)!;
      expect(c.map((r) => r[0]), ['Hạng mục', 'In ấn']);
    });
    test('deleteCol bỏ đúng cột ở mọi hàng', () {
      final c = deleteCol(quote, 1)!;
      expect(c[0], ['Hạng mục', 'Đơn giá']);
      expect(c[2], ['In ấn', '45.000']);
    });
    test('chỉ còn một hàng/cột thì không xóa (null): bảng luôn có ít nhất 1 ô', () {
      expect(deleteRow(t([['a']]), 0), isNull);
      expect(deleteCol(t([['a'], ['b']]), 0), isNull);
      expect(deleteRow(t([['a', 'b']]), 0), isNull);
    });
    test('chỉ số ngoài khoảng: không xóa gì sai, không ném lỗi', () {
      expect(deleteRow(quote, 99)!.length, 2, reason: 'kẹp về hàng cuối');
      expect(deleteCol(quote, -1)!.first.length, 2, reason: 'kẹp về cột đầu');
    });
    test('không sửa bảng cũ', () {
      deleteRow(quote, 0);
      addCol(quote, 0);
      expect(quote.length, 3);
      expect(quote.first.length, 3);
    });
  });

  group('setCell', () {
    test('sửa đúng ô; ngoài khoảng thì giữ nguyên', () {
      expect(setCell(quote, 1, 2, '9')[1][2], '9');
      expect(setCell(quote, 9, 9, 'x'), quote);
      expect(setCell(quote, -1, 0, 'x'), quote);
    });
  });

  group('mã hóa lưu trữ', () {
    test('khứ hồi giữ ô, ký tự đặc biệt, tiếng Nhật, emoji và cờ hàng tiêu đề', () {
      final c = t([
        ['a "b"', '\\n', 'x\ny'],
        ['日本語', '😀', ''],
      ]);
      final back = decodeTable(encodeTable(c, header: false));
      expect(back.cells, c);
      expect(back.header, isFalse);
      expect(decodeTable(encodeTable(c)).header, isTrue);
    });
    test('dữ liệu hỏng không làm sập: về bảng 1 × 1 trống', () {
      for (final bad in ['', 'không phải json', '{}', '[]', '{"c":5}', '{"c":[]}', '{"c":[[]]}', 'null', '{"c":"x"}']) {
        final r = decodeTable(bad);
        expect(r.cells, [
          ['']
        ], reason: 'đầu vào: $bad');
        expect(r.header, isTrue);
      }
    });
    test('hàng ngắn được bù ô trống thành hình chữ nhật; giá trị không phải chuỗi thành chuỗi rỗng', () {
      final r = decodeTable('{"h":true,"c":[["a","b","c"],["d"],[1,null,"z"]]}');
      expect(r.cells, [
        ['a', 'b', 'c'],
        ['d', '', ''],
        ['', '', 'z'],
      ]);
    });
    test('vượt giới hạn thì bị cắt', () {
      final wide = List.generate(30, (r) => List.generate(10, (c) => '$r$c'));
      final r = decodeTable(encodeTable(wide));
      expect(r.cells.length, tableMaxRows);
      expect(r.cells.first.length, tableMaxCols);
      expect(r.cells.last.first, '190');
    });
  });

  group('văn bản và Markdown', () {
    test('tableToText: tab giữa ô, xuống dòng giữa hàng', () {
      expect(tableToText(quote), 'Hạng mục\tSố lượng\tĐơn giá\nThiết kế logo\t1\t8.000.000\nIn ấn\t200\t45.000');
    });
    test('tableToMarkdown có hàng tiêu đề: dòng phân cách sau hàng đầu', () {
      expect(tableToMarkdown(quote), '| Hạng mục | Số lượng | Đơn giá |\n| --- | --- | --- |\n| Thiết kế logo | 1 | 8.000.000 |\n| In ấn | 200 | 45.000 |');
    });
    test('không có hàng tiêu đề: Markdown vẫn cần hàng tiêu đề nên dùng hàng trống', () {
      final md = tableToMarkdown(quote, header: false).split('\n');
      expect(md.first, '|   |   |   |');
      expect(md[1], '| --- | --- | --- |');
      expect(md.length, 5);
    });
    test('thoát | và đổi xuống dòng trong ô', () {
      expect(tableToMarkdown(t([['a|b', 'x\ny']])).split('\n').first, r'| a\|b | x y |');
    });
  });
}
