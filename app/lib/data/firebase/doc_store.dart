/// Cổng tối thiểu tới kho tài liệu kiểu Firestore. Cổng đồng bộ ([FirestoreRemoteGateway]) chỉ nói chuyện qua đây, nên:
/// kiểm được bằng bản trong bộ nhớ (mọi lần chạy test) và bản Emulator (job CI `emulator`); bản dùng plugin `cloud_firestore`
/// là một lớp mỏng viết sau, ở lát nối vào ứng dụng (xem `docs/SYNC-DESIGN.md` §6).
///
/// Đường dẫn là đường dẫn đầy đủ, ví dụ `workspaces/p_<uid>/folders/<id>`. Giá trị được phép: chuỗi, số nguyên, số thực, bool,
/// null, [DateTime] (UTC), mảng, bản đồ, và [serverTimestamp].
abstract class DocStore {
  /// Tài liệu hoặc null nếu chưa có.
  Future<Map<String, Object?>?> get(String path);

  /// Các tài liệu trong bộ sưu tập [collectionPath] có trường [field] đúng bằng [isEqualTo] (null khớp giá trị null tường minh).
  Future<List<DocSnap>> where(String collectionPath, String field, Object? isEqualTo);

  /// Áp dụng tất cả hoặc không gì cả.
  Future<void> commit(List<DocWrite> writes);
}

class DocSnap {
  const DocSnap({required this.path, required this.data});
  final String path;
  final Map<String, Object?> data;
  String get id => path.substring(path.lastIndexOf('/') + 1);
}

/// Một thao tác ghi. [merge] true: chỉ đặt các trường đã cho (giữ trường khác); false: thay cả tài liệu.
class DocWrite {
  const DocWrite.set(this.path, this.data, {this.merge = true});
  final String path;
  final Map<String, Object?> data;
  final bool merge;
}

/// Dấu "giờ do máy chủ đặt" (đồng hồ máy khách không đáng tin). Kho thay bằng [DateTime] UTC khi ghi.
final class ServerTimestamp {
  const ServerTimestamp._();
}

const serverTimestamp = ServerTimestamp._();

/// Mất mạng, hết thời gian, máy chủ chưa sẵn sàng: thử lại sau.
class DocUnavailable implements Exception {
  const DocUnavailable();
  @override
  String toString() => 'DocUnavailable';
}

/// Rules từ chối (không đủ quyền): không thử lại.
class DocPermissionDenied implements Exception {
  const DocPermissionDenied();
  @override
  String toString() => 'DocPermissionDenied';
}
