import '../db/app_database.dart';
import '../db/note_record.dart';
import '../models/member.dart';
import '../models/note.dart';
import '../models/note_document.dart';
import '../repositories/notes_repository.dart';

/// Toàn văn để xem trước và tìm kiếm: mỗi khối một đoạn, gộp khoảng trắng.
String noteBodyText(NoteDocument doc) => doc.blocks.map(_blockText).where((t) => t.isNotEmpty).join(' ');

final _spaces = RegExp(r'\s+');
String _blockText(DocBlock b) => b.plainText.replaceAll(_spaces, ' ').trim();

/// Danh sách ghi chú đọc từ Drift. Nhãn giờ tính lúc vẽ (`NoteItem.timeAt`).
class DriftNotesRepository implements NotesRepository {
  DriftNotesRepository(this.db);
  final AppDatabase db;

  static const _previewMax = 140;

  @override
  Future<NotesSnapshot> loadNotes() async {
    final records = await db.notes.listActive();
    final members = {for (final m in await db.members.all()) m.id: m};
    return NotesSnapshot(notes: [for (final r in records) _item(r, members[r.authorId])]);
  }

  NoteItem _item(NoteRecord r, Member? author) => NoteItem(
        id: r.id,
        title: r.doc.title,
        preview: _preview(r),
        pinned: r.pinned,
        folderId: r.doc.folderId,
        tagIds: r.tagIds,
        by: author == null ? const NoteUser.former() : NoteUser(author.name, author.initial, author.colorIndex),
        // Hiện diện cộng tác chỉ có khi online (A3/M1).
        collab: 0,
        colorIndex: r.colorIndex,
        icon: r.icon,
        updatedAtUtc: r.updatedAt,
        hasChecklist: r.doc.taskTotal > 0,
      );

  /// Chỉ ghép đủ khối để biết đoạn xem trước: ghép cả ghi chú rồi mới cắt làm danh sách chậm theo độ dài mọi ghi chú (Q288).
  static String _preview(NoteRecord r) {
    final buffer = StringBuffer();
    var length = 0;
    for (final block in r.doc.blocks) {
      final part = _blockText(block);
      if (part.isEmpty) continue;
      if (length > 0) {
        buffer.write(' ');
        length++;
      }
      buffer.write(part);
      length += part.runes.length;
      if (length > _previewMax) break;
    }
    final text = buffer.toString();
    final runes = text.runes.toList();
    return runes.length <= _previewMax ? text : '${String.fromCharCodes(runes.take(_previewMax))}…';
  }
}
