import 'package:drift/drift.dart';

import 'daos/event_notes_dao.dart';
import 'daos/attachments_dao.dart';
import 'daos/events_dao.dart';
import 'daos/folders_dao.dart';
import 'daos/members_dao.dart';
import 'daos/outbox_dao.dart';
import 'daos/sync_cursors_dao.dart';
import 'daos/sync_deferred_dao.dart';
import 'daos/sync_log_dao.dart';
import 'daos/notes_dao.dart';
import 'daos/tags_dao.dart';
import 'daos/tasks_dao.dart';
import 'daos/templates_dao.dart';
import 'app_database.steps.dart';
import 'tables.dart';

export 'daos/attachments_dao.dart';
export 'daos/events_dao.dart';
export 'daos/folders_dao.dart';
export 'daos/members_dao.dart';
export 'daos/outbox_dao.dart';
export 'daos/sync_cursors_dao.dart';
export 'daos/sync_deferred_dao.dart';
export 'daos/sync_log_dao.dart';
export 'daos/notes_dao.dart';
export 'daos/tags_dao.dart';
export 'daos/tasks_dao.dart';
export 'daos/templates_dao.dart';

part 'app_database.g.dart';

/// DB cục bộ của app (offline-first): nguồn dữ liệu cho repository thật ở A2 và hàng đợi gửi ở A3.
/// Phiên bản lược đồ và file schema từng phiên bản nằm ở `drift_schemas/` (xem README ở đó).
///  - v1: ghi chú (+khối, thẻ), thư mục, thẻ, mẫu, sự kiện, việc, thành viên.
///  - v2: sự kiện có `rrule`, `exdates` (nền cho B1/B2).
///  - v3: bảng `outbox` (hàng đợi gửi, A3).
@DriftDatabase(
  tables: [FolderRows, TagRows, NoteRows, NoteBlockRows, NoteTagRows, TemplateRows, EventRows, TaskRows, MemberRows, OutboxRows, EventNoteRows, NoteAttachmentRows, SyncCursorRows, SyncDeferredRows, SyncLogRows],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.executor);

  @override
  int get schemaVersion => 14;

  // DAO là lớp thường (không phải DatabaseAccessor) vì tên `delete`/`update` của DAO trùng với phương thức của Drift.
  late final NotesDao notes = NotesDao(this);
  late final FoldersDao folders = FoldersDao(this);
  late final TagsDao tags = TagsDao(this);
  late final TemplatesDao templates = TemplatesDao(this);
  late final EventsDao events = EventsDao(this);
  late final TasksDao tasks = TasksDao(this);
  late final EventNotesDao eventNotes = EventNotesDao(this);
  late final MembersDao members = MembersDao(this);
  late final OutboxDao outbox = OutboxDao(this);
  late final AttachmentsDao attachments = AttachmentsDao(this);
  late final SyncCursorsDao syncCursors = SyncCursorsDao(this);
  late final SyncDeferredDao syncDeferred = SyncDeferredDao(this);
  late final SyncLogDao syncLog = SyncLogDao(this);

  /// Truy vấn thô, chủ yếu cho test (kiểm chỉ mục, bảng, ràng buộc).
  Future<List<Map<String, Object?>>> raw(String sql, [List<Object?> args = const []]) async {
    final rows = await customSelect(sql, variables: [for (final a in args) Variable(a)]).get();
    return [for (final r in rows) r.data];
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) => m.createAll(),
        onUpgrade: (m, from, to) async {
          if (from > to) {
            // DB do bản app MỚI HƠN tạo ra: không đoán, không sửa (người dùng hạ cấp app).
            throw StateError('Cơ sở dữ liệu phiên bản $from mới hơn app (phiên bản $to). Hãy cập nhật app.');
          }
          await stepByStep(
            from1To2: (m, schema) async {
              await m.addColumn(schema.events, schema.events.rrule);
              await m.addColumn(schema.events, schema.events.exdates);
            },
            from2To3: (m, schema) async {
              await m.create(schema.outbox);
              await m.createIndex(schema.idxOutboxEntity);
            },
            from3To4: (m, schema) async {
              await m.addColumn(schema.events, schema.events.location);
              await m.addColumn(schema.events, schema.events.attendees);
            },
            from4To5: (m, schema) async {
              await m.addColumn(schema.events, schema.events.reminders);
            },
            from5To6: (m, schema) async {
              await m.addColumn(schema.tasks, schema.tasks.assigneeId);
              await m.addColumn(schema.tasks, schema.tasks.noteId);
              await m.addColumn(schema.tasks, schema.tasks.blockId);
            },
            from6To7: (m, schema) async {
              await m.create(schema.eventNotes);
            },
            from7To8: (m, schema) async {
              await m.create(schema.noteAttachments);
              await m.createIndex(schema.idxNoteAttachmentsNote);
            },
            from8To9: (m, schema) async {
              await m.addColumn(schema.noteBlocks, schema.noteBlocks.highlight);
            },
            from9To10: (m, schema) async {
              await m.addColumn(schema.notes, schema.notes.icon);
              await m.addColumn(schema.tasks, schema.tasks.remindMinutes);
            },
            from10To11: (m, schema) async {
              await m.addColumn(schema.outbox, schema.outbox.baseDoc);
            },
            from11To12: (m, schema) async {
              await m.addColumn(schema.noteBlocks, schema.noteBlocks.spans);
            },
            from12To13: (m, schema) async {
              await m.create(schema.syncCursors);
            },
            from13To14: (m, schema) async {
              await m.create(schema.syncDeferred);
              await m.create(schema.syncLog);
            },
          )(m, from, to);
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
          if (details.hadUpgrade) {
            final broken = await customSelect('PRAGMA foreign_key_check').get();
            if (broken.isNotEmpty) throw StateError('Dữ liệu vi phạm khóa ngoài sau khi nâng cấp (${broken.length} dòng).');
          }
        },
      );
}
