import 'package:best_note/core/utils/note_collapse.dart';
import 'package:flutter_test/flutter_test.dart';

/// SCR-NOTE-COLLAPSE: gập/mở mục theo tiêu đề.
void main() {
  const blocks = [
    CollapseBlock('p0', 'Mở đầu'),
    CollapseBlock('h1', 'Ngày 1', isHeading: true),
    CollapseBlock('a', 'Tạo email'),
    CollapseBlock('b', 'Cấp laptop'),
    CollapseBlock('h2', 'Ngày 2', isHeading: true),
    CollapseBlock('h3', 'Tuần 1', isHeading: true),
    CollapseBlock('c', 'Việc nhỏ'),
  ];
  final m = collapseModelOf(blocks);

  group('collapseModelOf', () {
    test('khối trước tiêu đề đầu là phần mở đầu luôn hiện; mỗi tiêu đề gom khối tới tiêu đề kế', () {
      expect(m.preface, ['p0']);
      expect([for (final s in m.sections) s.headingId], ['h1', 'h2', 'h3']);
      expect(m.sections[0].bodyIds, ['a', 'b']);
      expect(m.sections[1].bodyIds, isEmpty);
      expect(m.sections[2].bodyIds, ['c']);
      expect(m.sections[0].title, 'Ngày 1');
    });

    test('không có tiêu đề: tất cả là phần mở đầu', () {
      final r = collapseModelOf(const [CollapseBlock('x', 'a'), CollapseBlock('y', 'b')]);
      expect(r.preface, ['x', 'y']);
      expect(r.sections, isEmpty);
    });

    test('ghi chú rỗng', () {
      final r = collapseModelOf(const []);
      expect(r.preface, isEmpty);
      expect(r.sections, isEmpty);
    });
  });

  group('trạng thái gập', () {
    test('toggleSection bật rồi tắt, không sửa tập cũ', () {
      const start = <String>{};
      final one = toggleSection(start, 'h1');
      expect(one, {'h1'});
      expect(start, isEmpty);
      expect(toggleSection(one, 'h1'), isEmpty);
    });

    test('collapseAll gập mọi mục; expandAll mở hết', () {
      expect(collapseAll(m), {'h1', 'h2', 'h3'});
      expect(expandAll(), isEmpty);
    });

    test('pruneCollapsed bỏ mã tiêu đề không còn', () {
      expect(pruneCollapsed({'h1', 'gone'}, m), {'h1'});
    });

    test('hiddenCount: số khối ẩn khi gập, 0 khi mở', () {
      expect(hiddenCount(m.sections[0], {'h1'}), 2);
      expect(hiddenCount(m.sections[0], const {}), 0);
      expect(hiddenCount(m.sections[1], {'h2'}), 0);
    });
  });
}
