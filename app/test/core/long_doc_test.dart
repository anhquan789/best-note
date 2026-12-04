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

  group('averageExtent', () {
    test('chia phần cuộn của các khối cho số khối', () {
      expect(averageExtent(scrollableExtent: 1200, headerExtent: 200, blockCount: 10), 100);
    });
    test('chưa có khối hoặc số liệu âm thì 0', () {
      expect(averageExtent(scrollableExtent: 1200, headerExtent: 200, blockCount: 0), 0);
      expect(averageExtent(scrollableExtent: 100, headerExtent: 200, blockCount: 10), 0);
    });
  });

  group('estimatedOffsetOf / estimatedIndexAt', () {
    test('offset của khối = đầu ghi chú + chỉ số × chiều cao trung bình', () {
      expect(estimatedOffsetOf(0, averageExtent: 50, headerExtent: 120), 120);
      expect(estimatedOffsetOf(4000, averageExtent: 50, headerExtent: 120), 200120);
    });
    test('chỉ số theo offset ngược lại, kẹp trong khoảng hợp lệ', () {
      expect(estimatedIndexAt(200120, averageExtent: 50, headerExtent: 120, blockCount: 5000), 4000);
      expect(estimatedIndexAt(0, averageExtent: 50, headerExtent: 120, blockCount: 5000), 0);
      expect(estimatedIndexAt(9e9, averageExtent: 50, headerExtent: 120, blockCount: 5000), 4999);
    });
    test('chưa có chiều cao trung bình thì chỉ số 0', () {
      expect(estimatedIndexAt(500, averageExtent: 0, headerExtent: 120, blockCount: 10), 0);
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
