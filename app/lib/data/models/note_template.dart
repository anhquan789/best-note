/// Loại khối trong nội dung mẫu: tiêu đề ghi chú, tiêu đề mục, đoạn văn, công việc (ô tích).
enum TemplateBlockKind { title, heading, paragraph, task }

class TemplateBlock {
  const TemplateBlock(this.kind, this.text);
  final TemplateBlockKind kind;
  final String text;
}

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
