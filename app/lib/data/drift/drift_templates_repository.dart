import '../models/stored_texts.dart';
import 'package:drift/drift.dart';

import '../db/app_database.dart';
import '../models/note_template.dart';
import '../repositories/templates_repository.dart';
import '../db/outbox_op.dart';
import '../sync/outbox_recorder.dart';
import '../sync/payloads.dart';
import 'record_id.dart';

/// Mẫu của team lưu trong Drift (mẫu có sẵn nằm trong mã, không lưu ở đây).
class DriftTemplatesRepository implements TemplatesRepository, TemplateStyler {
  DriftTemplatesRepository(this.db, {this.actorName = _anon, this.newId = newRecordId, this.outbox, StoredTexts Function()? texts}) : texts = texts ?? (() => StoredTexts.vi);
  static String _anon() => '';
  final AppDatabase db;

  /// MÃ người tạo ghi vào mẫu mới (rỗng khi chưa đăng nhập); không phải tên hiển thị.
  final String Function() actorName;

  /// Chữ lưu theo ngôn ngữ lúc tạo mẫu (mặc định tiếng Việt).
  final StoredTexts Function() texts;
  final String Function() newId;
  final OutboxRecorder? outbox;

  @override
  Future<List<NoteTemplate>> load() => db.templates.all();

  @override
  Future<NoteTemplate> create(String name, List<TemplateBlock> blocks) => db.transaction(() async {
        final t = NoteTemplate(id: newId(), name: name, description: texts().teamTemplateDescription, icon: 'star', colorIndex: 3, blocks: blocks, custom: true, createdBy: actorName());
        await db.templates.insert(t);
        await outbox?.record(entity: 'template', entityId: t.id, kind: OutboxKind.create, payload: templatePayload(t), baseRevision: -1);
        return t;
      });

  @override
  Future<void> rename(String id, String name) => db.transaction(() async {
        if (!(await db.templates.all()).any((t) => t.id == id && t.name != name)) return;
        await db.templates.rename(id, name);
        await outbox?.record(entity: 'template', entityId: id, kind: OutboxKind.update, payload: {'id': id, 'name': name}, baseRevision: -1);
      });

  @override
  Future<void> restyle(String id, {required String description, required String icon, required int colorIndex}) => db.transaction(() async {
        final found = (await db.templates.all()).where((t) => t.id == id);
        if (found.isEmpty) return;
        final cur = found.first;
        final changed = <String, Object?>{if (description != cur.description) 'description': description, if (icon != cur.icon) 'icon': icon, if (colorIndex != cur.colorIndex) 'colorIndex': colorIndex};
        if (changed.isEmpty) return;
        await db.templates.restyle(id, description: description, icon: icon, colorIndex: colorIndex);
        await outbox?.record(entity: 'template', entityId: id, kind: OutboxKind.update, payload: {'id': id, ...changed}, baseRevision: -1);
      });

  @override
  Future<void> delete(String id) => db.transaction(() async {
        if (await db.templates.delete(id) == 0) return;
        await outbox?.record(entity: 'template', entityId: id, kind: OutboxKind.delete, payload: const {}, baseRevision: -1);
      });

  @override
  Future<void> restore(NoteTemplate template, {required int index}) => db.transaction(() async {
        await db.templates.insert(template);
        final ids = [for (final t in await db.templates.all()) t.id]..remove(template.id);
        ids.insert(index.clamp(0, ids.length), template.id);
        for (var i = 0; i < ids.length; i++) {
          await (db.update(db.templateRows)..where((r) => r.id.equals(ids[i]) & r.workspaceId.equals(db.workspaceId))).write(TemplateRowsCompanion(position: Value(i)));
        }
        await outbox?.record(entity: 'template', entityId: template.id, kind: OutboxKind.create, payload: {...templatePayload(template, index: ids.indexOf(template.id)), 'restore': true}, baseRevision: -1);
      });
}
