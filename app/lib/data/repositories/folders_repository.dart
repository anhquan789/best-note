import '../models/folder.dart';

/// Thư mục của không gian hiện tại. M2: bản thật đọc/ghi Firestore (`workspaces/{wid}/folders`).
/// Quyền (tạo/sửa/xóa/đổi thứ tự: editor+) PHẢI được Security Rules thực thi; ẩn nút ở giao diện không phải kiểm soát truy cập.
abstract class FoldersRepository {
  Future<List<Folder>> load();
  Future<Folder> create(String name, int colorIndex);
  Future<void> update(String id, {required String name, required int colorIndex});
  Future<void> reorder(List<String> idsInOrder);

  /// Xóa thư mục; ghi chú bên trong chuyển ra "Không thư mục" hoặc vào thùng rác.
  Future<void> delete(String id, {required bool notesToTrash});
}

class FolderException implements Exception {
  const FolderException(this.message);
  final String message;
  @override
  String toString() => message;
}
