import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_remote_gateway.dart';
import 'package:best_note/data/sync/remote_gateway.dart';
import 'package:flutter_test/flutter_test.dart';

OutboxOp _op(String id, {String entity = 'note', String entityId = 'n1', int base = 0, String payload = '{}'}) =>
    OutboxOp(opId: id, entity: entity, entityId: entityId, kind: OutboxKind.update, payload: payload, baseRevision: base, createdAt: DateTime.utc(2026, 11, 20));

void main() {
  test('đẩy thành công: máy chủ áp dụng, revision của bản ghi tăng lên 1', () async {
    final g = FakeRemoteGateway();
    final r = await g.push(_op('a'));
    expect(r, isA<PushOk>());
    expect((r as PushOk).revision, 1);
    expect(g.revisionOf('note', 'n1'), 1);
    expect(g.applied.map((o) => o.opId), ['a']);
  });

  test('gửi trùng gói (cùng opId) cho cùng một kết quả và chỉ áp dụng MỘT lần', () async {
    final g = FakeRemoteGateway();
    final r1 = await g.push(_op('a'));
    final r2 = await g.push(_op('a'));
    expect((r2 as PushOk).revision, (r1 as PushOk).revision);
    expect(g.applied, hasLength(1));
    expect(g.revisionOf('note', 'n1'), 1);
    expect(g.pushAttempts, 2);
  });

  test('revision cơ sở không khớp máy chủ thì xung đột, kèm bản của máy chủ, không áp dụng', () async {
    final g = FakeRemoteGateway()..setServer('note', 'n1', revision: 4, payload: '{"title":"Máy chủ"}');
    final r = await g.push(_op('a', base: 3));
    expect(r, isA<PushConflict>());
    expect((r as PushConflict).remotePayload, '{"title":"Máy chủ","revision":4}', reason: 'bản máy chủ kèm revision để người dùng gộp rồi lưu lại đúng cơ sở');
    expect(g.applied, isEmpty);
  });

  test('bản ghi chưa có trên máy chủ: base 0 là tạo mới', () async {
    final g = FakeRemoteGateway();
    expect(await g.push(_op('a', base: 0)), isA<PushOk>());
    expect(await g.push(_op('b', base: 0)), isA<PushConflict>(), reason: 'đã có revision 1 nên base 0 là cũ');
  });

  test('thu hồi quyền: bị từ chối kèm lý do', () async {
    final g = FakeRemoteGateway()..revokeAccess('note', 'n1');
    final r = await g.push(_op('a'));
    expect(r, isA<PushRejected>());
    expect((r as PushRejected).reason, isNotEmpty);
    expect(g.applied, isEmpty);
  });

  test('mất mạng: ném RemoteUnavailable và không áp dụng; có mạng lại thì gửi được', () async {
    final g = FakeRemoteGateway()..online = false;
    await expectLater(g.push(_op('a')), throwsA(isA<RemoteUnavailable>()));
    expect(g.applied, isEmpty);
    g.online = true;
    expect(await g.push(_op('a')), isA<PushOk>());
  });

  test('failNext(n): n lần đầu mất mạng rồi tự khỏi', () async {
    final g = FakeRemoteGateway()..failNext(2);
    await expectLater(g.push(_op('a')), throwsA(isA<RemoteUnavailable>()));
    await expectLater(g.push(_op('a')), throwsA(isA<RemoteUnavailable>()));
    expect(await g.push(_op('a')), isA<PushOk>());
  });

  test('mất phản hồi: máy chủ ĐÃ áp dụng nhưng máy khách nhận lỗi; gửi lại cùng opId không áp dụng lần hai', () async {
    final g = FakeRemoteGateway()..dropResponseNext(1);
    await expectLater(g.push(_op('a')), throwsA(isA<RemoteUnavailable>()));
    expect(g.applied.map((o) => o.opId), ['a']);
    final r = await g.push(_op('a'));
    expect((r as PushOk).revision, 1);
    expect(g.applied, hasLength(1));
  });
}
