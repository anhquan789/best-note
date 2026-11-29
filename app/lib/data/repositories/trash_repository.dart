import '../models/note.dart';

/// Thùng rác của không gian hiện tại. M2: bản thật đọc `trashedAt` từ Firestore/Drift.
/// Lỗi (mất mạng...) được báo bằng [TrashException]; xóa vĩnh viễn cần mạng.
/// Quyền (khôi phục: editor+, xóa vĩnh viễn: admin+) PHẢI được thực thi bằng Firestore Security Rules ở M2;
/// kiểm tra ở giao diện chỉ để ẩn nút.
abstract class TrashRepository {
  Future<List<TrashedNote>> load();
  Future<void> restore(String id);

  /// Đưa ghi chú vừa khôi phục trở lại thùng rác (nút "Hoàn tác").
  Future<void> undoRestore(String id);
  Future<void> purge(String id);
}

class TrashException implements Exception {
  const TrashException(this.message);
  final String message;
  @override
  String toString() => message;
}
