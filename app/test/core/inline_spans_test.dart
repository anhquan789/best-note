import 'package:best_note/core/utils/inline_spans.dart';
import 'package:flutter_test/flutter_test.dart';

const b = styleBold, i = styleItalic, u = styleUnderline;
StyleSpan s(int a, int e, int f) => StyleSpan(a, e, f);

/// Q121: định dạng chữ trong dòng (B/I/U) lưu thành các đoạn (span) trên chuỗi UTF-16 của khối.
void main() {
  group('normalizeSpans', () {
    test('cắt theo độ dài, bỏ đoạn rỗng/không cờ, sắp xếp', () {
      expect(normalizeSpans([s(5, 9, b), s(0, 3, i), s(2, 2, b), s(1, 2, 0), s(-4, 1, u)], 7), [s(0, 1, u | i), s(1, 3, i), s(5, 7, b)]);
    });
    test('đoạn chồng nhau được tách và cộng cờ', () {
      expect(normalizeSpans([s(0, 4, b), s(2, 6, i)], 10), [s(0, 2, b), s(2, 4, b | i), s(4, 6, i)]);
    });
    test('đoạn kề nhau cùng cờ được gộp', () {
      expect(normalizeSpans([s(0, 2, b), s(2, 5, b), s(5, 6, i)], 10), [s(0, 5, b), s(5, 6, i)]);
    });
    test('không có gì thì rỗng', () => expect(normalizeSpans(const [], 5), isEmpty));
  });

  group('toggleStyle', () {
    test('bật đậm cho đoạn chưa có', () => expect(toggleStyle(const [], 2, 5, b, 10), [s(2, 5, b)]));
    test('bấm lại khi cả đoạn đã đậm thì bỏ đậm', () {
      expect(toggleStyle([s(2, 5, b)], 2, 5, b, 10), isEmpty);
      expect(toggleStyle([s(0, 8, b)], 2, 5, b, 10), [s(0, 2, b), s(5, 8, b)]);
    });
    test('đoạn chọn đậm một phần thì bấm sẽ đậm hết', () => expect(toggleStyle([s(2, 4, b)], 2, 6, b, 10), [s(2, 6, b)]));
    test('các kiểu độc lập: thêm nghiêng giữ nguyên đậm', () => expect(toggleStyle([s(0, 4, b)], 1, 3, i, 10), [s(0, 1, b), s(1, 3, b | i), s(3, 4, b)]));
    test('vùng chọn rỗng hoặc ngược không đổi gì', () {
      expect(toggleStyle([s(0, 2, b)], 3, 3, b, 10), [s(0, 2, b)]);
      expect(toggleStyle(const [], 5, 2, b, 10), [s(2, 5, b)], reason: 'vùng chọn ngược được đảo lại');
    });
  });

  group('truy vấn kiểu', () {
    final spans = [s(2, 5, b), s(4, 8, i)].let(normalizeSpans2);
    test('rangeHasStyle: mọi ký tự trong vùng có kiểu', () {
      expect(rangeHasStyle(spans, 2, 5, b), isTrue);
      expect(rangeHasStyle(spans, 2, 6, b), isFalse);
      expect(rangeHasStyle(spans, 4, 5, b | i), isTrue);
      expect(rangeHasStyle(spans, 3, 3, b), isFalse, reason: 'vùng rỗng không có kiểu');
    });
    test('styleFlagsAt: cờ của ký tự', () {
      expect(styleFlagsAt(spans, 0), 0);
      expect(styleFlagsAt(spans, 3), b);
      expect(styleFlagsAt(spans, 4), b | i);
      expect(styleFlagsAt(spans, 7), i);
      expect(styleFlagsAt(spans, 8), 0);
    });
  });

  group('adjustSpansForEdit: đoạn đi theo chữ khi gõ', () {
    test('chèn trước đoạn thì dời', () => expect(adjustSpansForEdit([s(3, 6, b)], 'abcdefgh', 'XXabcdefgh'), [s(5, 8, b)]));
    test('chèn sau đoạn thì giữ', () => expect(adjustSpansForEdit([s(1, 3, b)], 'abcdef', 'abcdefXY'), [s(1, 3, b)]));
    test('gõ tiếp ngay cuối đoạn thì kế thừa kiểu', () => expect(adjustSpansForEdit([s(1, 3, b)], 'abcdef', 'abcXdef'), [s(1, 4, b)]));
    test('chèn đầu đoạn thì không kế thừa', () => expect(adjustSpansForEdit([s(1, 3, b)], 'abcdef', 'aXbcdef'), [s(2, 4, b)]));
    test('chèn giữa đoạn thì đoạn dài ra', () => expect(adjustSpansForEdit([s(1, 5, b)], 'abcdefg', 'abcXYdefg'), [s(1, 7, b)]));
    test('xóa trước đoạn thì dời lùi', () => expect(adjustSpansForEdit([s(4, 6, i)], 'abcdefgh', 'cdefgh'), [s(2, 4, i)]));
    test('xóa một phần đầu/cuối đoạn thì cắt', () {
      expect(adjustSpansForEdit([s(2, 6, b)], 'abcdefgh', 'abdefgh'), [s(2, 5, b)], reason: 'xóa "c" trong đoạn');
      expect(adjustSpansForEdit([s(2, 6, b)], 'abcdefgh', 'abgh'), isEmpty, reason: 'xóa cả đoạn');
      expect(adjustSpansForEdit([s(2, 6, b)], 'abcdefgh', 'abefgh'), [s(2, 4, b)], reason: 'xóa "cd" đầu đoạn rồi dời');
    });
    test('thay vùng chọn nằm trọn trong đoạn: đoạn bao quanh giữ kiểu', () => expect(adjustSpansForEdit([s(0, 8, u)], 'abcdefgh', 'abXYZgh'), [s(0, 7, u)]));
    test('không đổi chữ thì giữ nguyên', () => expect(adjustSpansForEdit([s(1, 3, b)], 'abc', 'abc'), [s(1, 3, b)]));
    test('xóa hết chữ thì không còn đoạn', () => expect(adjustSpansForEdit([s(0, 3, b)], 'abc', ''), isEmpty));
  });

  group('mã hóa lưu trữ', () {
    test('encode rồi decode cho lại đúng; rỗng thì chuỗi rỗng', () {
      final spans = [s(0, 3, b), s(5, 9, i | u)];
      expect(encodeSpans(spans), '[[0,3,1],[5,9,6]]');
      expect(decodeSpans('[[0,3,1],[5,9,6]]', 20), spans);
      expect(encodeSpans(const []), '');
    });
    test('decode chịu được dữ liệu hỏng và cắt theo độ dài chữ', () {
      expect(decodeSpans('', 5), isEmpty);
      expect(decodeSpans('không phải json', 5), isEmpty);
      expect(decodeSpans('[[0,3,1],"x",[1],[4]]', 5), [s(0, 3, b)]);
      expect(decodeSpans('[[0,3,1],[2,9,2]]', 5), [s(0, 2, b), s(2, 3, b | i), s(3, 5, i)]);
    });
  });

  group('Markdown hai chiều', () {
    test('không có kiểu thì giữ nguyên chữ', () => expect(inlineToMarkdown('xin chào', const []), 'xin chào'));
    test('đậm, nghiêng, gạch chân', () {
      expect(inlineToMarkdown('abc def ghi', [s(0, 3, b)]), '**abc** def ghi');
      expect(inlineToMarkdown('abc def ghi', [s(4, 7, i)]), 'abc *def* ghi');
      expect(inlineToMarkdown('abc def ghi', [s(8, 11, u)]), 'abc def <u>ghi</u>');
      expect(inlineToMarkdown('abc def', [s(0, 3, b | i | u)]), '<u>***abc***</u> def');
    });
    test('khoảng trắng đầu/cuối vùng đậm được đưa ra ngoài dấu', () => expect(inlineToMarkdown('a bc d', [s(1, 5, b)]), 'a **bc** d'));
    test('ký tự đặc biệt được thoát', () => expect(inlineToMarkdown('a*b\\c<u>', const []), r'a\*b\\c\<u>'));
    test('Markdown về lại chữ và đoạn', () {
      final r = markdownToInline('**abc** def *g* <u>hi</u>');
      expect(r.text, 'abc def g hi');
      expect(r.spans, [s(0, 3, b), s(8, 9, i), s(10, 12, u)]);
    });
    test('vòng đi vòng về giữ nguyên (chữ, kể cả ký tự đặc biệt và tiếng Việt/Nhật)', () {
      final cases = <(String, List<StyleSpan>)>[
        ('Họp kế hoạch quý 4', [s(0, 3, b), s(7, 14, i)]),
        ('日本語のテキスト', [s(0, 3, b | u)]),
        ('a*b\\c', [s(0, 5, b)]),
        ('một hai ba bốn', [s(0, 3, b), s(4, 7, b | i), s(8, 10, i), s(11, 14, u)]),
        ('trần', const []),
      ];
      for (final (text, spans) in cases) {
        final md = inlineToMarkdown(text, normalizeSpans(spans, text.length));
        final back = markdownToInline(md);
        expect(back.text, text, reason: md);
        expect(back.spans, normalizeSpans(spans, text.length), reason: md);
      }
    });
    test('dấu không có cặp thì coi là chữ thường', () {
      final r = markdownToInline('giá 5 * 3 và **chưa đóng');
      expect(r.text, 'giá 5 * 3 và **chưa đóng');
      expect(r.spans, isEmpty);
    });
  });
}

List<StyleSpan> normalizeSpans2(List<StyleSpan> v) => normalizeSpans(v, 20);

extension _Let<T> on T {
  R let<R>(R Function(T) f) => f(this);
}
