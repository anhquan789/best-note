import 'dart:convert';

import 'package:drift/drift.dart';

import '../app_database.dart';
import '../outbox_op.dart';

/// Hàng đợi gửi. Gọi [enqueue] BÊN TRONG cùng giao dịch với việc ghi bản ghi gốc để hai thứ cùng có hoặc cùng không.
class OutboxDao {
  OutboxDao(this._db);
  final AppDatabase _db;

  $OutboxRowsTable get _t => _db.outboxRows;

  /// Chỉ thao tác của không gian đang chọn.
  Expression<bool> _ws($OutboxRowsTable r) => r.workspaceId.equals(_db.workspaceId);

  /// Mã các thao tác đang được bộ đồng bộ gửi (hoặc nằm trong lượt đang gửi): KHÔNG được gộp thêm vào, nếu không bản đang bay bị đổi
  /// giữa chừng rồi bị xóa khi gửi xong và mất lần sửa mới. Dùng chung cho mọi khung nhìn của một DB: ở không gian chung, màn hình và bộ
  /// đồng bộ là hai khung nhìn khác nhau.
  Set<String> get _inFlight => _db.opsInFlight;
  void beginPush(Iterable<String> opIds) => _inFlight.addAll(opIds);
  void endPush(Iterable<String> opIds) => _inFlight.removeAll(opIds);

  /// Gộp một thao tác `update` MỚI vào thao tác CUỐI CÙNG của hàng đợi nếu nó cùng thực thể + id, còn chờ (chưa xung đột/bị từ chối),
  /// chưa gửi, là `update` hoặc `create` (SYNC-DESIGN §3.3). Giữ mã, `baseRevision`, `baseDoc`, `seq` của thao tác cũ; payload gộp theo trường
  /// (trường mới ghi đè, kể cả null). Không gộp qua thao tác khác xen giữa (đổi thứ tự thao tác), không gộp `delete`, không gộp payload không phải JSON đối tượng.
  /// Trả true nếu đã gộp (khi đó KHÔNG xếp thao tác mới).
  Future<bool> coalesceUpdate(OutboxOp op) async {
    if (op.kind != OutboxKind.update) return false;
    if (await _replaceTooLarge(op)) return true;
    final last = await (_db.select(_t)
          ..where(_ws)
          ..orderBy([(r) => OrderingTerm.desc(r.seq)])
          ..limit(1))
        .getSingleOrNull();
    if (last == null || last.entity != op.entity || last.entityId != op.entityId) return false;
    // Đã từng gửi thì có thể máy chủ ĐÃ NHẬN (mất phản hồi, tắt app giữa lượt): gộp thêm vào đó thì lần gửi lại bị coi là trùng và phần
    // mới mất không dấu vết (Q370). Xếp thành thao tác mới.
    if (last.status != OutboxStatus.pending.index || _inFlight.contains(last.opId) || _wasSent(last)) return false;
    if (last.kind != OutboxKind.update.index && last.kind != OutboxKind.create.index) return false;
    // Lệnh tạo lại sau khi hoàn tác xóa có thể bị bỏ để giữ bản máy khác (Q391): lần sửa sau phải nằm riêng để không mất theo.
    if (_isRestore(last)) return false;
    final merged = _mergePayload(last.payload, op.payload);
    // Rules từ chối một lần ghi gánh quá [maxBumps] lần sửa (gõ lâu khi mất mạng): lần sửa này mở thao tác mới.
    if (merged == null || _splitBumps(merged).$2 > maxBumps) return false;
    await (_db.update(_t)..where((r) => r.opId.equals(last.opId))).write(OutboxRowsCompanion(payload: Value(merged)));
    return true;
  }

  /// Dấu ghi vào `lastError` ngay TRƯỚC khi gửi, để tắt app giữa lượt vẫn biết thao tác này đã rời máy.
  static const _sending = 'sending';

  bool _wasSent(OutboxRow r) => r.attempts > 0 || r.lastError != null;

  /// Gọi trước khi gửi [opIds]. Lỗi đã ghi từ lần trước được giữ nguyên.
  Future<void> markSending(List<String> opIds) => (_db.update(_t)..where((r) => r.opId.isIn(opIds) & r.lastError.isNull())).write(const OutboxRowsCompanion(lastError: Value(_sending)));

  /// Thao tác bị từ chối vì QUÁ LỚN chưa hề tới máy chủ và đang chặn mọi thao tác sau của bản ghi (Q326): gộp các lần sửa đã xếp sau nó
  /// cùng [op] vào chính nó rồi cho gửi lại (giữ mã, `baseRevision`, `seq`). Vẫn quá lớn thì cổng đẩy lại từ chối.
  Future<bool> _replaceTooLarge(OutboxOp op) async {
    final rows = await (_db.select(_t)
          ..where((r) => _ws(r) & r.entity.equals(op.entity) & r.entityId.equals(op.entityId))
          ..orderBy([(r) => OrderingTerm.asc(r.seq)]))
        .get();
    if (rows.isEmpty) return false;
    final stuck = rows.first, later = rows.skip(1).toList();
    if (stuck.status != OutboxStatus.rejected.index || !(stuck.lastError?.endsWith('_too_large') ?? false)) return false;
    if (later.any((r) => r.kind != OutboxKind.update.index || r.status != OutboxStatus.pending.index || _inFlight.contains(r.opId))) return false;
    String? payload = stuck.payload;
    for (final next in [for (final r in later) r.payload, op.payload]) {
      payload = payload == null ? null : _mergePayload(payload, next);
    }
    if (payload == null) return false;
    // Nội dung phải nằm hết trong thao tác đầu mới hết "quá lớn", còn số lần tăng vượt mức Rules nhận thì chia cho các thao tác theo sau.
    var (clean, left) = _splitBumps(payload);
    if (left > maxBumps) {
      payload = jsonEncode({...jsonDecode(clean) as Map<String, Object?>, bumpsKey: maxBumps});
      left -= maxBumps;
    } else {
      left = 0;
    }
    await (_db.delete(_t)..where((r) => r.opId.isIn([for (final r in later) r.opId]))).go();
    await (_db.update(_t)..where((r) => r.opId.equals(stuck.opId))).write(OutboxRowsCompanion(payload: Value(payload), status: Value(OutboxStatus.pending.index), attempts: const Value(0), nextAttemptAt: const Value(null), lastError: const Value(null)));
    var base = (stuck.baseRevision < 0 ? 0 : stuck.baseRevision) + maxBumps;
    for (var part = 0; left > 0; part++) {
      final bumps = left > maxBumps ? maxBumps : left;
      await enqueue(OutboxOp(
        opId: part == 0 ? op.opId : '${op.opId}-$part',
        entity: op.entity,
        entityId: op.entityId,
        kind: OutboxKind.update,
        payload: jsonEncode({...jsonDecode(_splitBumps(op.payload).$1) as Map<String, Object?>, bumpsKey: bumps}),
        baseRevision: base,
        createdAt: op.createdAt,
        baseDoc: op.baseDoc,
      ));
      base += bumps;
      left -= bumps;
    }
    return true;
  }

  /// Khóa dành riêng trong payload ĐÃ LƯU để nhớ số lần sửa đã gộp (không cần đổi lược đồ DB). [_toOp] tách nó ra khỏi payload.
  static const bumpsKey = '_bumps';

  /// Số lần tăng revision lớn nhất Rules nhận trong một lần ghi (`casMeta`).
  static const maxBumps = 100;

  static String? _mergePayload(String older, String newer) {
    try {
      final a = jsonDecode(older), b = jsonDecode(newer);
      if (a is Map<String, Object?> && b is Map<String, Object?>) {
        final bumps = ((a[bumpsKey] as int?) ?? 1) + ((b[bumpsKey] as int?) ?? 1);
        return jsonEncode({...a, ...b, bumpsKey: bumps});
      }
    } catch (_) {}
    return null;
  }

  /// Tách số lần gộp khỏi payload đã lưu: (payload sạch, bumps).
  static (String, int) _splitBumps(String stored) {
    try {
      final m = jsonDecode(stored);
      if (m is Map<String, Object?> && m[bumpsKey] is int) {
        final bumps = m[bumpsKey]! as int;
        return (jsonEncode({...m}..remove(bumpsKey)), bumps);
      }
    } catch (_) {}
    return (stored, 1);
  }

  /// Xếp cả lô theo đúng thứ tự trong [ops], một lượt ghi. Mã thao tác đã có thì bỏ qua như [enqueue].
  Future<void> enqueueNew(List<OutboxOp> ops) => _db.batch((b) => b.insertAll(_t, [for (final op in ops) _row(op)], mode: InsertMode.insertOrIgnore));

  OutboxRowsCompanion _row(OutboxOp op) => OutboxRowsCompanion.insert(
        workspaceId: _db.workspaceId,
        opId: op.opId,
        entity: op.entity,
        entityId: op.entityId,
        kind: op.kind.index,
        payload: op.payload,
        baseRevision: op.baseRevision,
        createdAt: op.createdAt.toUtc(),
        baseDoc: Value(op.baseDoc),
      );

  /// Xếp hàng; cùng [OutboxOp.opId] đã có thì KHÔNG ghi đè và trả về số thứ tự cũ (idempotent). Trả về `seq`.
  Future<int> enqueue(OutboxOp op) async {
    await _db.into(_t).insert(_row(op), mode: InsertMode.insertOrIgnore);
    return (await (_db.select(_t)..where((r) => r.opId.equals(op.opId))).getSingle()).seq;
  }

  /// Thao tác sẵn sàng gửi lúc [now], theo thứ tự `seq`: chỉ thao tác ĐẦU HÀNG của mỗi (thực thể, id) và chỉ khi nó đang chờ,
  /// đã tới giờ hẹn. Thao tác đầu hàng đang lùi thời gian, xung đột hoặc bị từ chối thì các thao tác sau của cùng bản ghi phải đợi
  /// (không đổi thứ tự thao tác trên một bản ghi); bản ghi khác không bị chặn, trừ bình luận: phải đợi thao tác tạo ghi chú của nó,
  /// vì máy chủ từ chối hẳn bình luận của ghi chú chưa có.
  Future<List<OutboxOp>> ready(DateTime now, {int limit = 50}) async {
    Expression<bool> sendable($OutboxRowsTable r) =>
          _ws(r) &
          r.status.equals(OutboxStatus.pending.index) &
          // Hẹn xa hơn mức lùi tối đa là do giờ máy lúc đặt chạy nhanh: coi như đã tới hạn, không thì kẹt tới hàng năm (Q321).
          (r.nextAttemptAt.isNull() | r.nextAttemptAt.isSmallerOrEqualValue(now.toUtc()) | r.nextAttemptAt.isBiggerThanValue(now.toUtc().add(retryHorizon))) &
          CustomExpression<bool>('outbox.seq = (SELECT MIN(o2.seq) FROM outbox o2 WHERE o2.workspace_id = outbox.workspace_id AND o2.entity = outbox.entity AND o2.entity_id = outbox.entity_id)') &
          CustomExpression<bool>("(outbox.entity <> 'comment' OR NOT EXISTS (SELECT 1 FROM outbox o3 WHERE o3.workspace_id = outbox.workspace_id AND o3.entity = 'note' AND o3.kind = ${OutboxKind.create.index} AND o3.entity_id = CASE WHEN json_valid(outbox.payload) THEN json_extract(outbox.payload, '\$.noteId') END))") &
          // Xóa thư mục tăng revision của mọi ghi chú trong đó, nên phải chờ thao tác cũ hơn của các ghi chú còn chưa tới lượt (đang xếp sau thao tác
          // khác của chính nó, hoặc đang lùi giờ thử lại); gửi trước thì máy tự xung đột với chính mình và ghi chú đã xóa hẳn hiện lại. Ghi chú đang
          // kẹt chờ người dùng quyết thì không giữ.
          CustomExpression<bool>("(outbox.entity <> 'folder' OR outbox.kind <> ${OutboxKind.delete.index} OR NOT EXISTS (SELECT 1 FROM outbox o4 WHERE o4.workspace_id = outbox.workspace_id AND o4.entity = 'note' AND o4.seq < outbox.seq "
              "AND (o4.next_attempt_at IS NOT NULL OR EXISTS (SELECT 1 FROM outbox o5 WHERE o5.workspace_id = o4.workspace_id AND o5.entity = 'note' AND o5.entity_id = o4.entity_id AND o5.seq < o4.seq)) "
              "AND NOT EXISTS (SELECT 1 FROM outbox o6 WHERE o6.workspace_id = o4.workspace_id AND o6.entity = 'note' AND o6.entity_id = o4.entity_id AND o6.status <> ${OutboxStatus.pending.index})))");
    var rows = await (_db.select(_t)
          ..where(sendable)
          ..orderBy([(r) => OrderingTerm.asc(r.seq)])
          ..limit(limit + 1))
        .get();
    if (rows.length > limit) {
      // Hàng đợi dài hơn một đợt (thường là nhập hàng loạt, Q332): thao tác TẠO cũ của ghi chú, sự kiện, việc và tờ họp nhường cho mọi thao
      // tác khác, để sửa đổi vừa làm không phải chờ cả lô (Q357: lô nhập có hàng nghìn sự kiện và việc chứ không chỉ ghi chú). Bốn loại này
      // giữ thứ tự `seq` với nhau; thư mục, thẻ và mọi thứ khác vẫn tới trước chúng.
      final newest = await (_db.selectOnly(_t)
            ..addColumns([_t.seq.max()])
            ..where(_t.workspaceId.equals(_db.workspaceId)))
          .map((r) => r.read(_t.seq.max())!)
          .getSingle();
      rows = await (_db.select(_t)
            ..where(sendable)
            ..orderBy([
              (r) => OrderingTerm.asc(CustomExpression<int>("CASE WHEN outbox.entity IN ('note', 'event', 'task', 'event_note') AND outbox.kind = ${OutboxKind.create.index} AND outbox.seq <= ${newest - _recentOps} THEN 1 ELSE 0 END")),
              (r) => OrderingTerm.asc(r.seq),
            ])
            ..limit(limit))
          .get();
    }
    return [for (final r in rows) _toOp(r)];
  }

  /// Chừng này thao tác xếp sau cùng không bị xếp lùi dù là thao tác tạo (ghi chú, sự kiện người dùng vừa tạo giữa lúc đang gửi cả lô).
  static const _recentOps = 20;

  /// Bản ghi mới tạo mà chắc chắn máy chủ chưa nhận: thao tác tạo còn đó, chưa thử gửi lần nào và không nằm trong đợt đang gửi.
  Future<bool> neverSent(String entity, String entityId) async => (await (_db.select(_t)..where((r) => _ws(r) & r.entity.equals(entity) & r.entityId.equals(entityId) & r.kind.equals(OutboxKind.create.index))).get())
      .any((r) => !_wasSent(r) && !_inFlight.contains(r.opId));

  /// Ý cuối của người dùng với bản ghi là XÓA: thao tác xếp sau cùng (chờ gửi hay xung đột) là lệnh xóa. Xóa rồi hoàn tác thì không (Q377).
  Future<bool> endsWithDelete(String entity, String entityId) async {
    final last = await (_db.select(_t)
          ..where((r) => _ws(r) & r.entity.equals(entity) & r.entityId.equals(entityId))
          ..orderBy([(r) => OrderingTerm.desc(r.seq)])
          ..limit(1))
        .getSingleOrNull();
    return last?.kind == OutboxKind.delete.index;
  }

  /// Bỏ lệnh xóa của bản ghi nếu nó CHƯA HỀ rời máy (người dùng hoàn tác kịp): máy chủ còn nguyên bản ghi. Trả true nếu đã bỏ.
  Future<bool> dropUnsentDelete(String entity, String entityId) async {
    final last = await (_db.select(_t)
          ..where((r) => _ws(r) & r.entity.equals(entity) & r.entityId.equals(entityId))
          ..orderBy([(r) => OrderingTerm.desc(r.seq)])
          ..limit(1))
        .getSingleOrNull();
    if (last == null || last.kind != OutboxKind.delete.index || last.status != OutboxStatus.pending.index || _wasSent(last) || _inFlight.contains(last.opId)) return false;
    await markDone(last.opId);
    return true;
  }

  static bool _isRestore(OutboxRow r) {
    if (r.kind != OutboxKind.create.index) return false;
    // Bản app trước hoàn tác xóa bằng lệnh tạo mang revision cũ, không có dấu (cổng đẩy cũng coi vậy).
    if (r.baseRevision > 0) return true;
    try {
      final p = jsonDecode(r.payload);
      return p is Map && p['restore'] == true;
    } catch (_) {
      return false;
    }
  }

  /// Bản ghi đã bị xóa rồi được hoàn tác (lệnh tạo lại mang dấu `restore`): các lần sửa xếp SAU lệnh đó, cũ trước. null khi không phải vậy hoặc sau
  /// đó lại bị xóa.
  Future<List<OutboxOp>?> editsAfterRestore(String entity, String entityId) async {
    final rows = await (_db.select(_t)
          ..where((r) => _ws(r) & r.entity.equals(entity) & r.entityId.equals(entityId))
          ..orderBy([(r) => OrderingTerm.asc(r.seq)]))
        .get();
    final at = rows.lastIndexWhere(_isRestore);
    if (at < 0) return null;
    final later = rows.sublist(at + 1);
    return later.every((r) => r.kind == OutboxKind.update.index) ? [for (final r in later) _toOp(r)] : null;
  }

  /// Gửi xong (hoặc người dùng chọn bỏ): xóa khỏi hàng đợi, mở khóa thao tác sau của bản ghi.
  Future<void> markDone(String opId) => (_db.delete(_t)..where((r) => r.opId.equals(opId))).go();

  /// Thất bại tạm thời: tăng số lần thử, ghi lỗi, hẹn gửi lại lúc [retryAt]; vẫn ở trạng thái chờ.
  Future<void> markFailed(String opId, {required String error, required DateTime retryAt}) async {
    await _db.customUpdate(
      'UPDATE outbox SET attempts = attempts + 1, last_error = ?, next_attempt_at = ? WHERE op_id = ?',
      variables: [Variable<String>(error), Variable<DateTime>(retryAt.toUtc()), Variable<String>(opId)],
      updates: {_t},
    );
  }

  /// Xung đột revision: lưu bản của máy chủ, chuyển sang danh sách chờ xử lý, không tự gửi lại.
  Future<void> markConflict(String opId, {required String remotePayload}) =>
      (_db.update(_t)..where((r) => r.opId.equals(opId))).write(OutboxRowsCompanion(status: Value(OutboxStatus.conflict.index), remote: Value(remotePayload)));

  /// Máy chủ từ chối (mất quyền...): kèm lý do, không tự gửi lại.
  Future<void> markRejected(String opId, {required String reason}) =>
      (_db.update(_t)..where((r) => r.opId.equals(opId))).write(OutboxRowsCompanion(status: Value(OutboxStatus.rejected.index), lastError: Value(reason)));

  /// Người dùng bấm gửi lại một thao tác bị từ chối (Q401). Vẫn coi là ĐÃ TỪNG GỬI: máy chủ có thể đã nhận (lỗi lúc nhận phản hồi), lần sửa
  /// sau gộp vào đây thì bị coi là trùng và mất (Q370). Thao tác không còn bị từ chối thì không làm gì (bấm hai lần).
  Future<void> retryRejected(String opId) => (_db.update(_t)..where((r) => r.opId.equals(opId) & r.status.equals(OutboxStatus.rejected.index)))
      .write(OutboxRowsCompanion(status: Value(OutboxStatus.pending.index), attempts: const Value(0), nextAttemptAt: const Value(null), lastError: const Value(_sending)));

  /// Đưa mọi thao tác xung đột của các loại [entities] về hàng đợi để gửi lại và gỡ với bản máy chủ mới nhất (Q394: loại không có màn gỡ).
  Future<void> requeueConflicts(Set<String> entities) async {
    for (final op in await byStatus(OutboxStatus.conflict)) {
      if (entities.contains(op.entity)) await requeue(op.opId, baseRevision: op.baseRevision);
    }
  }

  /// Đưa lại vào hàng đợi (sau khi người dùng xử lý xung đột) với revision mới nhất đã thấy; số lần thử về 0.
  Future<void> requeue(String opId, {required int baseRevision}) => (_db.update(_t)..where((r) => r.opId.equals(opId))).write(OutboxRowsCompanion(
        status: Value(OutboxStatus.pending.index),
        baseRevision: Value(baseRevision),
        attempts: const Value(0),
        nextAttemptAt: const Value(null),
        lastError: const Value(null),
        remote: const Value(null),
      ));

  /// Bỏ mọi thao tác (kể cả bị từ chối) của các loại [entities] trong không gian này. Trả về số thao tác đã bỏ.
  Future<int> removeEntities(Set<String> entities) => (_db.delete(_t)..where((r) => _ws(r) & r.entity.isIn(entities))).go();

  /// Số thao tác bị từ chối ở các không gian KHÁC không gian của DB này (không gian chung đồng bộ nền, cùng tệp).
  Future<int> countRejectedElsewhere() => countElsewhere(OutboxStatus.rejected);

  /// Số thao tác ở trạng thái [status] của các không gian KHÁC không gian của DB này.
  Future<int> countElsewhere(OutboxStatus status) async {
    final n = _t.opId.count();
    final q = _db.selectOnly(_t)
      ..addColumns([n])
      ..where(_t.workspaceId.equals(_db.workspaceId).not() & _t.status.equals(status.index));
    return (await q.getSingle()).read(n) ?? 0;
  }

  /// Thao tác theo trạng thái của MỌI không gian trong cùng DB (Trung tâm đồng bộ liệt kê cả không gian chung), kèm mã không gian, theo thứ tự xếp hàng.
  Future<List<({String workspaceId, OutboxOp op})>> byStatusEverywhere(OutboxStatus status) async => [
        for (final r in await (_db.select(_t)
              ..where((r) => r.status.equals(status.index))
              ..orderBy([(r) => OrderingTerm.asc(r.seq)]))
            .get())
          (workspaceId: r.workspaceId, op: _toOp(r)),
      ];

  /// Phần màn hình đọc của hàng đợi (Q357): [limit] thao tác chờ đầu tiên của mọi không gian, cộng [limit] thao tác SỰ KIỆN đầu tiên (màn
  /// Lịch ngoại tuyến chỉ xem sự kiện, mà sau một lượt nhập chúng nằm sau hàng nghìn ghi chú); theo thứ tự xếp hàng.
  Future<List<OutboxOp>> pendingShown(int limit) async {
    Future<List<OutboxRow>> first(Expression<bool> Function($OutboxRowsTable) where) => (_db.select(_t)
          ..where((r) => r.status.equals(OutboxStatus.pending.index) & where(r))
          ..orderBy([(r) => OrderingTerm.asc(r.seq)])
          ..limit(limit))
        .get();
    final rows = {
      for (final r in [...await first((_) => const Constant(true)), ...await first((r) => r.entity.equals('event'))]) r.seq: r,
    };
    return _named([for (final seq in rows.keys.toList()..sort()) rows[seq]!]);
  }

  /// Tên trên máy của bản ghi mà thao tác [opId] sửa, khi payload không mang tên (xem [_named]).
  Future<String?> labelOf(String opId) async => (await _named(await (_db.select(_t)..where((r) => r.opId.equals(opId))).get())).firstOrNull?.label;

  /// Thao tác để HIỆN: thẻ, thư mục, mẫu, sự kiện, việc chỉ đổi một phần không mang tên trong payload nên lấy tên trên máy (mã là duy nhất trong mọi không gian).
  Future<List<OutboxOp>> _named(List<OutboxRow> rows) async {
    Set<String> ids(String entity) => {for (final r in rows) if (r.entity == entity && r.kind == OutboxKind.update.index) r.entityId};
    final tags = ids('tag'), folders = ids('folder'), templates = ids('template'), events = ids('event'), tasks = ids('task');
    final names = <(String, String), String>{
      if (tags.isNotEmpty) for (final t in await (_db.select(_db.tagRows)..where((t) => t.id.isIn(tags))).get()) ('tag', t.id): t.name,
      if (folders.isNotEmpty) for (final f in await (_db.select(_db.folderRows)..where((t) => t.id.isIn(folders))).get()) ('folder', f.id): f.name,
      if (templates.isNotEmpty) for (final t in await (_db.select(_db.templateRows)..where((t) => t.id.isIn(templates))).get()) ('template', t.id): t.name,
      if (events.isNotEmpty) for (final e in await (_db.select(_db.eventRows)..where((t) => t.id.isIn(events))).get()) ('event', e.id): e.title,
      if (tasks.isNotEmpty) for (final k in await (_db.select(_db.taskRows)..where((t) => t.id.isIn(tasks))).get()) ('task', k.id): k.title,
    };
    return [for (final r in rows) _toOp(r, label: names[(r.entity, r.entityId)])];
  }

  /// Số thao tác SỰ KIỆN đang chờ gửi của mọi không gian (đếm trong SQL, không đọc hàng).
  Future<int> pendingEventCount() async {
    final n = _t.opId.count();
    final q = _db.selectOnly(_t)
      ..addColumns([n])
      ..where(_t.status.equals(OutboxStatus.pending.index) & _t.entity.equals('event'));
    return (await q.getSingle()).read(n) ?? 0;
  }

  /// Không gian chứa thao tác [opId] (null nếu không còn).
  Future<String?> workspaceOfOp(String opId) async => (await (_db.select(_t)..where((r) => r.opId.equals(opId))..limit(1)).getSingleOrNull())?.workspaceId;

  Future<List<OutboxOp>> byStatus(OutboxStatus status) async => [
        for (final r in await (_db.select(_t)
              ..where((r) => _ws(r) & r.status.equals(status.index))
              ..orderBy([(r) => OrderingTerm.asc(r.seq)]))
            .get())
          _toOp(r),
      ];

  /// Hủy mọi thao tác chờ (kể cả xung đột/bị từ chối) của một bản ghi, ví dụ khi bản ghi mới tạo bị bỏ trước khi kịp gửi. Trả về số thao tác đã hủy.
  Future<int> removeForEntity(String entity, String entityId) => (_db.delete(_t)..where((r) => _ws(r) & r.entity.equals(entity) & r.entityId.equals(entityId))).go();

  /// Bản gốc của lần sửa chưa đồng bộ ĐẦU TIÊN của bản ghi (thao tác chờ hoặc xung đột có bản gốc, sớm nhất); null nếu chưa có thao tác nào mang bản gốc.
  Future<String?> pendingBaseDoc(String entity, String entityId) async {
    final q = _db.select(_t)
      ..where((r) => _ws(r) & r.entity.equals(entity) & r.entityId.equals(entityId) & r.baseDoc.isNotNull() & r.status.isIn([OutboxStatus.pending.index, OutboxStatus.conflict.index]))
      ..orderBy([(r) => OrderingTerm.asc(r.seq)])
      ..limit(1);
    return (await q.getSingleOrNull())?.baseDoc;
  }

  /// Bản ghi còn BẤT KỲ thao tác nào trong hàng đợi (chờ, xung đột hay bị từ chối): bản cục bộ chưa được máy chủ chấp nhận nên kéo về không được ghi đè.
  Future<bool> hasOps(String entity, String entityId) async =>
      (await (_db.select(_t)..where((r) => _ws(r) & r.entity.equals(entity) & r.entityId.equals(entityId))..limit(1)).get()).isNotEmpty;

  /// Còn thao tác `create` CHƯA gửi của bản ghi: máy chủ chưa biết bản ghi này nên bỏ nó chỉ cần hủy hàng đợi, không cần gửi xóa.
  Future<bool> hasUnsentCreate(String entity, String entityId) async =>
      (await (_db.select(_t)..where((r) => _ws(r) & r.entity.equals(entity) & r.entityId.equals(entityId) & r.kind.equals(OutboxKind.create.index))).get()).isNotEmpty;

  /// Giờ hẹn thử lại sớm nhất trong các thao tác đang chờ (bỏ qua xung đột/bị từ chối); null nếu không có.
  Future<DateTime?> nextRetryAt() async {
    final row = await _db.customSelect('SELECT MIN(next_attempt_at) AS m FROM outbox WHERE workspace_id = ? AND status = ? AND next_attempt_at IS NOT NULL', variables: [Variable<String>(_db.workspaceId), Variable<int>(OutboxStatus.pending.index)], readsFrom: {_t}).getSingle();
    final m = row.read<int?>('m');
    return m == null ? null : DateTime.fromMillisecondsSinceEpoch(m * 1000, isUtc: true);
  }

  /// Bỏ giờ hẹn thử lại của mọi thao tác đang chờ (giữ số lần thử và lỗi gần nhất) để lượt kế tiếp thử ngay; dùng khi người dùng bấm "Thử lại".
  Future<void> clearBackoff() => (_db.update(_t)..where((r) => _ws(r) & r.status.equals(OutboxStatus.pending.index))).write(const OutboxRowsCompanion(nextAttemptAt: Value(null)));

  /// Số đếm của không gian này VÀ số thao tác đang chờ ở các không gian khác, trong MỘT truy vấn (đọc hai lần liên tiếp ở Zone gốc từng làm treo DB, review Q189).
  Future<({OutboxCounts own, int pendingElsewhere})> countsWithElsewhere() async {
    final rows = await _db.customSelect('SELECT (workspace_id = ?) AS own, status, COUNT(*) AS n FROM outbox GROUP BY own, status', variables: [Variable<String>(_db.workspaceId)], readsFrom: {_t}).get();
    int of(bool own, OutboxStatus s) => rows.where((r) => (r.read<int>('own') == 1) == own && r.read<int>('status') == s.index).map((r) => r.read<int>('n')).firstOrNull ?? 0;
    return (
      own: OutboxCounts(pending: of(true, OutboxStatus.pending), conflict: of(true, OutboxStatus.conflict), rejected: of(true, OutboxStatus.rejected)),
      pendingElsewhere: of(false, OutboxStatus.pending),
    );
  }

  /// Tối đa [limit] thao tác chưa lên máy chủ của mọi không gian, cũ trước.
  Future<List<OutboxOp>> unsentAll({required int limit}) async => _named(await (_db.select(_t)
            ..orderBy([(r) => OrderingTerm.asc(r.seq)])
            ..limit(limit))
          .get());

  /// Bỏ thời gian chờ lùi của mọi không gian (người dùng bấm gửi ngay).
  Future<void> clearBackoffAll() => _db.customUpdate('UPDATE outbox SET next_attempt_at = NULL', updates: {_t});

  Future<OutboxCounts> counts() async {
    final rows = await _db.customSelect('SELECT status, COUNT(*) AS n FROM outbox WHERE workspace_id = ? GROUP BY status', variables: [Variable<String>(_db.workspaceId)], readsFrom: {_t}).get();
    int of(OutboxStatus s) => rows.where((r) => r.read<int>('status') == s.index).map((r) => r.read<int>('n')).firstOrNull ?? 0;
    return OutboxCounts(pending: of(OutboxStatus.pending), conflict: of(OutboxStatus.conflict), rejected: of(OutboxStatus.rejected));
  }

  OutboxOp _toOp(OutboxRow r, {String? label}) {
    final (payload, bumps) = _splitBumps(r.payload);
    return _build(r, payload, bumps, label);
  }

  OutboxOp _build(OutboxRow r, String payload, int bumps, String? label) => OutboxOp(
        label: label,
        bumps: bumps,
        seq: r.seq,
        opId: r.opId,
        entity: r.entity,
        entityId: r.entityId,
        kind: OutboxKind.values[r.kind],
        payload: payload,
        baseRevision: r.baseRevision,
        createdAt: r.createdAt.toUtc(),
        status: OutboxStatus.values[r.status],
        attempts: r.attempts,
        nextAttemptAt: r.nextAttemptAt?.toUtc(),
        lastError: r.lastError,
        remote: r.remote,
        baseDoc: r.baseDoc,
      );
}
