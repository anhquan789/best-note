import '../../core/models/workspace_role.dart';
import '../repositories/workspace_admin_repository.dart';
import '../workspace/danger_policy.dart';
import '../workspace/workspace_policy.dart';
import 'local_workspace_store.dart';

/// Quản trị không gian cho bản release khi chưa nối máy chủ (R0): một không gian cá nhân lưu cục bộ do chính người dùng làm chủ.
/// Đổi tên/màu được; chuyển quyền, rời, xóa cần máy chủ nên báo chưa khả dụng.
class LocalWorkspaceAdminRepository implements WorkspaceAdminRepository {
  LocalWorkspaceAdminRepository(this.store);
  final LocalWorkspaceStore store;

  @override
  Future<List<WorkspaceSummary>> loadAll() async {
    final w = store.load();
    if (w == null) return const [];
    return [WorkspaceSummary(id: localWorkspaceId, name: w.name, initial: initialOf(w.name), colorIndex: w.colorIndex, role: WorkspaceRole.owner)];
  }

  @override
  Future<void> updateInfo(String id, {required String name, required int colorIndex}) async {
    final cur = store.load();
    await store.save(name: name, colorIndex: colorIndex, icon: cur?.icon ?? 'folder');
  }

  Never _no() => throw const WorkspaceAdminException(WorkspaceAdminError.unavailable);

  @override
  Future<void> transferOwnership(String id, String toMemberId) async => _no();

  @override
  Future<void> leave(String id, {required bool wipeLocal}) async => _no();

  @override
  Future<DeletionPlan> scheduleDelete(String id, {required String typedName}) async => _no();

  @override
  Future<void> undoDelete(String id) async => _no();
}
