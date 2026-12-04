import 'package:best_note/core/utils/long_doc.dart';
import 'package:best_note/core/utils/note_outline.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('isLongDoc', () {
    test('dưới ngưỡng thì không phải ghi chú dài', () {
      expect(isLongDoc(0), isFalse);
      expect(isLongDoc(longDocMinBlocks - 1), isFalse);
    });
    test('từ ngưỡng trở lên là ghi chú dài', () {
      expect(isLongDoc(longDocMinBlocks), isTrue);
      expect(isLongDoc(5000), isTrue);
    });
  });

  group('longRowExtent', () {
    test('hai dòng chữ cộng phần đệm dọc', () {
      expect(longRowExtent(bodySize: 16, lineHeight: 1.5, padding: 32), 80);
    });
    test('cỡ chữ hệ thống lớn làm hàng cao hơn', () {
      expect(longRowExtent(bodySize: 32, lineHeight: 1.5, padding: 32), 128);
    });
  });

  group('LongDocLayout', () {
    final layout = LongDocLayout([80, 80, 320, 80, 80]);
    test('tổng chiều cao và số hàng', () {
      expect(layout.count, 5);
      expect(layout.total, 640);
    });
    test('offsetOf là tổng chiều cao các hàng phía trên (hàng cao hơn, ví dụ bảng, được tính đúng)', () {
      expect([for (var i = 0; i < 5; i++) layout.offsetOf(i)], [0, 80, 160, 480, 560]);
      expect(layout.extentOf(2), 320);
    });
    test('offsetOf kẹp chỉ số ngoài phạm vi', () {
      expect(layout.offsetOf(-4), 0);
      expect(layout.offsetOf(99), 560);
    });
    test('indexAt tìm hàng chứa vị trí, kể cả ở biên giữa hai hàng', () {
      expect(layout.indexAt(0), 0);
      expect(layout.indexAt(79.9), 0);
      expect(layout.indexAt(80), 1);
      expect(layout.indexAt(300), 2);
      expect(layout.indexAt(480), 3);
      expect(layout.indexAt(639), 4);
    });
    test('indexAt kẹp vị trí ngoài phạm vi và 0 khi rỗng', () {
      expect(layout.indexAt(-10), 0);
      expect(layout.indexAt(9e9), 4);
      expect(LongDocLayout(const []).indexAt(50), 0);
      expect(LongDocLayout(const []).total, 0);
    });
    test('5000 hàng: offsetOf và indexAt khớp nhau', () {
      final big = LongDocLayout(List.filled(5000, 80));
      expect(big.offsetOf(4321), 4321 * 80);
      expect(big.indexAt(4321 * 80 + 10), 4321);
      expect(big.total, 400000);
    });
  });

  group('sectionAt', () {
    const blocks = [
      OutlineBlock('a', 'mở đầu'),
      OutlineBlock('h1', ' Mục 1 ', isHeading: true),
      OutlineBlock('b', 'nội dung'),
      OutlineBlock('h2', 'Mục 2', isHeading: true),
      OutlineBlock('c', 'nội dung'),
    ];
    test('trước tiêu đề đầu tiên thì null', () => expect(sectionAt(blocks, 0), isNull));
    test('khối tiêu đề thuộc chính mục của nó (cắt khoảng trắng)', () => expect(sectionAt(blocks, 1), 'Mục 1'));
    test('khối thường thuộc tiêu đề gần nhất phía trước', () {
      expect(sectionAt(blocks, 2), 'Mục 1');
      expect(sectionAt(blocks, 4), 'Mục 2');
    });
    test('bỏ qua tiêu đề rỗng; chỉ số ngoài phạm vi được kẹp', () {
      const withEmpty = [OutlineBlock('h', 'Mục', isHeading: true), OutlineBlock('e', '  ', isHeading: true)];
      expect(sectionAt(withEmpty, 1), 'Mục');
      expect(sectionAt(blocks, 99), 'Mục 2');
      expect(sectionAt(blocks, -3), isNull);
      expect(sectionAt(const [], 0), isNull);
    });
  });
}
