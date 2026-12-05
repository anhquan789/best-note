import '../../core/models/workspace_role.dart';
import '../../core/utils/text_fold.dart';
import '../models/member.dart';

/// Thao tác hủy diệt của không gian (xóa, chuyển quyền, rời). Logic thuần.

/// Sau khi xóa, chủ sở hữu còn hoàn tác được trong khoảng này; hết hạn thì dữ liệu bị xóa theo chính sách giữ dữ liệu.
const deletionUndoWindow = Duration(days: 7);

/// Giữ nút xác nhận chuyển quyền đủ lâu mới có hiệu lực (thả sớm thì hủy).
const holdToConfirmDuration = Duration(milliseconds: 1500);

class DeletionPlan {
  const DeletionPlan({required this.requestedAtUtc, required this.undoUntilUtc});
  final DateTime requestedAtUtc, undoUntilUtc;
}

DeletionPlan scheduleDeletion(DateTime now, {Duration window = deletionUndoWindow}) => DeletionPlan(requestedAtUtc: now.toUtc(), undoUntilUtc: now.toUtc().add(window));

/// Còn hoàn tác được: trước hạn (đúng hạn thì hết).
bool canUndoDeletion(DeletionPlan p, DateTime now) => now.toUtc().isBefore(p.undoUntilUtc);

/// Đã đến lúc xóa thật (hết thời hạn hoàn tác).
bool purgeDue(DeletionPlan p, DateTime now) => !canUndoDeletion(p, now);

/// Thời gian còn lại để hoàn tác (không âm).
Duration undoRemaining(DeletionPlan p, DateTime now) {
  final d = p.undoUntilUtc.difference(now.toUtc());
  return d.isNegative ? Duration.zero : d;
}

/// "còn 6 ngày", "còn 5 giờ", "còn 12 phút", "sắp hết hạn".
String undoRemainingLabel(Duration d) {
  if (d.inDays >= 1) return 'còn ${d.inDays} ngày';
  if (d.inHours >= 1) return 'còn ${d.inHours} giờ';
  if (d.inMinutes >= 1) return 'còn ${d.inMinutes} phút';
  return 'sắp hết hạn';
}

/// Tiến độ giữ nút từ 0 đến 1.
double holdProgress(Duration held, {Duration total = holdToConfirmDuration}) => (held.inMicroseconds / total.inMicroseconds).clamp(0.0, 1.0);

bool holdCompleted(Duration held, {Duration total = holdToConfirmDuration}) => held >= total;

enum LeaveBlock { none, ownerMustTransfer, onlyMember, notMember }

/// Vì sao [meId] chưa rời ngay được. Chủ sở hữu phải chuyển quyền (hoặc xóa nếu là người duy nhất).
LeaveBlock leaveBlockFor(List<Member> members, String meId) {
  final me = members.where((m) => m.id == meId).firstOrNull;
  if (me == null) return LeaveBlock.notMember;
  if (me.role != WorkspaceRole.owner) return LeaveBlock.none;
  return members.length == 1 ? LeaveBlock.onlyMember : LeaveBlock.ownerMustTransfer;
}

/// Người nhận quyền chủ sở hữu hợp lệ: mọi thành viên khác mình, vai trò mạnh trước rồi theo tên (bỏ dấu).
List<Member> transferCandidates(List<Member> members, String meId) {
  final out = [for (final m in members) if (m.id != meId) m];
  out.sort((a, b) {
    final c = a.role.index.compareTo(b.role.index);
    return c != 0 ? c : foldText(a.name).text.compareTo(foldText(b.name).text);
  });
  return out;
}

/// Người nhận vẫn là thành viên hiện tại (chưa bị gỡ trong lúc đang xác nhận) và khác mình.
bool isValidTransferTarget(List<Member> members, String meId, String targetId) => targetId != meId && members.any((m) => m.id == targetId);

/// Chỉ chủ sở hữu mới thấy và dùng được xóa/chuyển quyền.
bool canUseDanger(WorkspaceRole role) => role == WorkspaceRole.owner;
