
import '../db/app_database.dart';
import '../models/tag.dart';
import '../repositories/tags_repository.dart';
import '../db/outbox_op.dart';
import '../sync/outbox_recorder.dart';
import '../sync/payloads.dart';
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
  Future<Tag> create(String name, int colorIndex) => db.transaction(() async {
        final t = Tag(id: newId(), name: name, colorIndex: colorIndex, count: 0);
        await db.tags.insert(t);
        await outbox?.record(entity: 'tag', entityId: t.id, kind: OutboxKind.create, payload: tagPayload(t), baseRevision: -1);
        return t;
      });

  @override
  Future<void> update(String id, {required String name, required int colorIndex}) => db.transaction(() async {
        if (!(await db.tags.all()).any((t) => t.id == id)) return;
        await db.tags.update(id, name: name, colorIndex: colorIndex);
        await outbox?.record(entity: 'tag', entityId: id, kind: OutboxKind.update, payload: tagPayload(Tag(id: id, name: name, colorIndex: colorIndex, count: 0)), baseRevision: -1);
      });

  @override
  Future<void> delete(String id) => db.transaction(() async {
        if (await db.tags.delete(id) == 0) return;
        await outbox?.record(entity: 'tag', entityId: id, kind: OutboxKind.delete, payload: const {}, baseRevision: -1);
      });

  @override
  Future<void> merge(String fromId, String toId) => db.transaction(() async {
        if (!(await db.tags.all()).any((t) => t.id == fromId)) return;
        // Ghi chú đã có thẻ đích thì bỏ liên kết cũ (tránh trùng khóa), còn lại chuyển sang thẻ đích.
        await db.customStatement(
          'UPDATE OR IGNORE note_tags SET tag_id = ? WHERE tag_id = ?',
          [toId, fromId],
        );
        await db.tags.delete(fromId);
        await outbox?.record(entity: 'tag', entityId: fromId, kind: OutboxKind.delete, payload: {'mergeInto': toId}, baseRevision: -1);
      });
}
