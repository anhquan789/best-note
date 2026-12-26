import '../firebase/doc_store.dart';
import '../repositories/auth_repository.dart';

/// Xóa dữ liệu đám mây của một tài khoản Ở MÁY KHÁCH (gói Spark không có Cloud Functions), theo `docs/SYNC-DESIGN.md` §5 hàng "Xóa tài khoản".
/// Thứ tự cố định: (1) ghi cờ `deletionRequestedAt` ở `users/{uid}` (Rules chỉ cho xóa `p_<uid>` khi cờ đã đặt), (2) xóa từng tài liệu của không gian
/// cá nhân theo lô, kể cả tombstone, (3) đánh dấu `deletionDataClearedAt`, (4) xóa thành viên rồi không gian, (5) xóa `users/{uid}`.
/// Không nguyên tử: dừng giữa chừng thì chạy lại [run] là tiếp tục (mọi bước đều lặp lại được). Tên cờ, danh sách bộ sưu tập và cỡ lô lấy theo
/// khối `accountDelete` của `firebase/permissions.json` (test khớp với Rules).
class AccountDeletionService {
  AccountDeletionService({
    required this.store,
    required this.uid,
    int batchSize = defaultBatchSize,
  }) : batchSize = batchSize < 1 ? 1 : batchSize;

  static const flagField = 'deletionRequestedAt';
  static const dataClearedField = 'deletionDataClearedAt';
  static const collections = [
    'notes',
    'events',
    'tasks',
    'tags',
    'templates',
    'eventNotes',
    'folders',
  ];
  static const defaultBatchSize = 500;

  final DocStore store;
  final String uid;
  final int batchSize;

  String get _user => 'users/$uid';
  String get _workspace => 'workspaces/p_$uid';

  /// Chạy (hoặc chạy tiếp) toàn bộ. Ném [DocUnavailable] (mạng, thử lại sau) hoặc [DocPermissionDenied] (Rules từ chối) và dừng tại chỗ đó.
  Future<void> run() async {
    await store.commit([
      DocWrite.set(_user, {flagField: serverTimestamp}),
    ]);
    final profile = await store.get(_user);
    if (profile != null && profile[dataClearedField] == null) {
      // Chưa từng đồng bộ thì không có không gian: không còn gì để dọn (Rules cho đọc "không có" khi đã đặt cờ).
      if (await store.get(_workspace) != null) {
        for (final c in collections) {
          await _clear('$_workspace/$c');
        }
      }
      await store.commit([
        DocWrite.set(_user, {dataClearedField: serverTimestamp}),
      ]);
    }
    await store.commit([DocWrite.delete('$_workspace/members/$uid')]);
    await store.commit([DocWrite.delete(_workspace)]);
    await store.commit([DocWrite.delete(_user)]);
  }

  Future<void> _clear(String collectionPath) async {
    while (true) {
      final docs = await store.list(collectionPath, limit: batchSize);
      if (docs.isEmpty) return;
      await store.commit([for (final d in docs) DocWrite.delete(d.path)]);
    }
  }
}

/// Dấu "đang xóa tài khoản" lưu ở máy (không ở đám mây): có dấu thì lần mở sau tiếp tục, không có thì KHÔNG gọi mạng.
abstract class PendingDeletionMarker {
  bool get isSet;
  Future<void> set();
  Future<void> clear();
}

/// Điều phối xóa tài khoản: thu hồi quyền nhà cung cấp (Apple) → rời không gian chung → tắt đồng bộ → đánh dấu → xóa đám mây → xóa tài khoản đăng nhập → bỏ dấu. Dữ liệu trên máy KHÔNG bị đụng.
class AccountDeleter {
  AccountDeleter({
    required this.service,
    required this.auth,
    required this.marker,
    required this.stopSync,
    this.leaveShared,
  });

  /// Rời các không gian chung; chạy trước mọi bước xóa để bị chặn (còn làm chủ) thì chưa xóa gì.
  final Future<void> Function()? leaveShared;
  final AccountDeletionService service;
  final AccountAuth auth;
  final PendingDeletionMarker marker;

  /// Tắt đồng bộ của tài khoản này để bộ đẩy không dựng lại tài liệu vừa xóa.
  final void Function() stopSync;

  /// Lỗi đám mây ([DocUnavailable], [DocPermissionDenied]) hoặc đăng nhập ([AuthException], ví dụ cần đăng nhập lại) được ném ra;
  /// dấu còn nguyên để chạy lại là tiếp tục.
  Future<void> run() async {
    // Đã có dấu nghĩa là bước này xong từ lượt trước (dấu chỉ đặt sau nó): chạy tiếp không gọi lại hàm đòi đăng nhập gần đây.
    // Thu hồi Apple đi trước: lỗi thì chưa làm gì không quay lại được (rời không gian chung phải được mời lại mới vào được).
    if (!marker.isSet) {
      await auth.revokeProviderAccess();
      await leaveShared?.call();
    }
    stopSync();
    await marker.set();
    await service.run();
    await auth.deleteAccount();
    await marker.clear();
  }

  /// Gọi lúc mở app: có dấu thì chạy tiếp; lỗi được nuốt (mở app không được hỏng), dấu giữ nguyên. Trả true nếu đã xóa xong.
  Future<bool> resumeIfPending() async {
    if (!marker.isSet) return false;
    try {
      await run();
      return true;
    } catch (_) {
      return false;
    }
  }
}
