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

  /// Các tài liệu của bộ sưu tập [collectionPath] có trường `updatedAt`, sắp theo `(updatedAt, mã tài liệu)` tăng dần, nằm SAU HẲN [after]
  /// (null = từ đầu), tối đa [limit]. Tài liệu thiếu `updatedAt` không có mặt. Dùng để kéo về theo con trỏ (SYNC-DESIGN §3.1).
  Future<List<DocSnap>> pageByUpdated(String collectionPath, {DocCursor? after, required int limit});

  /// Tối đa [limit] tài liệu đầu của bộ sưu tập [collectionPath] (không bảo đảm thứ tự; kể cả tombstone). Dùng để dọn dần khi xóa tài khoản.
  Future<List<DocSnap>> list(String collectionPath, {required int limit});

  /// Áp dụng tất cả hoặc không gì cả (gồm cả lệnh xóa, [DocWrite.delete]).
  Future<void> commit(List<DocWrite> writes);

  /// Giao dịch đọc-rồi-ghi: mọi lần đọc qua [DocTxn.get] đi TRƯỚC mọi lần ghi; các lần ghi chỉ có hiệu lực (nguyên tử) khi [body] hoàn tất,
  /// ném lỗi thì không ghi gì và lỗi được ném lại. Nếu tài liệu đã đọc bị người khác đổi trước lúc cam kết, bản thật sẽ chạy lại [body].
  Future<T> runTransaction<T>(Future<T> Function(DocTxn txn) body);
}

/// Kho nghe được thay đổi (Q206). Tách riêng để kho không nghe được (và bản giả trong test) không phải cài.
abstract class LiveDocStore implements DocStore {
  /// Tối đa [limit] tài liệu của bộ sưu tập (theo mã tài liệu), phát lại mỗi khi đổi. Chỉ phát bản từ MÁY CHỦ, không phát bản nhớ tạm.
  /// Lỗi: [DocPermissionDenied] hoặc [DocUnavailable]. Hủy đăng ký thì ngừng đọc.
  Stream<List<DocSnap>> watch(String collectionPath, {required int limit});
}

/// Firestore từ chối (invalid-argument) truy vấn có `limit` lớn hơn số này.
const maxQueryLimit = 10000;

/// Kho đọc được một bộ sưu tập theo trang (Q210). Tách riêng như [LiveDocStore].
abstract class PagedDocStore implements DocStore {
  /// Tối đa [limit] tài liệu theo mã tài liệu tăng dần, SAU HẲN [afterId] (null = từ đầu).
  Future<List<DocSnap>> pageById(String collectionPath, {String? afterId, required int limit});
}

/// Một giao dịch đang chạy (xem [DocStore.runTransaction]).
abstract class DocTxn {
  Future<Map<String, Object?>?> get(String path);

  /// Xếp một lần ghi; áp dụng khi giao dịch cam kết.
  void set(String path, Map<String, Object?> data, {bool merge = true});
}

/// Vị trí trong thứ tự `(updatedAt, mã tài liệu)`; mã tài liệu phá hòa khi nhiều tài liệu cùng giờ máy chủ.
class DocCursor {
  const DocCursor(this.updatedAt, this.docId);
  final DateTime updatedAt;
  final String docId;
}

class DocSnap {
  const DocSnap({required this.path, required this.data});
  final String path;
  final Map<String, Object?> data;
  String get id => path.substring(path.lastIndexOf('/') + 1);
}

/// Một thao tác ghi. [merge] true: chỉ đặt các trường đã cho (giữ trường khác); false: thay cả tài liệu.
class DocWrite {
  const DocWrite.set(this.path, this.data, {this.merge = true}) : isDelete = false;

  /// Xóa tài liệu; xóa tài liệu chưa có không phải lỗi.
  const DocWrite.delete(this.path)
      : data = const {},
        merge = false,
        isDelete = true;
  final String path;
  final Map<String, Object?> data;
  final bool merge;
  final bool isDelete;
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

/// Máy chủ không nhận DỮ LIỆU (invalid-argument, ví dụ mảng lồng trong mảng): gửi lại cũng vậy nên không thử lại.
class DocInvalid implements Exception {
  const DocInvalid([this.detail = '']);
  final String detail;
  @override
  String toString() => 'DocInvalid $detail';
}

/// Rules từ chối (không đủ quyền): không thử lại.
class DocPermissionDenied implements Exception {
  const DocPermissionDenied({this.op, this.path});

  /// Thao tác (`get`, `list`, `commit`...) và đường dẫn tài liệu/bộ sưu tập bị từ chối, nếu biết: hiện ở "Chi tiết kỹ thuật" để chỉ đúng chỗ.
  final String? op, path;

  @override
  String toString() => op == null && path == null ? 'DocPermissionDenied' : 'DocPermissionDenied(${[?op, ?path].join(' ')})';
}
