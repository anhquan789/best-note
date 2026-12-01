import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../models/note_template.dart';
import '../repositories/templates_repository.dart';
import '../sync/outbox_recorder.dart';
import 'record_id.dart';

/// Mẫu của team lưu trong Drift (mẫu có sẵn nằm trong mã, không lưu ở đây).
class DriftTemplatesRepository implements TemplatesRepository {
  DriftTemplatesRepository(this.db, {this.actorName = _anon, this.newId = newRecordId, this.outbox});
  static String _anon() => '';
  final AppDatabase db;

  /// Tên người tạo ghi vào mẫu mới. TODO(M1): lấy từ hồ sơ Firebase Auth.
  final String Function() actorName;
  final String Function() newId;
  final OutboxRecorder? outbox;

  @override
  Future<List<NoteTemplate>> load() => db.templates.all();

  @override
  Future<NoteTemplate> create(String name, List<TemplateBlock> blocks) async {
    final t = NoteTemplate(id: newId(), name: name, description: 'Mẫu của team.', icon: 'star', colorIndex: 3, blocks: blocks, custom: true, createdBy: actorName());
    await db.templates.insert(t);
    return t;
  }

  @override
  Future<void> rename(String id, String name) => db.templates.rename(id, name);

  @override
  Future<void> delete(String id) async {
    await db.templates.delete(id);
  }

  @override
  Future<void> restore(NoteTemplate template, {required int index}) => db.transaction(() async {
        await db.templates.insert(template);
        final ids = [for (final t in await db.templates.all()) t.id]..remove(template.id);
        ids.insert(index.clamp(0, ids.length), template.id);
        for (var i = 0; i < ids.length; i++) {
          await (db.update(db.templateRows)..where((r) => r.id.equals(ids[i]))).write(TemplateRowsCompanion(position: Value(i)));
        }
      });
}
