import 'dart:convert';

import 'package:best_note/data/calendar/offline_queue.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:flutter_test/flutter_test.dart';

OutboxOp op(String id, String entity, OutboxKind kind, {Map<String, Object?> payload = const {}, int seq = 1, OutboxStatus status = OutboxStatus.pending, String? error, DateTime? at}) => OutboxOp(
      opId: id,
      entity: entity,
      entityId: 'id-$id',
      kind: kind,
      payload: jsonEncode(payload),
      baseRevision: 0,
      createdAt: at ?? DateTime.utc(2026, 12, 4, 6, 45),
      seq: seq,
      status: status,
      lastError: error,
    );

void main() {
  test('chỉ giữ thao tác của sự kiện, bỏ ghi chú/việc/thư mục', () {
    final items = offlineItems([
      op('a', 'event', OutboxKind.create, payload: {'title': 'Họp'}),
      op('b', 'note', OutboxKind.update, payload: {'title': 'Ghi chú'}),
      op('c', 'task', OutboxKind.create, payload: {'title': 'Việc'}),
    ]);
    expect(items.map((i) => i.title), ['Họp']);
  });

  test('giữ thứ tự thực hiện theo seq (cũ trước) dù danh sách đưa vào xáo trộn', () {
    final items = offlineItems([
      op('c', 'event', OutboxKind.create, payload: {'title': 'C'}, seq: 3),
      op('a', 'event', OutboxKind.create, payload: {'title': 'A'}, seq: 1),
      op('b', 'event', OutboxKind.create, payload: {'title': 'B'}, seq: 2),
    ]);
    expect(items.map((i) => i.title), ['A', 'B', 'C']);
  });

  test('tiêu đề và màu lấy từ nội dung thao tác; thiếu màu thì 0', () {
    final items = offlineItems([
      op('a', 'event', OutboxKind.update, payload: {'title': 'Retro', 'colorIndex': 4}),
      op('b', 'event', OutboxKind.create, payload: {'title': 'Không màu'}),
    ]);
    expect(items[0].colorIndex, 4);
    expect(items[1].colorIndex, 0);
    expect(items[0].kind, OutboxKind.update);
  });

  test('thao tác xóa không có tiêu đề: tra sự kiện đã biết, không có thì dùng tiêu đề dự phòng', () {
    final items = offlineItems(
      [op('a', 'event', OutboxKind.delete), op('b', 'event', OutboxKind.delete)],
      titleOf: (id) => id == 'id-a' ? 'Họp cũ' : '',
      fallbackTitle: '(Sự kiện đã xóa)',
    );
    expect(items.map((i) => i.title), ['Họp cũ', '(Sự kiện đã xóa)']);
  });

  test('trạng thái: chờ gửi, xung đột, bị từ chối (kèm lý do)', () {
    final items = offlineItems([
      op('a', 'event', OutboxKind.update, payload: {'title': 'A'}),
      op('b', 'event', OutboxKind.update, payload: {'title': 'B'}, status: OutboxStatus.conflict),
      op('c', 'event', OutboxKind.update, payload: {'title': 'C'}, status: OutboxStatus.rejected, error: 'Đã bị xóa'),
    ]);
    expect(items.map((i) => i.state), [OfflineItemState.waiting, OfflineItemState.conflict, OfflineItemState.rejected]);
    expect(items[2].error, 'Đã bị xóa');
    expect(items[0].error, isNull);
  });

  test('nội dung hỏng không làm hỏng danh sách: dùng tiêu đề dự phòng', () {
    final bad = OutboxOp(opId: 'x', entity: 'event', entityId: 'e', kind: OutboxKind.create, payload: '{không phải json', baseRevision: 0, createdAt: DateTime.utc(2026), seq: 1);
    final items = offlineItems([bad], fallbackTitle: '(Không rõ)');
    expect(items.single.title, '(Không rõ)');
  });

  test('danh sách rỗng', () => expect(offlineItems(const []), isEmpty));
}
