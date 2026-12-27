import 'inline_spans.dart';
import 'long_doc.dart';

/// Q326: một lần dán đưa vào từ chừng này lần xuống dòng trở lên thì tách khối (bằng ngưỡng ghi chú dài, để được dựng lười).
bool isHugePaste(String before, String after) => _newlines(after) - _newlines(before) >= longDocMinBlocks - 1;

int _newlines(String s) {
  var n = 0;
  for (var i = s.indexOf('\n'); i >= 0; i = s.indexOf('\n', i + 1)) {
    n++;
  }
  return n;
}

/// Tách [text] theo dòng: mỗi đoạn bắt đầu ở một dòng có chữ, các dòng trống đi theo đoạn đứng trước. Nối các đoạn bằng `\n` được đúng [text].
/// Định dạng [spans] được cắt theo đoạn.
List<({String text, List<StyleSpan> spans})> splitPasted(String text, List<StyleSpan> spans) {
  final starts = <int>[0];
  for (var i = text.indexOf('\n'); i >= 0; i = text.indexOf('\n', i + 1)) {
    if (i + 1 < text.length && text[i + 1] != '\n') starts.add(i + 1);
  }
  return [
    for (var k = 0; k < starts.length; k++) _part(text, spans, starts[k], k + 1 < starts.length ? starts[k + 1] - 1 : text.length),
  ];
}

({String text, List<StyleSpan> spans}) _part(String text, List<StyleSpan> spans, int from, int to) => (
      text: text.substring(from, to),
      spans: [
        for (final s in spans)
          if (s.start < to && s.end > from) StyleSpan((s.start < from ? from : s.start) - from, (s.end > to ? to : s.end) - from, s.flags),
      ],
    );
