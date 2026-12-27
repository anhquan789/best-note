import 'dart:convert';

import '../../core/utils/inline_spans.dart';
import '../../core/utils/note_find.dart' show FindBlock;
import '../../core/utils/note_table.dart';

/// Loại khối trong nội dung ghi chú. Trùng với mô hình khối của mẫu ghi chú (tiêu đề ghi chú là trường riêng).
/// THỨ TỰ LÀ DỮ LIỆU: chỉ số được lưu trong DB (`note_blocks.kind`), nên chỉ thêm vào CUỐI, không đổi chỗ.
/// [subheading] tiêu đề phụ, [mono] chữ đơn cách (mã), [table] bảng (nội dung ở [DocBlock.cells]).
enum DocBlockKind { heading, paragraph, task, subheading, mono, table }

/// Số màu tô sáng (1..[highlightColors]); 0 = không tô. Màu cụ thể do giao diện lấy từ token.
const highlightColors = 5;

class DocBlock {
  const DocBlock({required this.id, required this.kind, this.text = '', this.done = false, this.highlight = 0, this.cells = const [], this.headerRow = true, this.spans = const [], this.foreign});
  final String id;
  final DocBlockKind kind;

  /// Rỗng với [DocBlockKind.table] (nội dung bảng ở [cells]).
  final String text;

  /// Chỉ có nghĩa với [DocBlockKind.task].
  final bool done;

  /// Màu tô sáng cả khối (0 = không, 1..[highlightColors]). Không áp dụng cho bảng.
  final int highlight;

  /// Ô của bảng theo hàng; chỉ dùng với [DocBlockKind.table] (hình chữ nhật, tối đa [tableMaxRows] × [tableMaxCols]).
  final List<List<String>> cells;

  /// Bảng: hàng đầu là hàng tiêu đề.
  final bool headerRow;

  /// Định dạng chữ trong dòng (đậm, nghiêng, gạch chân) trên [text]; rỗng với ghi chú cũ và với bảng. Luôn ở dạng chuẩn ([normalizeSpans]).
  final List<StyleSpan> spans;

  /// Khối do bản app mới hơn ghi (kiểu chưa biết): giữ NGUYÊN mọi trường để lưu và gửi lại không mất (Q328). Trong trình soạn chỉ đọc;
  /// [kind] là đoạn văn, [text] là chữ của nó nếu có.
  final Map<String, Object?>? foreign;

  bool get isForeign => foreign != null;

  bool get isTable => kind == DocBlockKind.table;

  /// Tiêu đề (cả tiêu đề phụ) dùng cho mục lục, gập/mở mục.
  bool get isHeadingLike => kind == DocBlockKind.heading || kind == DocBlockKind.subheading;

  /// Văn bản thuần của khối để tìm/đếm/xem trước: bảng thì các ô, cách nhau bằng tab và xuống dòng.
  String get plainText => isTable ? tableToText(cells) : text;

  /// Cùng khối với id khác (đổi id khi gộp hai bản trùng id) mà không mất kiểu, tô sáng, bảng.
  DocBlock withId(String newId) => DocBlock(id: newId, kind: kind, text: text, done: done, highlight: highlight, cells: cells, headerRow: headerRow, spans: spans, foreign: foreign);

  /// Cùng nội dung và định dạng (bỏ qua id): kiểu, chữ, việc xong, tô sáng, bảng (ô, hàng tiêu đề).
  bool sameContentAs(DocBlock o) {
    if (kind != o.kind || text != o.text || done != o.done || highlight != o.highlight || headerRow != o.headerRow || cells.length != o.cells.length || !_sameSpans(spans, o.spans) || encodeForeignBlock(foreign) != encodeForeignBlock(o.foreign)) return false;
    for (var r = 0; r < cells.length; r++) {
      if (cells[r].length != o.cells[r].length) return false;
      for (var c = 0; c < cells[r].length; c++) {
        if (cells[r][c] != o.cells[r][c]) return false;
      }
    }
    return true;
  }

  /// Đổi chữ mà không nêu [spans] thì định dạng cũ được cắt cho vừa chữ mới (không bao giờ vượt độ dài chữ).
  DocBlock copyWith({DocBlockKind? kind, String? text, bool? done, int? highlight, List<List<String>>? cells, bool? headerRow, List<StyleSpan>? spans}) {
    final newText = text ?? this.text;
    return DocBlock(
      id: id,
      kind: kind ?? this.kind,
      text: newText,
      done: done ?? this.done,
      highlight: highlight ?? this.highlight,
      cells: cells ?? this.cells,
      headerRow: headerRow ?? this.headerRow,
      spans: spans ?? (newText == this.text ? this.spans : normalizeSpans(this.spans, newText.length)),
      foreign: foreign,
    );
  }
}

/// JSON của [DocBlock.foreign] (rỗng khi không có). Giá trị JSON không chứa được (mốc giờ từ máy chủ) thành chuỗi.
String encodeForeignBlock(Map<String, Object?>? m) => m == null ? '' : jsonEncode(m, toEncodable: (v) => v is DateTime ? v.toUtc().toIso8601String() : '$v');

bool _sameSpans(List<StyleSpan> a, List<StyleSpan> b) {
  if (a.length != b.length) return false;
  for (var i = 0; i < a.length; i++) {
    if (a[i] != b[i]) return false;
  }
  return true;
}


/// Tài liệu ghi chú: tiêu đề + danh sách khối. M3: nội dung đồng bộ bằng Yjs (docs/ARCHITECTURE.md mục 5);
/// mô hình khối này là lớp trình bày/lưu cục bộ, giữ nguyên khi đổi thư viện soạn thảo.
class NoteDocument {
  const NoteDocument({required this.id, required this.title, required this.blocks, this.folderId = '', this.revision = 0});

  /// Rỗng khi ghi chú mới chưa được lưu lần nào.
  final String id;
  final String title, folderId;
  final List<DocBlock> blocks;

  /// Số phiên bản do máy chủ/kho cục bộ cấp; `save` với revision cũ bị coi là xung đột (không ghi đè im lặng).
  /// M3: Yjs gộp được thay đổi đồng thời nên hợp đồng này sẽ đổi.
  final int revision;

  NoteDocument copyWith({String? id, String? title, List<DocBlock>? blocks, String? folderId, int? revision}) =>
      NoteDocument(id: id ?? this.id, title: title ?? this.title, blocks: blocks ?? this.blocks, folderId: folderId ?? this.folderId, revision: revision ?? this.revision);

  /// Ghi chú mới chưa gõ gì: không được lưu (prototype `note-new`).
  bool get isEmpty => title.trim().isEmpty && blocks.every((b) => b.plainText.trim().isEmpty);

  int get taskTotal => blocks.where((b) => b.kind == DocBlockKind.task && b.text.trim().isNotEmpty).length;
  int get taskDone => blocks.where((b) => b.kind == DocBlockKind.task && b.done && b.text.trim().isNotEmpty).length;
}

/// Chữ để tìm trong ghi chú theo thứ tự đọc: khối chữ, rồi các ô bảng theo hàng và cột (SCR-NOTE-FIND).
List<FindBlock> findBlocksOf(NoteDocument doc) => [
      for (final b in doc.blocks)
        if (b.isTable)
          for (var r = 0; r < b.cells.length; r++)
            for (var c = 0; c < b.cells[r].length; c++) FindBlock(b.id, b.cells[r][c], row: r, col: c)
        else
          FindBlock(b.id, b.text),
    ];
