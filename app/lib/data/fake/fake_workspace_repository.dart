import '../../core/models/workspace_role.dart';
import '../models/invite.dart';
import '../repositories/workspace_repository.dart';

/// Bản giả lập cho tới M1 (Firebase). Token đặc biệt dùng để thử từng trạng thái:
/// `expired`, `revoked`, `member`, `wrong`, `viewer`, `commenter`, `invalid` (không tìm thấy), `error` (lỗi mạng).
/// Tên không gian chính xác là `lỗi mạng` sẽ làm việc tạo thất bại.
class FakeWorkspaceRepository implements WorkspaceRepository {
  @override
  Future<Invite> loadInvite(String token, {required bool signedIn}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    switch (token) {
      case 'error':
        throw const WorkspaceException('Không tải được lời mời. Kiểm tra mạng rồi thử lại.');
      case 'invalid':
        return const Invite(status: InviteStatus.notFound);
      case 'expired':
        return const Invite(status: InviteStatus.expired);
      case 'revoked':
        return const Invite(status: InviteStatus.revoked);
    }
    if (!signedIn) return const Invite(status: InviteStatus.needLogin);
    return switch (token) {
      'member' => const Invite(status: InviteStatus.alreadyMember, role: WorkspaceRole.owner),
      'wrong' => const Invite(status: InviteStatus.wrongAccount),
      'viewer' => const Invite(status: InviteStatus.valid, role: WorkspaceRole.viewer),
      'commenter' => const Invite(status: InviteStatus.valid, role: WorkspaceRole.commenter),
      _ => const Invite(status: InviteStatus.valid),
    };
  }

  @override
  Future<void> acceptInvite(String token) => Future<void>.delayed(const Duration(milliseconds: 900));

  @override
  Future<void> createWorkspace({required String name, required int colorIndex, required String icon}) async {
    await Future<void>.delayed(const Duration(milliseconds: 950));
    if (name.trim() == 'lỗi mạng') throw const WorkspaceException('Không tạo được không gian. Kiểm tra mạng rồi thử lại.');
  }
}
