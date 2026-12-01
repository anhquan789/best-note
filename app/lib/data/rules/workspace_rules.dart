import '../../core/models/workspace_role.dart';
import '../models/member.dart';

/// Kết quả kiểm tra một thao tác quản trị không gian: hợp lệ hoặc lỗi kèm mã (cho test/logic) và thông báo tiếng Việt (cho người dùng).
sealed class RuleResult {
  const RuleResult();
}

class RuleOk extends RuleResult {
  const RuleOk();
}

class RuleError extends RuleResult {
  const RuleError(this.code, this.message);
  final RuleCode code;
  final String message;
}

enum RuleCode { notOwner, targetNotMember, targetIsSelf, ownerMustTransfer, onlyMemberDeleteInstead, insufficientRole, nameMismatch, noOwner, multipleOwners }

/// Các quy tắc này là kiểm tra SỚM ở app (báo lỗi rõ ràng, không gửi thao tác chắc chắn bị từ chối). Nguồn thực thi thật là Cloud Functions và Security Rules.
const _ok = RuleOk();

Member? _find(List<Member> l, String id) => l.where((m) => m.id == id).firstOrNull;

/// Chuyển quyền chủ sở hữu: chỉ chủ sở hữu hiện tại; người nhận phải là một thành viên khác.
RuleResult checkTransferOwnership(List<Member> members, {required String actorId, required String targetId}) {
  final actor = _find(members, actorId);
  if (actor == null || actor.role != WorkspaceRole.owner) return const RuleError(RuleCode.notOwner, 'Chỉ Chủ sở hữu mới chuyển được quyền sở hữu.');
  if (targetId == actorId) return const RuleError(RuleCode.targetIsSelf, 'Bạn đang là Chủ sở hữu rồi. Hãy chọn một thành viên khác.');
  if (_find(members, targetId) == null) return const RuleError(RuleCode.targetNotMember, 'Người nhận phải đang là thành viên của không gian này.');
  return _ok;
}

/// Người nhận thành Chủ sở hữu, chủ cũ thành Quản trị viên; luôn đúng MỘT chủ sở hữu. Đầu vào không hợp lệ thì trả về danh sách không đổi.
List<Member> applyOwnershipTransfer(List<Member> members, {required String fromId, required String toId}) {
  if (checkTransferOwnership(members, actorId: fromId, targetId: toId) is! RuleOk) return List.of(members);
  return [
    for (final m in members)
      if (m.id == toId)
        m.copyWith(role: WorkspaceRole.owner)
      else if (m.id == fromId)
        m.copyWith(role: WorkspaceRole.admin)
      else
        m,
  ];
}

/// Không gian phải luôn có đúng một chủ sở hữu; trả về mã vi phạm hoặc null nếu hợp lệ.
RuleCode? findOwnershipIssue(List<Member> members) {
  final n = members.where((m) => m.role == WorkspaceRole.owner).length;
  if (n == 0) return RuleCode.noOwner;
  if (n > 1) return RuleCode.multipleOwners;
  return null;
}

/// Rời không gian: chủ sở hữu phải chuyển quyền trước (nếu là thành viên duy nhất thì chỉ có thể xóa không gian).
RuleResult checkLeave(List<Member> members, {required String memberId}) {
  final m = _find(members, memberId);
  if (m == null) return const RuleError(RuleCode.targetNotMember, 'Bạn không còn là thành viên của không gian này.');
  if (m.role == WorkspaceRole.owner) {
    return members.length == 1
        ? const RuleError(RuleCode.onlyMemberDeleteInstead, 'Bạn là thành viên duy nhất. Muốn bỏ không gian này, hãy xóa nó.')
        : const RuleError(RuleCode.ownerMustTransfer, 'Hãy chuyển quyền Chủ sở hữu cho người khác trước khi rời.');
  }
  return _ok;
}

List<Member> applyLeave(List<Member> members, {required String memberId}) => checkLeave(members, memberId: memberId) is RuleOk ? [for (final m in members) if (m.id != memberId) m] : List.of(members);

/// Xóa thành viên: Chủ sở hữu xóa được mọi người khác; Quản trị viên chỉ xóa được người có vai trò thấp hơn (không đụng Chủ sở hữu hay Quản trị viên khác); còn lại không.
/// Tự xóa mình là "rời" (xem [checkLeave]), không phải xóa.
RuleResult checkRemoveMember(List<Member> members, {required String actorId, required String targetId}) {
  final actor = _find(members, actorId), target = _find(members, targetId);
  if (target == null) return const RuleError(RuleCode.targetNotMember, 'Người này không còn trong không gian.');
  if (actorId == targetId) return const RuleError(RuleCode.targetIsSelf, 'Muốn tự rời, hãy dùng "Rời không gian".');
  if (actor == null) return const RuleError(RuleCode.insufficientRole, 'Bạn không có quyền xóa thành viên.');
  if (actor.role == WorkspaceRole.owner) return _ok;
  if (actor.role == WorkspaceRole.admin && target.role.index > WorkspaceRole.admin.index) return _ok;
  return const RuleError(RuleCode.insufficientRole, 'Bạn không có quyền xóa thành viên này.');
}

String _canon(String s) => s.trim().replaceAll(RegExp(r'\s+'), ' ');

/// Xóa không gian: chỉ Chủ sở hữu và phải gõ lại ĐÚNG tên (phân biệt hoa thường; bỏ khoảng trắng thừa). Tên rỗng không bao giờ khớp.
RuleResult checkDeleteWorkspace({required WorkspaceRole role, required String workspaceName, required String typedName}) {
  if (role != WorkspaceRole.owner) return const RuleError(RuleCode.notOwner, 'Chỉ Chủ sở hữu mới xóa được không gian làm việc.');
  final name = _canon(workspaceName);
  if (name.isEmpty || _canon(typedName) != name) return const RuleError(RuleCode.nameMismatch, 'Tên bạn gõ chưa khớp với tên không gian.');
  return _ok;
}
