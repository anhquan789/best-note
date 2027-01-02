import 'dart:convert';

import '../../core/utils/inline_spans.dart';
import '../../core/utils/note_table.dart';
import 'note_document.dart';

/// Loại khối trong nội dung mẫu: tiêu đề ghi chú, tiêu đề mục, đoạn văn, công việc (ô tích).
enum TemplateBlockKind { title, heading, paragraph, task }

/// Một khối của mẫu. [kind] luôn là một trong bốn loại để bản app cũ đọc được; kiểu khối thật và định dạng (Q270) nằm ở các trường phụ,
/// bản cũ bỏ qua và thấy đoạn văn.
class TemplateBlock {
  const TemplateBlock(this.kind, this.text, {this.style, this.spans = const [], this.highlight = 0, this.cells = const [], this.headerRow = true});
  final TemplateBlockKind kind;
  final String text;

  /// Kiểu khối của ghi chú khi [kind] không diễn đạt được (tiêu đề phụ, đơn cách, bảng).
  final DocBlockKind? style;
  final List<StyleSpan> spans;
  final int highlight;
  final List<List<String>> cells;
  final bool headerRow;

  /// Trường phụ để lưu/gửi; rỗng với khối thường.
  Map<String, Object?> get extras => {
        'style': ?style?.name,
        if (spans.isNotEmpty) 'spans': encodeSpans(spans),
        if (highlight != 0) 'highlight': highlight,
        if (cells.isNotEmpty) ...{'cells': jsonEncode(cells), 'headerRow': headerRow},
      };

  /// Đọc từ dạng gửi `{kind, text, ...extras}`. Loại lạ thì coi là đoạn văn; trường phụ hỏng thì bỏ.
  factory TemplateBlock.fromWire(Map<Object?, Object?> m, {TemplateBlockKind? kind}) {
    final text = m['text'] is String ? m['text']! as String : '';
    Object? raw;
    if (m['cells'] is String) {
      try {
        raw = jsonDecode(m['cells']! as String);
      } catch (_) {}
    }
    // Ô hỏng hoặc rỗng thì bỏ bảng, giữ chữ; hàng lệch cột được bù cho đều.
    final cells = raw is List && raw.any((r) => r is List && r.isNotEmpty) ? tableCellsFromJson(raw) : const <List<String>>[];
    final style = DocBlockKind.values.asNameMap()[m['style']];
    final highlight = m['highlight'];
    return TemplateBlock(
      kind ?? TemplateBlockKind.values.asNameMap()[m['kind']] ?? TemplateBlockKind.paragraph,
      text,
      style: style == DocBlockKind.table && cells.isEmpty ? null : style,
      spans: m['spans'] is String ? decodeSpans(m['spans']! as String, text.length) : const [],
      highlight: highlight is int ? highlight.clamp(0, highlightColors) : 0,
      cells: cells,
      headerRow: m['headerRow'] != false,
    );
  }

  /// Khối ghi chú mới từ mẫu (việc luôn chưa xong).
  DocBlock toDocBlock(String id) {
    final k = style ?? switch (kind) { TemplateBlockKind.heading => DocBlockKind.heading, TemplateBlockKind.task => DocBlockKind.task, _ => DocBlockKind.paragraph };
    return DocBlock(id: id, kind: k, text: k == DocBlockKind.table ? '' : text, spans: spans, highlight: highlight, cells: cells, headerRow: headerRow);
  }

  bool sameAs(TemplateBlock o) => kind == o.kind && text == o.text && jsonEncode(extras) == jsonEncode(o.extras);
}

/// Nội dung mẫu từ ghi chú đang mở: tiêu đề + các khối, giữ định dạng. Đính kèm, bình luận, người được giao không nằm trong khối nên không theo.
List<TemplateBlock> templateBlocksOf(NoteDocument doc) => [
      if (doc.title.trim().isNotEmpty) TemplateBlock(TemplateBlockKind.title, doc.title.trim()),
      for (final b in doc.blocks)
        switch (b.kind) {
          DocBlockKind.heading => TemplateBlock(TemplateBlockKind.heading, b.text, spans: b.spans, highlight: b.highlight),
          DocBlockKind.task => TemplateBlock(TemplateBlockKind.task, b.text, spans: b.spans, highlight: b.highlight),
          DocBlockKind.paragraph => TemplateBlock(TemplateBlockKind.paragraph, b.text, spans: b.spans, highlight: b.highlight),
          DocBlockKind.subheading => TemplateBlock(TemplateBlockKind.heading, b.text, style: b.kind, spans: b.spans, highlight: b.highlight),
          DocBlockKind.mono => TemplateBlock(TemplateBlockKind.paragraph, b.text, style: b.kind, spans: b.spans, highlight: b.highlight),
          // Chữ của bảng để bản cũ và màn xem trước vẫn thấy nội dung.
          DocBlockKind.table => TemplateBlock(TemplateBlockKind.paragraph, b.plainText, style: b.kind, cells: b.cells, headerRow: b.headerRow),
        },
    ];

/// Mẫu ghi chú. Mẫu có sẵn (`custom == false`) chỉ đọc; mẫu của team do người dùng lưu, có thể đổi tên và xóa.
class NoteTemplate {
  const NoteTemplate({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.colorIndex,
    required this.blocks,
    this.custom = false,
    this.createdBy = '',
  });
  final String id, name, description, icon, createdBy;
  final int colorIndex;
  final List<TemplateBlock> blocks;
  final bool custom;

  NoteTemplate copyWith({String? name}) => NoteTemplate(
        id: id,
        name: name ?? this.name,
        description: description,
        icon: icon,
        colorIndex: colorIndex,
        blocks: blocks,
        custom: custom,
        createdBy: createdBy,
      );
}
