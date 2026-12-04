import '../../core/utils/note_table.dart';

/// Loại khối trong nội dung ghi chú. Trùng với mô hình khối của mẫu ghi chú (tiêu đề ghi chú là trường riêng).
/// THỨ TỰ LÀ DỮ LIỆU: chỉ số được lưu trong DB (`note_blocks.kind`), nên chỉ thêm vào CUỐI, không đổi chỗ.
/// [subheading] tiêu đề phụ, [mono] chữ đơn cách (mã), [table] bảng (nội dung ở [DocBlock.cells]).
enum DocBlockKind { heading, paragraph, task, subheading, mono, table }

/// Số màu tô sáng (1..[highlightColors]); 0 = không tô. Màu cụ thể do giao diện lấy từ token.
const highlightColors = 5;

class DocBlock {
  const DocBlock({required this.id, required this.kind, this.text = '', this.done = false, this.highlight = 0, this.cells = const [], this.headerRow = true});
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

  bool get isTable => kind == DocBlockKind.table;

  /// Tiêu đề (cả tiêu đề phụ) dùng cho mục lục, gập/mở mục.
  bool get isHeadingLike => kind == DocBlockKind.heading || kind == DocBlockKind.subheading;

  /// Văn bản thuần của khối để tìm/đếm/xem trước: bảng thì các ô, cách nhau bằng tab và xuống dòng.
  String get plainText => isTable ? tableToText(cells) : text;

  DocBlock copyWith({DocBlockKind? kind, String? text, bool? done, int? highlight, List<List<String>>? cells, bool? headerRow}) =>
      DocBlock(id: id, kind: kind ?? this.kind, text: text ?? this.text, done: done ?? this.done, highlight: highlight ?? this.highlight, cells: cells ?? this.cells, headerRow: headerRow ?? this.headerRow);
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
