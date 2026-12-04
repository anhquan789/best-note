import '../workspace/workspace_policy.dart';

/// Quản trị không gian làm việc (tên, màu, danh sách không gian của tôi). M1: bản thật đọc/ghi Firestore.
abstract class WorkspaceAdminRepository {
  Future<List<WorkspaceSummary>> loadAll();

  /// Đổi tên và màu của [id]. Chỉ chủ sở hữu/quản trị viên; Security Rules mới là chốt chặn thật.
  Future<void> updateInfo(String id, {required String name, required int colorIndex});
}

enum WorkspaceAdminError { unavailable, forbidden, needsNetwork, emptyName, nameTooLong, notFound, removed }

class WorkspaceAdminException implements Exception {
  const WorkspaceAdminException(this.error);
  final WorkspaceAdminError error;
  @override
  String toString() => 'WorkspaceAdminException($error)';
}

/// Độ dài tên tối đa (ký tự, sau khi bỏ khoảng trắng hai đầu).
const workspaceNameMax = 60;
