import '../../core/models/workspace_role.dart';
import '../models/member.dart';

/// Thành viên của không gian hiện tại. M1: bản thật đọc `workspaces/{wid}/members`.
/// Quyền đổi vai trò (chủ sở hữu: mọi vai trò trừ chủ; quản trị viên: chỉ editor/commenter/viewer, không đụng chủ/quản trị viên)
/// PHẢI do Security Rules hoặc Cloud Function thực thi; kiểm ở notifier chỉ để báo lỗi sớm.
abstract class MembersRepository {
  Future<List<Member>> load();
  Future<List<PendingInvite>> loadPending();

  /// Ghi vai trò mới. Ném [MemberException] nếu bị từ chối (mất quyền, thành viên đã rời…).
  Future<void> setRole(String id, WorkspaceRole role);
}

class MemberException implements Exception {
  const MemberException(this.message);
  final String message;
  @override
  String toString() => message;
}
