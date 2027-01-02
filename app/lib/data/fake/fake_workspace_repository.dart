import '../../core/models/workspace_role.dart';
import '../errors/err_code.dart';
import '../models/invite.dart';
import '../repositories/workspace_repository.dart';

/// Bản giả lập cho tới M1 (Firebase). Token đặc biệt dùng để thử từng trạng thái:
/// `expired`, `revoked`, `member`, `wrong`, `viewer`, `commenter`, `invalid` (không tìm thấy), `error` (lỗi mạng).
/// Tên không gian chính xác là `lỗi mạng` sẽ làm việc tạo thất bại.
class FakeWorkspaceRepository implements WorkspaceRepository {
  static Invite _demo(InviteStatus status, {WorkspaceRole role = WorkspaceRole.editor}) => Invite(
      status: status, role: role, workspaceName: 'Studio Hoa Mai', inviterName: 'Linh Trần', memberCount: 6, sentTo: 'yamada@example.com', currentEmail: 'quan@example.com');

  @override
  Future<Invite> loadInvite(String token, {required bool signedIn}) async {
    await Future<void>.delayed(const Duration(milliseconds: 600));
    switch (token) {
      case 'error':
        throw WorkspaceException(ErrCode.inviteLoadFail.msg);
      case 'invalid':
        return _demo(InviteStatus.notFound);
      case 'expired':
        return _demo(InviteStatus.expired);
      case 'revoked':
        return _demo(InviteStatus.revoked);
    }
    if (!signedIn) return _demo(InviteStatus.needLogin);
    return switch (token) {
      'member' => _demo(InviteStatus.alreadyMember, role: WorkspaceRole.owner),
      'wrong' => _demo(InviteStatus.wrongAccount),
      'viewer' => _demo(InviteStatus.valid, role: WorkspaceRole.viewer),
      'commenter' => _demo(InviteStatus.valid, role: WorkspaceRole.commenter),
      _ => _demo(InviteStatus.valid),
    };
  }

  @override
  Future<void> acceptInvite(String token) => Future<void>.delayed(const Duration(milliseconds: 900));

  @override
  Future<void> createWorkspace({required String name, required int colorIndex, required String icon}) async {
    await Future<void>.delayed(const Duration(milliseconds: 950));
    if (name.trim() == 'lỗi mạng') throw WorkspaceException(ErrCode.workspaceCreateFail.msg);
  }
}
