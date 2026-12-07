import 'package:best_note/data/editing/composing.dart';
import 'package:flutter_test/flutter_test.dart';

/// SCR-EDIT-IME: gõ tiếng Việt/Nhật — vùng đang soạn (composing) không bị tự định dạng, lưu tự động, hoàn tác hay sửa từ xa làm hỏng.
void main() {
  group('Composing', () {
    test('vùng rỗng hoặc ngược là không đang soạn', () {
      expect(Composing.none.isActive, isFalse);
      expect(const Composing(3, 3).isActive, isFalse);
      expect(const Composing(5, 2).isActive, isFalse);
      expect(const Composing(2, 5).isActive, isTrue);
    });
  });

  group('tự định dạng và lưu tự động', () {
    test('đang soạn thì không tự định dạng, không lưu tự động', () {
      expect(allowAutoFormat(const Composing(0, 3)), isFalse);
      expect(allowAutosave(const Composing(0, 3)), isFalse);
    });
    test('soạn xong (hoặc không soạn) thì cho phép', () {
      expect(allowAutoFormat(Composing.none), isTrue);
      expect(allowAutosave(Composing.none), isTrue);
    });
  });

  group('applyRemoteEdit: đồng đội sửa lúc bạn đang soạn', () {
    // "Xin chào" với vùng soạn là "chào" (4..8)
    const text = 'Xin chào';
    const comp = Composing(4, 8);

    test('chèn TRƯỚC vùng soạn: chèn được và vùng soạn dời đúng', () {
      final r = applyRemoteEdit(text, comp, const TextEdit(at: 0, inserted: 'Linh: '));
      expect(r.applied, isTrue);
      expect(r.text, 'Linh: Xin chào');
      expect((r.composing.start, r.composing.end), (10, 14));
      expect(r.text.substring(r.composing.start, r.composing.end), 'chào');
    });

    test('chèn SAU vùng soạn: vùng soạn đứng yên', () {
      final r = applyRemoteEdit(text, comp, const TextEdit(at: 8, inserted: '!'));
      expect(r.applied, isTrue);
      expect(r.text, 'Xin chào!');
      expect((r.composing.start, r.composing.end), (4, 8));
    });

    test('xóa trước vùng soạn: vùng soạn lùi lại', () {
      final r = applyRemoteEdit(text, comp, const TextEdit(at: 0, removed: 4));
      expect(r.applied, isTrue);
      expect(r.text, 'chào');
      expect((r.composing.start, r.composing.end), (0, 4));
    });

    test('sửa CẮT NGANG hoặc nằm trong vùng soạn: hoãn, văn bản và vùng soạn giữ nguyên', () {
      for (final e in const [TextEdit(at: 5, inserted: 'X'), TextEdit(at: 3, removed: 3), TextEdit(at: 6, removed: 5), TextEdit(at: 4, removed: 4, inserted: 'Z')]) {
        final r = applyRemoteEdit(text, comp, e);
        expect(r.applied, isFalse, reason: '$e');
        expect(r.text, text);
        expect((r.composing.start, r.composing.end), (4, 8));
      }
    });

    test('không soạn: áp dụng bình thường', () {
      final r = applyRemoteEdit('abc', Composing.none, const TextEdit(at: 1, inserted: 'ZZ'));
      expect((r.applied, r.text), (true, 'aZZbc'));
      expect(r.composing.isActive, isFalse);
    });

    test('vị trí ngoài biên bị chặn, không ném lỗi', () {
      final r = applyRemoteEdit('abc', Composing.none, const TextEdit(at: 99, inserted: 'Z'));
      expect(r.text, 'abcZ');
      final r2 = applyRemoteEdit('abc', Composing.none, const TextEdit(at: 1, removed: 99));
      expect(r2.text, 'a');
    });

    test('chữ Nhật và dấu tổ hợp được tính theo đơn vị mã của chuỗi (không cắt giữa cặp)', () {
      const t = '日本語のテスト';
      final r = applyRemoteEdit(t, const Composing(3, 7), const TextEdit(at: 0, inserted: '→'));
      expect(r.text.substring(r.composing.start, r.composing.end), 'のテスト');
    });
  });

  group('UndoHistory: một lần soạn là một bước hoàn tác', () {
    test('gõ Telex "t-i-ế-n-g" khi đang soạn không tạo bước riêng; soạn xong mới thành MỘT bước', () {
      final h = UndoHistory('');
      for (final s in ['t', 'ti', 'tie', 'tiê', 'tiế', 'tiến', 'tiếng']) {
        h.record(s, Composing(0, s.length));
      }
      expect(h.canUndo, isFalse, reason: 'chưa soạn xong nên chưa có bước hoàn tác');
      h.record('tiếng', Composing.none);
      expect(h.canUndo, isTrue);
      expect(h.undo(), '');
      expect(h.canUndo, isFalse);
    });

    test('hoàn tác khi đang soạn dở bỏ phần đang soạn, về bản đã chốt gần nhất', () {
      final h = UndoHistory('');
      h.record('xin', Composing.none);
      h.record('xin c', const Composing(4, 5));
      h.record('xin ch', const Composing(4, 6));
      expect(h.undo(), 'xin');
    });

    test('gõ thường (không soạn) mỗi lần thay đổi là một bước; văn bản không đổi thì không thêm', () {
      final h = UndoHistory('a');
      h.record('ab', Composing.none);
      h.record('ab', Composing.none);
      h.record('abc', Composing.none);
      expect(h.undo(), 'ab');
      expect(h.undo(), 'a');
      expect(h.undo(), isNull);
    });
  });
}
