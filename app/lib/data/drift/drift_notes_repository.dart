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
  DriftNotesRepository(this.db, {this.meId = '', this.peers});
  final AppDatabase db;

  /// Thành viên của không gian chung (nằm trên máy chủ, không có ở bảng thành viên trên máy). Không đọc được (mất mạng) thì chỉ dùng bảng trên máy.
  final Future<List<Member>> Function()? peers;

  /// Mã người đang dùng app: ghi chú của mình luôn hiện là "Bạn" (hoặc tên đã đặt), kể cả khi bảng thành viên chưa có mình.
  final String meId;

  static const _previewMax = 140;

  @override
  Future<NotesSnapshot> loadNotes() async {
    final records = await db.notes.listActive();
    final members = {for (final m in await db.members.all()) m.id: m};
    try {
      for (final m in await peers?.call() ?? const <Member>[]) {
        if (m.id != meId) members[m.id] = m;
      }
    } catch (_) {
      // Không có mạng: giữ bản trên máy, danh sách vẫn phải mở được.
    }
    return NotesSnapshot(notes: [for (final r in records) _item(r, members[r.authorId])]);
  }

  NoteUser _by(String authorId, Member? author) {
    final mine = meId.isNotEmpty && authorId == meId;
    if (author != null && !(mine && author.name.trim().isEmpty)) return NoteUser(author.name, author.initial, author.colorIndex);
    return mine ? const NoteUser.me() : const NoteUser.former();
  }

  NoteItem _item(NoteRecord r, Member? author) => NoteItem(
        id: r.id,
        title: r.doc.title,
        preview: _preview(r),
        pinned: r.pinned,
        folderId: r.doc.folderId,
        tagIds: r.tagIds,
        by: _by(r.authorId, author),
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
