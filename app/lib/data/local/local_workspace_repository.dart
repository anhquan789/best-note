import '../errors/err_code.dart';
import '../models/invite.dart';
import '../repositories/workspace_repository.dart';
import 'local_workspace_store.dart';

/// Không gian làm việc cho bản release khi chưa nối máy chủ (R0): tạo không gian cá nhân chạy cục bộ (không gọi mạng);
/// lời mời cần máy chủ nên báo "chưa khả dụng" thay vì chấp nhận mọi token như bản giả.
class LocalWorkspaceRepository implements WorkspaceRepository {
  LocalWorkspaceRepository({this.store});
  final LocalWorkspaceStore? store;

  @override
  Future<Invite> loadInvite(String token, {required bool signedIn}) async => throw WorkspaceException(ErrCode.featureUnavailable.msg);

  @override
  Future<void> acceptInvite(String token) async => throw WorkspaceException(ErrCode.featureUnavailable.msg);

  @override
  Future<void> createWorkspace({required String name, required int colorIndex, required String icon}) async => store?.save(name: name, colorIndex: colorIndex, icon: icon);
}
