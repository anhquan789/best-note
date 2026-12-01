import '../models/note_document.dart';
import 'doc_diff.dart';

/// Một phiên bản đã chụp của ghi chú. [restoredFromId] khác null khi phiên bản này được tạo bằng cách khôi phục một phiên bản cũ.
class DocVersion {
  const DocVersion({required this.id, required this.createdAt, required this.authorId, required this.doc, this.restoredFromId});
  final String id, authorId;
  final DateTime createdAt;
  final NoteDocument doc;
  final String? restoredFromId;
}

int _byTime(DocVersion a, DocVersion b) {
  final c = a.createdAt.compareTo(b.createdAt);
  return c != 0 ? c : a.id.compareTo(b.id);
}

DocVersion? latestVersion(List<DocVersion> history) => history.isEmpty ? null : ([...history]..sort(_byTime)).last;

/// Mới nhất lên đầu; hòa thời gian thì theo id tăng dần để thứ tự ổn định.
List<DocVersion> newestFirst(List<DocVersion> history) {
  final byTimeDesc = [...history]..sort((a, b) {
      final c = b.createdAt.compareTo(a.createdAt);
      return c != 0 ? c : a.id.compareTo(b.id);
    });
  return byTimeDesc;
}

/// Khôi phục = TẠO phiên bản mới mang nội dung của phiên bản cũ (revision tăng tiếp từ lớn nhất hiện có), KHÔNG ghi đè hay xóa lịch sử.
/// Trả về null nếu không có phiên bản [versionId]. Không sửa [history] gốc.
({List<DocVersion> history, DocVersion restored})? restoreVersion(List<DocVersion> history, String versionId, {required DateTime now, required String Function() newId, required String actorId}) {
  final src = history.where((v) => v.id == versionId).firstOrNull;
  if (src == null) return null;
  final maxRevision = history.map((v) => v.doc.revision).reduce((a, b) => a > b ? a : b);
  final restored = DocVersion(
    id: newId(),
    createdAt: now.toUtc(),
    authorId: actorId,
    doc: src.doc.copyWith(blocks: List.of(src.doc.blocks), revision: maxRevision + 1),
    restoredFromId: src.id,
  );
  return (history: [...history, restored], restored: restored);
}

/// So hai phiên bản, luôn từ bản CŨ hơn tới bản MỚI hơn bất kể thứ tự đối số. Null nếu thiếu phiên bản.
DocDiff? compareVersions(List<DocVersion> history, String aId, String bId) {
  final a = history.where((v) => v.id == aId).firstOrNull, b = history.where((v) => v.id == bId).firstOrNull;
  if (a == null || b == null) return null;
  final (older, newer) = _byTime(a, b) <= 0 ? (a, b) : (b, a);
  return diffDocuments(older.doc, newer.doc);
}
