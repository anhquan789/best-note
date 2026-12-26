import 'dart:ui' show Locale;

import '../../core/models/workspace_role.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/role_l10n.dart';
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

  /// Đổi tên hiển thị của thành viên [id] (người dùng sửa hồ sơ của chính mình). Không còn thì ném [MemberException].
  Future<void> setDisplayName(String id, String name);

  /// Xóa thành viên [id] khỏi không gian. Ghi chú họ đã tạo vẫn ở lại cho team. Không còn thì ném [MemberException].
  Future<void> remove(String id);
}

class MemberException implements Exception {
  const MemberException(this.message) : remote = null;

  /// Vai trò đã bị đổi ở nơi khác; [remote] là thành viên ở bản mới nhất.
  MemberException.conflict(Member this.remote) : message = _conflictMessage(remote);

  /// Thông báo tiếng Việt từ ARB; `errMsg` nhận ra mẫu câu này và dịch cả tên vai trò sang ngôn ngữ đang chọn.
  static String _conflictMessage(Member m) {
    final vi = lookupAppLocalizations(const Locale('vi'));
    return vi.errRoleChangedElsewhere(m.name.isEmpty ? vi.memberUnnamed : m.name, vi.roleName(m.role));
  }
  final String message;
  final Member? remote;

  bool get isConflict => remote != null;
  @override
  String toString() => message;
}
