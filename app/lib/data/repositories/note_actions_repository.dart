import '../../core/models/workspace_role.dart';

/// Thao tác trên một ghi chú trong danh sách (SCR-NOTE-ACTIONS). Quyền thật phải do Security Rules thực thi;
/// [NoteActionPermissions] chỉ để ẩn/khóa nút ở giao diện.
abstract class NoteActionsRepository {
  /// Số ghi chú ghim tối đa.
  static const maxPinned = 5;

  /// Ném [NoteActionException.pinLimit] khi đã đủ [maxPinned].
  Future<void> pin(String id);
  Future<void> unpin(String id);

  /// [folderId] rỗng = đưa ra ngoài thư mục.
  Future<void> moveToFolder(String id, String folderId);
  Future<void> setTags(String id, List<String> tagIds);

  /// Nhân đôi thành ghi chú mới (id mới, tiêu đề "… (bản sao)", không ghim), trả về id mới.
  Future<String> duplicate(String id);

  /// Xóa mềm vào thùng rác.
  Future<void> trash(String id);
}

enum NoteActionError { pinLimit, notFound }

class NoteActionException implements Exception {
  const NoteActionException(this.error);
  const NoteActionException.pinLimit() : error = NoteActionError.pinLimit;
  final NoteActionError error;
  @override
  String toString() => 'NoteActionException($error)';
}

/// Quyền theo vai trò: ghim là riêng của mỗi người nên ai cũng dùng được; còn lại cần quyền sửa.
class NoteActionPermissions {
  const NoteActionPermissions(this.role);
  final WorkspaceRole role;
  bool get canPin => throw UnimplementedError();
  bool get canMove => throw UnimplementedError();
  bool get canTag => throw UnimplementedError();
  bool get canDuplicate => throw UnimplementedError();
  bool get canDelete => throw UnimplementedError();
}
