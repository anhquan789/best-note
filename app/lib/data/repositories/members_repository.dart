import '../../core/models/workspace_role.dart';
import '../models/member.dart';

/// Thành viên của không gian hiện tại. M1: bản thật đọc `workspaces/{wid}/members`.
/// Quyền đổi vai trò (chủ sở hữu: mọi vai trò trừ chủ; quản trị viên: chỉ editor/commenter/viewer, không đụng chủ/quản trị viên)
/// PHẢI do Security Rules hoặc Cloud Function thực thi; kiểm ở notifier chỉ để báo lỗi sớm.
abstract class MembersRepository {
  Future<List<Member>> load();
  Future<List<PendingInvite>> loadPending();

  /// So sánh-và-đặt: ghi vai trò [to] CHỈ khi vai trò hiện tại đúng là [expected] (người dùng đã thấy vai trò đó).
  /// Khác thì ném [MemberException.conflict] kèm thành viên ở bản mới; từ chối khác (mất quyền, đã rời…) ném [MemberException].
  Future<void> setRole(String id, {required WorkspaceRole expected, required WorkspaceRole to});

  /// Xóa thành viên [id] khỏi không gian. Ghi chú họ đã tạo vẫn ở lại cho team. Không còn thì ném [MemberException].
  Future<void> remove(String id);
}

class MemberException implements Exception {
  const MemberException(this.message) : remote = null;

  /// Vai trò đã bị đổi ở nơi khác; [remote] là thành viên ở bản mới nhất.
  MemberException.conflict(Member this.remote) : message = 'Vai trò của ${remote.name} vừa được đổi thành ${remote.role.label}';
  final String message;
  final Member? remote;

  bool get isConflict => remote != null;
  @override
  String toString() => message;
}
