import '../drift/attachment_cleanup.dart';
import 'package:drift/drift.dart';

import 'db_health.dart';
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
import 'daos/comment_cache_dao.dart';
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
export 'daos/comment_cache_dao.dart';

part 'app_database.g.dart';

/// Mã [id] của [entity] đã thuộc về một KHÔNG GIAN KHÁC trong cùng DB (khóa chính là `id` toàn DB, mã từ máy chủ do thành viên khác ghi).
/// Là `Exception` để lượt kéo bỏ qua đúng tài liệu đó (con trỏ vẫn đi tiếp); không bao giờ chuyển hay ghi đè bản ghi của không gian kia.
class WorkspaceIdCollision implements Exception {
  const WorkspaceIdCollision(this.entity, this.id);
  final String entity, id;
  @override
  String toString() => 'WorkspaceIdCollision: $entity $id belongs to another workspace';
}

/// DB cục bộ của app (offline-first): nguồn dữ liệu cho repository thật ở A2 và hàng đợi gửi ở A3.
/// Phiên bản lược đồ và file schema từng phiên bản nằm ở `drift_schemas/` (xem README ở đó).
///  - v1: ghi chú (+khối, thẻ), thư mục, thẻ, mẫu, sự kiện, việc, thành viên.
///  - v2: sự kiện có `rrule`, `exdates` (nền cho B1/B2).
///  - v3: bảng `outbox` (hàng đợi gửi, A3).
@DriftDatabase(
  tables: [FolderRows, TagRows, NoteRows, NoteBlockRows, NoteTagRows, TemplateRows, EventRows, TaskRows, MemberRows, OutboxRows, EventNoteRows, NoteAttachmentRows, SyncCursorRows, SyncDeferredRows, SyncLogRows, CommentCacheRows],
)
class AppDatabase extends _$AppDatabase {
  /// [workspaceId] = không gian đang chọn: mọi DAO chỉ đọc/ghi hàng của không gian này (R3-DESIGN 6.3). Hiện luôn là không gian cá nhân `p_<uid>`
  /// (`p_local` khi chưa đăng nhập); khi nâng cấp từ v14, mọi hàng cũ được gán giá trị này.
  AppDatabase(super.executor, {this.workspaceId = 'p_local'}) : _isView = false, opsInFlight = {}, _purges = {};

  /// Khung nhìn của một không gian KHÁC trên cùng kết nối với [base] (đồng bộ nhiều không gian, R3 lát A2): cùng tệp, DAO lọc theo [workspaceId].
  /// Đóng khung nhìn không đóng kết nối chung (chỉ đóng [base]).
  AppDatabase.view(AppDatabase base, this.workspaceId) : _isView = true, opsInFlight = base.opsInFlight, _purges = base._purges, super(base.executor);

  final String workspaceId;
  final bool _isView;

  /// Mã các thao tác outbox đang được gửi; [OutboxDao] đọc và ghi, mọi khung nhìn trên cùng kết nối dùng chung.
  final Set<String> opsInFlight;

  /// Số lần dữ liệu máy của từng không gian đã bị xóa trong phiên này (dùng chung mọi khung nhìn): lượt kéo đang chạy so lại trước khi ghi,
  /// để không ghi ngược dữ liệu của nơi vừa rời hay vừa bị gỡ (Q365).
  final Map<String, int> _purges;
  int purgeCount(String wid) => _purges[wid] ?? 0;

  @override
  Future<void> close() => _isView ? Future<void>.value() : super.close();

  static const _scopedTables = ['notes', 'folders', 'tags', 'templates', 'events', 'tasks', 'outbox', 'sync_cursors', 'sync_deferred', 'comment_cache'];

  /// Mọi không gian có dữ liệu trong DB này (để biết không gian nào đã mất quyền).
  Future<List<String>> knownWorkspaceIds() async {
    final rows = await customSelect(_scopedTables.map((t) => 'SELECT DISTINCT workspace_id AS w FROM $t').join(' UNION ')).get();
    return [for (final r in rows) r.read<String>('w')];
  }

  /// Xóa MỌI dữ liệu của không gian [wid] trên máy (ghi chú và con của chúng, thư mục, thẻ, mẫu, sự kiện, việc, outbox, con trỏ, hàng trì hoãn),
  /// rồi (sau khi giao dịch đã ghi) xóa bằng [removeFiles] các tệp đính kèm không còn ghi chú nào dùng.
  /// Chỉ dùng khi đã chắc chắn mất quyền; không đụng không gian khác.
  /// Trả số thao tác chưa lên máy chủ (chờ gửi, xung đột, bị từ chối) bị xóa theo, đếm trong cùng giao dịch ngay trước khi xóa.
  Future<int> purgeWorkspace(String wid, {LocalFileRemover? removeFiles}) async {
    var unsent = 0;
    final orphaned = await transaction(() async {
      _purges[wid] = purgeCount(wid) + 1; // trong giao dịch: trang đang kéo hoặc ghi xong trước khi xóa, hoặc thấy số mới và bỏ
      final w = [Variable<String>(wid)];
      unsent = (await customSelect('SELECT COUNT(*) AS n FROM outbox WHERE workspace_id = ?', variables: w).getSingle()).read<int>('n');
      const mine = 'note_id IN (SELECT id FROM notes WHERE workspace_id = ?)';
      final paths = {for (final r in await customSelect("SELECT local_path AS p FROM note_attachments WHERE local_path <> '' AND $mine", variables: w).get()) r.read<String>('p')};
      await customUpdate('DELETE FROM note_attachments WHERE $mine', variables: w, updates: {noteAttachmentRows});
      await customUpdate('DELETE FROM event_notes WHERE event_id IN (SELECT id FROM events WHERE workspace_id = ?)', variables: w, updates: {eventNoteRows});
      for (final t in _scopedTables) {
        await customStatement('DELETE FROM $t WHERE workspace_id = ?', [wid]);
      }
      return paths.difference(await attachments.pathsInUse(paths)).toList();
    });
    await AttachmentCleanup.removeAfterCommit(removeFiles, orphaned);
    return unsent;
  }

  @override
  int get schemaVersion => 16;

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
  late final CommentCacheDao comments = CommentCacheDao(this);

  /// Truy vấn thô, chủ yếu cho test (kiểm chỉ mục, bảng, ràng buộc).
  Future<List<Map<String, Object?>>> raw(String sql, [List<Object?> args = const []]) async {
    final rows = await customSelect(sql, variables: [for (final a in args) Variable(a)]).get();
    return [for (final r in rows) r.data];
  }

  @override
  MigrationStrategy get migration => MigrationStrategy(
        // Trọn trong một giao dịch, kể cả số phiên bản: dừng giữa chừng (lỗi, hết chỗ, bị tắt máy) thì tệp còn nguyên bản cũ và lần mở sau làm lại được (Q325).
        onCreate: (m) => transaction(() async {
          await m.createAll();
          await customStatement('PRAGMA user_version = $schemaVersion');
        }),
        onUpgrade: (m, from, to) async {
          if (from > to) {
            // DB do bản app MỚI HƠN tạo ra: không đoán, không sửa (người dùng hạ cấp app).
            throw DatabaseTooNew(from, to);
          }
          // Phải tắt TRƯỚC giao dịch (trong giao dịch lệnh này không có tác dụng): dựng lại bảng cha mà khóa ngoài còn bật sẽ xóa dây chuyền bảng con.
          await customStatement('PRAGMA foreign_keys = OFF');
          await transaction(() async {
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
            from14To15: (m, schema) async {
              // Dựng lại từng bảng (khóa chính/ràng buộc duy nhất đổi theo workspace_id); mọi hàng cũ về không gian của DB này. Bảng con (khối, thẻ, đính kèm, sự kiện–ghi chú)
              // đi theo cha qua khóa ngoài nên không cần cột riêng.
              final ws = Constant<String>(workspaceId);
              await m.alterTable(TableMigration(schema.folders, newColumns: [schema.folders.workspaceId], columnTransformer: {schema.folders.workspaceId: ws}));
              await m.alterTable(TableMigration(schema.tags, newColumns: [schema.tags.workspaceId], columnTransformer: {schema.tags.workspaceId: ws}));
              await m.alterTable(TableMigration(schema.notes, newColumns: [schema.notes.workspaceId], columnTransformer: {schema.notes.workspaceId: ws}));
              await m.alterTable(TableMigration(schema.templates, newColumns: [schema.templates.workspaceId], columnTransformer: {schema.templates.workspaceId: ws}));
              await m.alterTable(TableMigration(schema.events, newColumns: [schema.events.workspaceId], columnTransformer: {schema.events.workspaceId: ws}));
              await m.alterTable(TableMigration(schema.tasks, newColumns: [schema.tasks.workspaceId], columnTransformer: {schema.tasks.workspaceId: ws}));
              await m.alterTable(TableMigration(schema.outbox, newColumns: [schema.outbox.workspaceId], columnTransformer: {schema.outbox.workspaceId: ws}));
              await m.alterTable(TableMigration(schema.syncCursors, newColumns: [schema.syncCursors.workspaceId], columnTransformer: {schema.syncCursors.workspaceId: ws}));
              await m.alterTable(TableMigration(schema.syncDeferred, newColumns: [schema.syncDeferred.workspaceId], columnTransformer: {schema.syncDeferred.workspaceId: ws}));
            },
            from15To16: (m, schema) async {
              await m.create(schema.commentCache);
            },
          )(m, from, to);
          final broken = await customSelect('PRAGMA foreign_key_check').get();
          if (broken.isNotEmpty) throw StateError('Dữ liệu vi phạm khóa ngoài sau khi nâng cấp (${broken.length} dòng).');
          await customStatement('PRAGMA user_version = $to');
          });
        },
        beforeOpen: (details) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
