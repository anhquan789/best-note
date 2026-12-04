// Gập/mở mục theo tiêu đề (SCR-NOTE-COLLAPSE, Gói WP-03). Logic thuần.

class CollapseBlock {
  const CollapseBlock(this.id, this.text, {this.isHeading = false});
  final String id, text;
  final bool isHeading;
}

/// Một mục: tiêu đề [headingId] và các khối nằm giữa nó với tiêu đề kế tiếp.
class CollapseSection {
  const CollapseSection({required this.headingId, required this.title, required this.bodyIds});
  final String headingId, title;
  final List<String> bodyIds;
}

class CollapseModel {
  const CollapseModel({required this.preface, required this.sections});

  /// Các khối trước tiêu đề đầu tiên: luôn hiện, không gập được.
  final List<String> preface;
  final List<CollapseSection> sections;
}

CollapseModel collapseModelOf(List<CollapseBlock> blocks) => const CollapseModel(preface: [], sections: []);

/// Đảo trạng thái gập của mục [headingId].
Set<String> toggleSection(Set<String> collapsed, String headingId) => collapsed;

Set<String> collapseAll(CollapseModel m) => const {};

Set<String> expandAll() => const {};

/// Bỏ các mã không còn là tiêu đề (tiêu đề bị xóa/đổi thành đoạn) khỏi trạng thái đã lưu.
Set<String> pruneCollapsed(Set<String> collapsed, CollapseModel m) => collapsed;

/// Số khối bị ẩn của mục khi đang gập (0 khi mở).
int hiddenCount(CollapseSection s, Set<String> collapsed) => 0;
