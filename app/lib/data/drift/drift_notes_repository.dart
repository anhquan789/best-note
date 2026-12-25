import '../db/app_database.dart';
import '../db/note_record.dart';
import '../models/member.dart';
import '../models/note.dart';
import '../repositories/notes_repository.dart';

/// Danh sách ghi chú đọc từ Drift. Giờ qua [now], múi giờ người xem qua [timeZone].
class DriftNotesRepository implements NotesRepository {
  DriftNotesRepository(this.db, {required this.now, required this.timeZone});
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() timeZone;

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

  static String _preview(NoteRecord r) {
    final text = r.doc.blocks.map((b) => b.plainText.replaceAll(RegExp(r'\s+'), ' ').trim()).where((t) => t.isNotEmpty).join(' ');
    final runes = text.runes.toList();
    return runes.length <= _previewMax ? text : '${String.fromCharCodes(runes.take(_previewMax))}…';
  }
}
