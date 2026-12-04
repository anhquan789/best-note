import '../versions/version_history.dart';

/// Lịch sử phiên bản của ghi chú (SCR-VER-LIST/VIEW/RESTORE, Gói WP-06). Bản thật lưu ở máy chủ (D-48: khôi phục cần mạng); bản giả cho debug và test.
/// Quyền khôi phục (editor+) PHẢI do Security Rules thực thi; giao diện chỉ ẩn/khóa nút.
abstract class VersionsRepository {
  /// Toàn bộ phiên bản của ghi chú (thứ tự bất kỳ; dùng `newestFirst`). Ném [VersionException] nếu không tải được.
  Future<List<DocVersion>> history(String noteId);

  /// Khôi phục = TẠO phiên bản mới mang nội dung của [versionId]; không ghi đè hay xóa lịch sử. Trả về phiên bản mới.
  Future<DocVersion> restore(String noteId, String versionId, {required String actorId});

  /// Đặt/sửa/xóa (name null hoặc rỗng) tên phiên bản; không đổi nội dung. Ném [VersionException] nếu không có phiên bản hoặc không lưu được.
  Future<DocVersion> rename(String noteId, String versionId, String? name);
}

enum VersionError { notFound, needsNetwork, forbidden, failed }

class VersionException implements Exception {
  const VersionException(this.error);
  final VersionError error;
  @override
  String toString() => 'VersionException($error)';
}
