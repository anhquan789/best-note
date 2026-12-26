import '../db/app_database.dart';
import '../models/note_document.dart';
import '../repositories/folders_repository.dart';
import '../repositories/note_actions_repository.dart';
import '../repositories/note_documents_repository.dart';
import '../repositories/tags_repository.dart';
import 'note_import.dart';

/// Kết quả một lượt nhập, đủ để hoàn tác.
class ImportResult {
  const ImportResult({required this.noteIds, required this.createdTagIds, this.createdFolderIds = const []});
  final List<String> noteIds, createdTagIds, createdFolderIds;
}

/// Tạo ghi chú MỚI từ bản xem trước (không bao giờ ghi đè), qua repository của app nên được xếp hàng đồng bộ như thường.
class NoteImporter {
  NoteImporter({required this.db, required this.documents, required this.actions, required this.tags, required this.folders, required this.newId});
  final AppDatabase db;
  final NoteDocumentsRepository documents;
  final NoteActionsRepository actions;
  final TagsRepository tags;
  final FoldersRepository folders;
  final String Function() newId;

  /// Số thư mục sẽ được tạo mới nếu nhập [preview] (hiện ở màn xem trước).
  Future<int> newFolderCount(ImportPreview preview) async {
    final have = {for (final f in await folders.load()) f.name.trim().toLowerCase()};
    return {for (final n in preview.notes) if (n.folder != null) n.folder!.name.toLowerCase()}.difference(have).length;
  }

  /// Một giao dịch: lỗi giữa chừng thì không tạo gì. Thẻ trùng tên (không phân biệt hoa thường) thì dùng thẻ đang có.
  Future<ImportResult> run(ImportPreview preview) => db.transaction(() async {
        final byName = {for (final t in await tags.load()) t.name.toLowerCase(): t.id};
        final folderByName = {for (final f in await folders.load()) f.name.trim().toLowerCase(): f.id};
        final noteIds = <String>[], createdTags = <String>[], createdFolders = <String>[];
        for (final n in preview.notes) {
          final tagIds = <String>[];
          for (final tag in n.tags) {
            var id = byName[tag.name.toLowerCase()];
            if (id == null) {
              id = (await tags.create(tag.name, tag.colorIndex)).id;
              byName[tag.name.toLowerCase()] = id;
              createdTags.add(id);
            }
            tagIds.add(id);
          }
          var folderId = '';
          if (n.folder case final folder?) {
            var id = folderByName[folder.name.toLowerCase()];
            if (id == null) {
              id = (await folders.create(folder.name, folder.colorIndex)).id;
              folderByName[folder.name.toLowerCase()] = id;
              createdFolders.add(id);
            }
            folderId = id;
          }
          final doc = await documents.create(NoteDocument(id: '', title: n.title, folderId: folderId, blocks: [for (final b in n.blocks) b.withId(newId())]));
          if (n.colorIndex != 0 || n.icon.isNotEmpty) await actions.setStyle(doc.id, colorIndex: n.colorIndex, icon: n.icon);
          if (tagIds.isNotEmpty) await actions.setTags(doc.id, tagIds);
          noteIds.add(doc.id);
        }
        return ImportResult(noteIds: noteIds, createdTagIds: createdTags, createdFolderIds: createdFolders);
      });

  /// Đưa đúng những ghi chú vừa nhập vào thùng rác (khôi phục được nếu bấm nhầm); gỡ thẻ và thư mục do lượt nhập tạo mà không ghi chú nào khác dùng.
  Future<void> undo(ImportResult result) => db.transaction(() async {
        for (final id in result.noteIds) {
          await actions.trash(id);
        }
        final used = {for (final n in await db.notes.listActive()) ...n.tagIds};
        for (final id in result.createdTagIds) {
          if (!used.contains(id)) await tags.delete(id);
        }
        // Ghi chú khác đã vào thư mục mới (kể cả đang ở thùng rác) thì giữ thư mục để khôi phục không mất chỗ.
        final imported = result.noteIds.toSet();
        final occupied = {for (final n in [...await db.notes.listActive(), ...await db.notes.listTrashed()]) if (!imported.contains(n.id)) n.doc.folderId};
        for (final id in result.createdFolderIds) {
          if (!occupied.contains(id)) await folders.delete(id, notesToTrash: false);
        }
      });
}
