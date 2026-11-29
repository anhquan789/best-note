import '../models/tag.dart';

/// Thẻ của không gian hiện tại. M2: bản thật đọc/ghi Firestore (`workspaces/{wid}/tags`, hoặc mảng trên ghi chú).
/// Quyền (tạo/sửa/xóa thẻ: editor+) PHẢI do Security Rules thực thi; ràng buộc tên trùng cần cả phía máy chủ.
abstract class TagsRepository {
  Future<List<Tag>> load();
  Future<Tag> create(String name, int colorIndex);
  Future<void> update(String id, {required String name, required int colorIndex});

  /// Xóa thẻ và gỡ nó khỏi mọi ghi chú.
  Future<void> delete(String id);

  /// Gộp: ghi chú của thẻ [fromId] chuyển sang [toId] (không nhân đôi nếu đã có), rồi xóa thẻ [fromId].
  Future<void> merge(String fromId, String toId);
}

class TagException implements Exception {
  const TagException(this.message);
  final String message;
  @override
  String toString() => message;
}
