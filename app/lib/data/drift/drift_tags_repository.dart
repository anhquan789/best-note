
import '../db/app_database.dart';
import '../models/tag.dart';
import '../repositories/tags_repository.dart';
import '../sync/outbox_recorder.dart';
import 'record_id.dart';

/// Thẻ lưu trong Drift; id sinh bởi [newId].
class DriftTagsRepository implements TagsRepository {
  DriftTagsRepository(this.db, {this.newId = newRecordId, this.outbox});
  final AppDatabase db;
  final String Function() newId;
  final OutboxRecorder? outbox;

  @override
  Future<List<Tag>> load() => db.tags.all();

  @override
  Future<Tag> create(String name, int colorIndex) async {
    final t = Tag(id: newId(), name: name, colorIndex: colorIndex, count: 0);
    await db.tags.insert(t);
    return t;
  }

  @override
  Future<void> update(String id, {required String name, required int colorIndex}) => db.tags.update(id, name: name, colorIndex: colorIndex);

  @override
  Future<void> delete(String id) async {
    await db.tags.delete(id);
  }

  @override
  Future<void> merge(String fromId, String toId) => db.transaction(() async {
        // Ghi chú đã có thẻ đích thì bỏ liên kết cũ (tránh trùng khóa), còn lại chuyển sang thẻ đích.
        await db.customStatement(
          'UPDATE OR IGNORE note_tags SET tag_id = ? WHERE tag_id = ?',
          [toId, fromId],
        );
        await db.tags.delete(fromId);
      });
}
