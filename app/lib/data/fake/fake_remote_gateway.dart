import 'dart:convert';

import '../db/outbox_op.dart';
import '../sync/remote_gateway.dart';

/// Cổng giả điều khiển được cho test và debug (không có mạng thật): tuân theo hợp đồng của [RemoteGateway]
/// (idempotent theo `opId`, so sánh-và-đặt theo revision, từ chối khi bị thu hồi quyền).
class FakeRemoteGateway implements RemoteGateway {
  /// false = mất mạng (mọi lần đẩy ném [RemoteUnavailable]).
  bool online = true;

  /// Các thao tác máy chủ đã áp dụng, theo thứ tự (mỗi `opId` tối đa một lần).
  final applied = <OutboxOp>[];

  /// Tổng số lần `push` được gọi (kể cả lần lỗi).
  int pushAttempts = 0;

  final _revisions = <String, int>{};
  final _payloads = <String, String>{};
  final _results = <String, PushOk>{};
  final _revoked = <String>{};
  var _failNext = 0, _dropResponse = 0;
  int? _passThenFail;
  String? _unexpected;

  String _key(String entity, String id) => '$entity/$id';

  int revisionOf(String entity, String id) => _revisions[_key(entity, id)] ?? 0;

  /// Đặt trạng thái máy chủ cho một bản ghi (để dựng tình huống xung đột).
  void setServer(String entity, String id, {required int revision, required String payload}) {
    _revisions[_key(entity, id)] = revision;
    _payloads[_key(entity, id)] = payload;
  }

  void revokeAccess(String entity, String id) => _revoked.add(_key(entity, id));

  /// [n] lần đẩy kế tiếp mất mạng, rồi tự khỏi.
  void failNext(int n) => _failNext = n;

  /// [n] lần đẩy kế tiếp: máy chủ ÁP DỤNG nhưng phản hồi bị mất (máy khách nhận [RemoteUnavailable]).
  void dropResponseNext(int n) => _dropResponse = n;

  /// Cho [n] lần đẩy thành công, lần kế tiếp mất mạng MỘT lần rồi hết.
  void failAfterPushes(int n) => _passThenFail = n;

  /// Lần đẩy kế tiếp ném lỗi không phải lỗi mạng (kiểm tra bộ đồng bộ không sập).
  void throwUnexpectedNext(String message) => _unexpected = message;

  /// Hợp đồng: bản máy chủ trong xung đột là JSON kèm `revision` để người dùng gộp rồi lưu lại đúng cơ sở.
  static String _withRevision(String payload, int revision) {
    Object? v;
    try {
      v = jsonDecode(payload);
    } catch (_) {}
    return jsonEncode({if (v is Map<String, Object?>) ...v, 'revision': revision});
  }

  @override
  Future<PushResult> push(OutboxOp op) async {
    pushAttempts++;
    if (_unexpected != null) {
      final m = _unexpected!;
      _unexpected = null;
      throw StateError(m);
    }
    if (!online) throw const RemoteUnavailable();
    if (_failNext > 0) {
      _failNext--;
      throw const RemoteUnavailable();
    }
    if (_passThenFail != null) {
      if (_passThenFail! > 0) {
        _passThenFail = _passThenFail! - 1;
      } else {
        _passThenFail = null;
        throw const RemoteUnavailable();
      }
    }
    final key = _key(op.entity, op.entityId);
    final done = _results[op.opId];
    if (done != null) return done; // gửi trùng gói: cùng kết quả, không áp dụng lần hai
    if (_revoked.contains(key)) return const PushRejected('Bạn không còn quyền sửa bản ghi này');
    final rev = revisionOf(op.entity, op.entityId);
    // base âm = thực thể không có revision (ghi đè theo người ghi sau): bỏ qua so sánh-và-đặt.
    if (op.baseRevision >= 0 && op.baseRevision != rev) return PushConflict(_withRevision(_payloads[key] ?? '{}', rev));
    final result = PushOk(rev + op.bumps);
    _revisions[key] = rev + op.bumps;
    _payloads[key] = op.payload;
    applied.add(op);
    _results[op.opId] = result;
    if (_dropResponse > 0) {
      _dropResponse--;
      throw const RemoteUnavailable('Mất phản hồi từ máy chủ');
    }
    return result;
  }
}
