import 'dart:convert';

import '../db/app_database.dart';
import '../db/outbox_op.dart';
import '../models/note_document.dart';
import 'payloads.dart' show documentPayload;

/// Loại thực thể CHƯA có đường lên máy chủ (cổng đẩy không hỗ trợ): tên hồ sơ (`member`; tên lên tài khoản đi qua `syncMemberProfile`)
/// và tệp đính kèm (`attachment`; chưa tải lên Storage). Không xếp hàng, nếu không chúng thành "thay đổi bị từ chối" dù người dùng không làm gì sai.
/// Khi có đường lên máy chủ thì gỡ khỏi đây.
const localOnlyEntities = <String>{'member', 'attachment'};

/// Loại thực thể KHÔNG gộp các `update` liên tiếp: Rules của bình luận từ chối một lần ghi trộn hai việc (sửa lời, đã xử lý, gắn lại).
const uncoalescedEntities = <String>{'comment'};

/// Bản gốc chung của ghi chú để gộp ba bên: bản ngay trước thay đổi chưa đồng bộ ĐẦU TIÊN ([before] nếu chưa có thay đổi nào đang chờ).
/// Thay đổi thuộc tính (thư mục, thẻ, màu) cũng phải mang nó: lần gõ chữ sau được gộp vào chính thao tác đó (Q370).
Future<Map<String, Object?>> noteBaseDoc(AppDatabase db, NoteDocument before) async {
  final prior = await db.outbox.pendingBaseDoc('note', before.id);
  return prior == null ? documentPayload(before) : jsonDecode(prior) as Map<String, Object?>;
}

/// Xếp thao tác ghi vào outbox. Gọi BÊN TRONG giao dịch ghi bản ghi gốc của repository để cả hai cùng có hoặc cùng không.
/// Thời gian qua [now], mã thao tác (khóa idempotent gửi lên máy chủ) qua [newOpId].
class OutboxRecorder {
  OutboxRecorder(this.db, {required this.now, required this.newOpId, this.onRecorded, this.localOnly = localOnlyEntities});
  final Set<String> localOnly;
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() newOpId;

  /// Gọi sau mỗi lần xếp hàng (báo bộ điều phối đồng bộ có việc mới). Chạy TRƯỚC khi giao dịch cam kết nên bộ điều phối chỉ hẹn giờ, không gửi ngay.
  final void Function()? onRecorded;

  /// Xếp cả lô thao tác TẠO của các bản ghi vừa sinh mã (nhập hàng loạt, Q354): không có gì để gộp nên ghi thẳng một lượt.
  Future<void> recordCreates(String entity, Iterable<({String id, Map<String, Object?> payload, int baseRevision})> items) async {
    if (!localOnly.contains(entity)) {
      final at = now().toUtc();
      await db.outbox.enqueueNew([
        for (final x in items) OutboxOp(opId: newOpId(), entity: entity, entityId: x.id, kind: OutboxKind.create, payload: jsonEncode(x.payload), baseRevision: x.baseRevision, createdAt: at),
      ]);
    }
    onRecorded?.call();
  }

  Future<void> record({required String entity, required String entityId, required OutboxKind kind, required Map<String, Object?> payload, required int baseRevision, Map<String, Object?>? baseDoc}) async {
    if (localOnly.contains(entity)) {
      onRecorded?.call(); // vẫn báo có ghi cục bộ để giao diện làm mới
      return;
    }
    final op = OutboxOp(
      opId: newOpId(),
      entity: entity,
      entityId: entityId,
      kind: kind,
      payload: jsonEncode(payload),
      baseRevision: baseRevision,
      createdAt: now().toUtc(),
      baseDoc: baseDoc == null ? null : jsonEncode(baseDoc),
    );
    // Các `update` liên tiếp chưa gửi gộp thành một (tiết kiệm ghi, SYNC-DESIGN §3.3); còn lại xếp hàng như thường.
    if (uncoalescedEntities.contains(entity) || !await db.outbox.coalesceUpdate(op)) await db.outbox.enqueue(op);
    onRecorded?.call();
  }
}
