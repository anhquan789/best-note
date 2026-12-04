import '../repositories/workspace_admin_repository.dart';
import '../workspace/workspace_policy.dart';

/// Dữ liệu mẫu: ba không gian (khớp prototype ws-switcher). Chỉ debug và test.
class FakeWorkspaceAdminRepository implements WorkspaceAdminRepository {
  FakeWorkspaceAdminRepository();
  @override
  Future<List<WorkspaceSummary>> loadAll() => throw UnimplementedError();
  @override
  Future<void> updateInfo(String id, {required String name, required int colorIndex}) => throw UnimplementedError();
}
