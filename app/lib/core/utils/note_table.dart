// Bảng trong ghi chú (SCR-NOTE-TABLE, Gói WP-04). Logic thuần: thêm/xóa hàng cột, giới hạn, mã hóa lưu trữ, văn bản và Markdown.
import 'dart:convert';

const tableMaxCols = 6;
const tableMaxRows = 20;

typedef TableCells = List<List<String>>;

int _clamp(int v, int lo, int hi) => v < lo ? lo : (v > hi ? hi : v);

TableCells _copy(TableCells c) => [for (final r in c) [...r]];

/// Bảng trống [rows] × [cols] (mặc định 3 × 3), kẹp trong 1..giới hạn.
TableCells newTable({int rows = 3, int cols = 3}) {
  final r = _clamp(rows, 1, tableMaxRows), c = _clamp(cols, 1, tableMaxCols);
  return [for (var i = 0; i < r; i++) List<String>.filled(c, '')];
}

int _width(TableCells c) => c.isEmpty ? 0 : c.first.length;

/// Chèn một hàng trống SAU hàng [after] (kẹp vào khoảng hợp lệ); null khi đã đủ [tableMaxRows].
TableCells? addRow(TableCells cells, int after) {
  if (cells.length >= tableMaxRows) return null;
  final at = _clamp(after, 0, cells.isEmpty ? 0 : cells.length - 1) + 1;
  final out = _copy(cells)..insert(at, List<String>.filled(_width(cells), ''));
  return out;
}

/// Chèn một cột trống SAU cột [after]; null khi đã đủ [tableMaxCols].
TableCells? addCol(TableCells cells, int after) {
  if (_width(cells) >= tableMaxCols) return null;
  final at = _clamp(after, 0, _width(cells) - 1) + 1;
  return [for (final r in cells) [...r]..insert(at, '')];
}

/// Xóa hàng [at] (kẹp vào khoảng hợp lệ); null khi bảng chỉ còn một hàng.
TableCells? deleteRow(TableCells cells, int at) {
  if (cells.length <= 1) return null;
  return _copy(cells)..removeAt(_clamp(at, 0, cells.length - 1));
}

/// Xóa cột [at]; null khi bảng chỉ còn một cột.
TableCells? deleteCol(TableCells cells, int at) {
  if (_width(cells) <= 1) return null;
  final i = _clamp(at, 0, _width(cells) - 1);
  return [for (final r in cells) [...r]..removeAt(i)];
}

/// Đặt giá trị một ô; ô ngoài bảng thì trả bảng nguyên vẹn.
TableCells setCell(TableCells cells, int row, int col, String value) {
  if (row < 0 || row >= cells.length || col < 0 || col >= cells[row].length) return cells;
  final out = _copy(cells);
  out[row][col] = value;
  return out;
}

/// Mã hóa để lưu (JSON `{"h": hàng tiêu đề, "c": ô}`). [decodeTable] đọc lại.
String encodeTable(TableCells cells, {bool header = true}) => jsonEncode({'h': header, 'c': cells});

/// Chuẩn hóa ô đọc từ JSON bất kỳ (payload đồng bộ, DB; mảng hoặc chuỗi JSON của mảng): sai kiểu/thiếu/rỗng về bảng 1 × 1 trống, hàng ngắn được bù ô trống,
/// giá trị không phải chuỗi thành chuỗi rỗng, vượt giới hạn bị cắt. Luôn trả bảng hình chữ nhật ít nhất 1 × 1.
TableCells tableCellsFromJson(Object? raw) {
  TableCells empty() => [
        ['']
      ];
  if (raw is String) {
    // Máy chủ lưu ô thành chuỗi JSON (Firestore không nhận mảng lồng).
    try {
      raw = jsonDecode(raw);
    } catch (_) {
      return empty();
    }
  }
  if (raw is! List) return empty();
  final rows = <List<String>>[];
  for (final r in raw.take(tableMaxRows)) {
    if (r is! List) continue;
    rows.add([for (final v in r.take(tableMaxCols)) v is String ? v : '']);
  }
  final width = rows.fold<int>(0, (m, r) => r.length > m ? r.length : m);
  if (rows.isEmpty || width == 0) return empty();
  return [for (final r in rows) [...r, ...List<String>.filled(width - r.length, '')]];
}

/// Đọc lại; dữ liệu hỏng/thiếu không làm sập (xem [tableCellsFromJson]); cờ hàng tiêu đề mặc định true.
({TableCells cells, bool header}) decodeTable(String body) {
  Object? json;
  try {
    json = jsonDecode(body);
  } catch (_) {
    return (cells: tableCellsFromJson(null), header: true);
  }
  if (json is! Map) return (cells: tableCellsFromJson(null), header: true);
  return (cells: tableCellsFromJson(json['c']), header: json['h'] is bool ? json['h'] as bool : true);
}

/// Các ô, cách nhau bằng tab, mỗi hàng một dòng.
String tableToText(TableCells cells) => cells.map((r) => r.join('\t')).join('\n');

String _mdCell(String v) => v.replaceAll(RegExp(r'\s*[\r\n]+\s*'), ' ').replaceAll('|', r'\|').trim();

/// Bảng Markdown (`| a | b |`, dòng phân cách sau hàng đầu); `|` trong ô được thoát, xuống dòng đổi thành khoảng trắng.
/// Markdown luôn cần hàng tiêu đề: khi [header] sai thì chèn một hàng trống làm tiêu đề.
String tableToMarkdown(TableCells cells, {bool header = true}) {
  if (cells.isEmpty) return '';
  final w = _width(cells);
  String line(List<String> r) => '| ${r.map(_mdCell).join(' | ')} |';
  final head = header ? line(cells.first) : '| ${List.filled(w, ' ').join(' | ')} |';
  final body = header ? cells.skip(1) : cells;
  return [head, '| ${List.filled(w, '---').join(' | ')} |', for (final r in body) line(r)].join('\n');
}
