import '../workspace/danger_policy.dart';
import '../workspace/workspace_policy.dart';

/// Quản trị không gian làm việc (tên, màu, danh sách không gian của tôi). M1: bản thật đọc/ghi Firestore.
abstract class WorkspaceAdminRepository {
  Future<List<WorkspaceSummary>> loadAll();

  /// Đổi tên và màu của [id]. Chỉ chủ sở hữu/quản trị viên; Security Rules mới là chốt chặn thật.
  Future<void> updateInfo(String id, {required String name, required int colorIndex});

  /// Chuyển quyền chủ sở hữu của [id] cho [toMemberId]; chủ cũ thành Quản trị viên. M1: Cloud Function (Security Rules không cho client tự đổi).
  Future<void> transferOwnership(String id, String toMemberId);

  /// Rời [id]. [wipeLocal]: xóa dữ liệu đã tải của không gian này khỏi máy.
  Future<void> leave(String id, {required bool wipeLocal});

  /// Yêu cầu xóa [id] (máy chủ kiểm lại tên). Trả hạn hoàn tác; hết hạn thì dữ liệu bị xóa theo chính sách giữ dữ liệu.
  Future<DeletionPlan> scheduleDelete(String id, {required String typedName});

  /// Hoàn tác yêu cầu xóa còn trong hạn.
  Future<void> undoDelete(String id);
}

enum WorkspaceAdminError { unavailable, forbidden, needsNetwork, emptyName, nameTooLong, notFound, removed, ownerMustTransfer, onlyMember, notMember, nameMismatch, invalidTarget, undoExpired, pendingDeletion, recentLoginRequired, limitReached }

class WorkspaceAdminException implements Exception {
  const WorkspaceAdminException(this.error);
  final WorkspaceAdminError error;
  @override
  String toString() => 'WorkspaceAdminException($error)';
}

/// Độ dài tên tối đa (ký tự, sau khi bỏ khoảng trắng hai đầu).
const workspaceNameMax = 60;
