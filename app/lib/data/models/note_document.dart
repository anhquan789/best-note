/// Loại khối trong nội dung ghi chú. Trùng với mô hình khối của mẫu ghi chú (tiêu đề ghi chú là trường riêng).
enum DocBlockKind { heading, paragraph, task }

class DocBlock {
  const DocBlock({required this.id, required this.kind, this.text = '', this.done = false});
  final String id;
  final DocBlockKind kind;
  final String text;

  /// Chỉ có nghĩa với [DocBlockKind.task].
  final bool done;

  DocBlock copyWith({DocBlockKind? kind, String? text, bool? done}) => DocBlock(id: id, kind: kind ?? this.kind, text: text ?? this.text, done: done ?? this.done);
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
  bool get isEmpty => title.trim().isEmpty && blocks.every((b) => b.text.trim().isEmpty);

  int get taskTotal => blocks.where((b) => b.kind == DocBlockKind.task && b.text.trim().isNotEmpty).length;
  int get taskDone => blocks.where((b) => b.kind == DocBlockKind.task && b.done && b.text.trim().isNotEmpty).length;
}
