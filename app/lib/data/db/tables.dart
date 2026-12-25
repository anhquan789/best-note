// coverage:ignore-file
// Khai báo lược đồ (Drift): không có logic chạy lúc runtime; tính đúng đắn được kiểm bằng migration_test và file schema.
import 'package:drift/drift.dart';

// Lược đồ DB cục bộ (Drift). Đổi schema: tăng AppDatabase.schemaVersion, thêm bước migration, chạy
// `dart run drift_dev schema dump lib/data/db/app_database.dart drift_schemas` và `... schema steps ...` (xem README ở drift_schemas/).
// Thời điểm lưu dạng giây Unix UTC; ngày thuần (cả ngày/chỉ-có-ngày) lưu là 00:00 UTC của ngày đó.

@DataClassName('FolderRow')
class FolderRows extends Table {
  @override
  String get tableName => 'folders';

  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  TextColumn get workspaceId => text().named('workspace_id')();
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();

  /// Thứ tự thêm (hiển thị theo thứ tự tạo).
  IntColumn get position => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('TagRow')
class TagRows extends Table {
  @override
  String get tableName => 'tags';

  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  TextColumn get workspaceId => text().named('workspace_id')();
  TextColumn get id => text()();
  TextColumn get name => text()();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  IntColumn get position => integer()();
  @override
  Set<Column> get primaryKey => {id};

  /// Tên thẻ duy nhất theo từng không gian.
  @override
  List<Set<Column>> get uniqueKeys => [{workspaceId, name}];
}

@TableIndex(name: 'idx_notes_folder', columns: {#folderId})
@TableIndex(name: 'idx_notes_deleted_at', columns: {#deletedAt})
@DataClassName('NoteRow')
class NoteRows extends Table {
  @override
  String get tableName => 'notes';

  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  TextColumn get workspaceId => text().named('workspace_id')();
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get folderId => text().nullable().references(FolderRows, #id, onDelete: KeyAction.setNull)();
  BoolColumn get pinned => boolean().withDefault(const Constant(false))();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();

  /// v10: biểu tượng ghi chú (tên trong AppIcon); rỗng = mặc định.
  TextColumn get icon => text().withDefault(const Constant(''))();
  TextColumn get authorId => text().withDefault(const Constant(''))();
  IntColumn get revision => integer().withDefault(const Constant(0))();
  DateTimeColumn get updatedAt => dateTime()();

  /// Có giá trị = ghi chú trong thùng rác (xóa mềm).
  DateTimeColumn get deletedAt => dateTime().nullable()();
  TextColumn get deletedBy => text().withDefault(const Constant(''))();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('NoteBlockRow')
class NoteBlockRows extends Table {
  @override
  String get tableName => 'note_blocks';

  TextColumn get noteId => text().references(NoteRows, #id, onDelete: KeyAction.cascade)();
  IntColumn get position => integer()();
  TextColumn get blockId => text()();
  IntColumn get kind => integer()();
  TextColumn get body => text().withDefault(const Constant(''))();
  BoolColumn get done => boolean().withDefault(const Constant(false))();

  /// Màu tô sáng cả khối (0 = không). Khối bảng lưu ô dạng JSON ở [body].
  IntColumn get highlight => integer().withDefault(const Constant(0))();

  /// Định dạng chữ trong dòng (đậm/nghiêng/gạch chân) dạng JSON `[[bắt đầu, kết thúc, cờ], ...]` (xem `encodeSpans`); rỗng = không có.
  TextColumn get spans => text().withDefault(const Constant(''))();
  @override
  Set<Column> get primaryKey => {noteId, blockId};
}

@TableIndex(name: 'idx_note_tags_tag', columns: {#tagId})
@DataClassName('NoteTagRow')
class NoteTagRows extends Table {
  @override
  String get tableName => 'note_tags';

  TextColumn get noteId => text().references(NoteRows, #id, onDelete: KeyAction.cascade)();
  TextColumn get tagId => text().references(TagRows, #id, onDelete: KeyAction.cascade)();
  @override
  Set<Column> get primaryKey => {noteId, tagId};
}

/// Chỉ mẫu của team (do người dùng lưu); mẫu có sẵn nằm trong mã (`builtin_templates.dart`).
@DataClassName('TemplateRow')
class TemplateRows extends Table {
  @override
  String get tableName => 'templates';

  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  TextColumn get workspaceId => text().named('workspace_id')();
  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get icon => text().withDefault(const Constant(''))();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  TextColumn get createdBy => text().withDefault(const Constant(''))();
  TextColumn get blocksJson => text()();
  IntColumn get position => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_events_start_utc', columns: {#startUtc})
@TableIndex(name: 'idx_events_start_date', columns: {#startDate})
@DataClassName('EventRow')
class EventRows extends Table {
  @override
  String get tableName => 'events';

  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  TextColumn get workspaceId => text().named('workspace_id')();
  TextColumn get id => text()();
  TextColumn get title => text()();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  TextColumn get noteId => text().withDefault(const Constant(''))();
  IntColumn get revision => integer().withDefault(const Constant(0))();
  BoolColumn get allDay => boolean()();
  DateTimeColumn get startDate => dateTime().nullable()();
  DateTimeColumn get endDate => dateTime().nullable()();
  DateTimeColumn get startUtc => dateTime().nullable()();
  DateTimeColumn get endUtc => dateTime().nullable()();
  TextColumn get tz => text().nullable()();

  /// v2: sự kiện lặp (RFC 5545) cho B1/B2. NULL = không lặp.
  TextColumn get rrule => text().nullable()();
  TextColumn get exdates => text().nullable()();

  /// v4: địa điểm/liên kết họp và mã thành viên được mời (JSON mảng chuỗi; NULL = không có).
  TextColumn get location => text().withDefault(const Constant(''))();
  TextColumn get attendees => text().nullable()();

  /// v5: nhắc trước N phút (JSON mảng số nguyên; NULL = không nhắc).
  TextColumn get reminders => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

/// v7: liên kết sự kiện ⇄ ghi chú (tờ họp). `occurrence_ms` = mili giây UTC của lần xảy ra, -1 = tờ của cả chuỗi (khóa chính không nhận NULL).
@DataClassName('EventNoteRow')
class EventNoteRows extends Table {
  @override
  String get tableName => 'event_notes';

  TextColumn get eventId => text()();
  IntColumn get occurrenceMs => integer().withDefault(const Constant(-1))();
  TextColumn get noteId => text()();
  @override
  Set<Column> get primaryKey => {eventId, occurrenceMs};
}

/// Tệp đính kèm của ghi chú (WP-02). Xóa ghi chú thì tệp đi theo. `status`: 0 chờ tải lên, 1 thất bại, 2 đã tải lên (AttachmentStatus.index).
@TableIndex(name: 'idx_note_attachments_note', columns: {#noteId})
class NoteAttachmentRows extends Table {
  @override
  String get tableName => 'note_attachments';

  TextColumn get id => text()();
  TextColumn get noteId => text().references(NoteRows, #id, onDelete: KeyAction.cascade)();
  TextColumn get name => text()();
  IntColumn get sizeBytes => integer()();
  TextColumn get localPath => text().withDefault(const Constant(''))();
  IntColumn get status => integer().withDefault(const Constant(0))();
  TextColumn get addedBy => text().withDefault(const Constant(''))();
  DateTimeColumn get addedAt => dateTime()();
  @override
  Set<Column> get primaryKey => {id};
}

@TableIndex(name: 'idx_tasks_due_utc', columns: {#dueUtc})
@TableIndex(name: 'idx_tasks_due_date', columns: {#dueDate})
@DataClassName('TaskRow')
class TaskRows extends Table {
  @override
  String get tableName => 'tasks';

  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  TextColumn get workspaceId => text().named('workspace_id')();
  /// v6: người được giao và liên kết tới khối việc trong ghi chú (rỗng = chưa giao / việc tự do).
  TextColumn get assigneeId => text().withDefault(const Constant(''))();
  TextColumn get noteId => text().withDefault(const Constant(''))();
  TextColumn get blockId => text().withDefault(const Constant(''))();

  /// v10: nhắc trước hạn bao nhiêu phút (null = không nhắc).
  IntColumn get remindMinutes => integer().nullable()();

  TextColumn get id => text()();
  TextColumn get title => text()();
  BoolColumn get done => boolean().withDefault(const Constant(false))();
  IntColumn get revision => integer().withDefault(const Constant(0))();
  DateTimeColumn get dueDate => dateTime().nullable()();
  DateTimeColumn get dueUtc => dateTime().nullable()();
  TextColumn get tz => text().nullable()();
  @override
  Set<Column> get primaryKey => {id};
}

@DataClassName('MemberRow')
class MemberRows extends Table {
  @override
  String get tableName => 'members';

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get initial => text()();
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  TextColumn get email => text().nullable()();
  IntColumn get role => integer()();
  @override
  Set<Column> get primaryKey => {id};
}

/// Hàng đợi gửi (outbox): thao tác ghi chờ gửi lên máy chủ, ghi cùng giao dịch với bản ghi gốc (v3).
/// Thao tác của cùng một (entity, entity_id) được gửi đúng thứ tự `seq`; thao tác đầu hàng chưa xong thì các thao tác sau chờ.
@TableIndex(name: 'idx_outbox_entity', columns: {#entity, #entityId, #seq})
@DataClassName('OutboxRow')
class OutboxRows extends Table {
  @override
  String get tableName => 'outbox';

  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  TextColumn get workspaceId => text().named('workspace_id')();
  IntColumn get seq => integer().autoIncrement()();
  TextColumn get opId => text().unique()();
  TextColumn get entity => text()();
  TextColumn get entityId => text()();

  /// Chỉ số của `OutboxKind`.
  IntColumn get kind => integer()();
  TextColumn get payload => text()();
  IntColumn get baseRevision => integer()();
  DateTimeColumn get createdAt => dateTime()();

  /// Chỉ số của `OutboxStatus`.
  IntColumn get status => integer().withDefault(const Constant(0))();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get nextAttemptAt => dateTime().nullable()();
  TextColumn get lastError => text().nullable()();
  TextColumn get remote => text().nullable()();

  /// Bản gốc chung của ghi chú (JSON như `payload`): bản người dùng đã thấy NGAY TRƯỚC lần sửa chưa đồng bộ đầu tiên. Dùng để gộp ba bên khi xung đột; rỗng ở thao tác cũ hoặc không phải ghi chú.
  TextColumn get baseDoc => text().nullable()();
}

/// Con trỏ kéo về theo từng bộ sưu tập (SYNC-DESIGN §3.1): `(updatedAt, docId)` của tài liệu cuối đã áp dụng.
/// `updatedAt` lưu bằng micro giây kể từ epoch (UTC) để không mất độ chính xác của giờ máy chủ.
@DataClassName('SyncCursorRow')
class SyncCursorRows extends Table {
  @override
  String get tableName => 'sync_cursors';

  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  TextColumn get workspaceId => text().named('workspace_id')();
  TextColumn get entity => text()();
  IntColumn get updatedAtUs => integer().named('updated_at_us')();
  TextColumn get docId => text().named('doc_id')();
  @override
  Set<Column> get primaryKey => {workspaceId, entity};
}

/// Tài liệu từ xa bị BỎ QUA khi kéo vì bản cục bộ còn thao tác chờ (SYNC-DESIGN §3.1, Q161): ghi nhớ để thử lại khi thao tác đó không còn,
/// vì con trỏ kéo về đã đi qua tài liệu này.
@DataClassName('SyncDeferredRow')
class SyncDeferredRows extends Table {
  @override
  String get tableName => 'sync_deferred';

  /// v15: không gian chứa hàng này (`p_<uid>` hoặc mã không gian chung). Mọi truy vấn của DAO lọc theo `AppDatabase.workspaceId`.
  TextColumn get workspaceId => text().named('workspace_id')();
  TextColumn get entity => text()();
  TextColumn get docId => text().named('doc_id')();
  @override
  Set<Column> get primaryKey => {workspaceId, entity, docId};
}

/// Nhật ký đồng bộ: mỗi lần tự gộp ghi một dòng chỉ có loại, thực thể và mã (KHÔNG có nội dung người dùng). Giữ 200 dòng gần nhất.
@DataClassName('SyncLogRow')
class SyncLogRows extends Table {
  @override
  String get tableName => 'sync_log';

  IntColumn get id => integer().autoIncrement()();
  IntColumn get atUs => integer().named('at_us')();
  TextColumn get kind => text()();
  TextColumn get entity => text()();
  TextColumn get entityId => text().named('entity_id')();
  TextColumn get detail => text().withDefault(const Constant(''))();
}


/// Bình luận đã tải của một ghi chú (v16, Q206): mở lúc mất mạng vẫn đọc được. Chỉ là bản lưu, nguồn thật ở máy chủ.
@DataClassName('CommentCacheRow')
class CommentCacheRows extends Table {
  @override
  String get tableName => 'comment_cache';

  TextColumn get workspaceId => text().named('workspace_id')();
  TextColumn get noteId => text().named('note_id')();
  TextColumn get commentId => text().named('comment_id')();

  /// Tài liệu dạng JSON; giờ lưu chuỗi ISO 8601 UTC.
  TextColumn get data => text()();
  @override
  Set<Column> get primaryKey => {workspaceId, noteId, commentId};
}
