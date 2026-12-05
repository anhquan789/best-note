import '../../core/models/workspace_role.dart';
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

DeletionPlan scheduleDeletion(DateTime now, {Duration window = deletionUndoWindow}) => throw UnimplementedError();

/// Còn hoàn tác được: trước hạn (đúng hạn thì hết).
bool canUndoDeletion(DeletionPlan p, DateTime now) => throw UnimplementedError();

/// Đã đến lúc xóa thật (hết thời hạn hoàn tác).
bool purgeDue(DeletionPlan p, DateTime now) => throw UnimplementedError();

/// Thời gian còn lại để hoàn tác (không âm).
Duration undoRemaining(DeletionPlan p, DateTime now) => throw UnimplementedError();

/// "còn 6 ngày", "còn 5 giờ", "còn 12 phút", "sắp hết hạn".
String undoRemainingLabel(Duration d) => throw UnimplementedError();

/// Tiến độ giữ nút từ 0 đến 1.
double holdProgress(Duration held, {Duration total = holdToConfirmDuration}) => throw UnimplementedError();

bool holdCompleted(Duration held, {Duration total = holdToConfirmDuration}) => throw UnimplementedError();

enum LeaveBlock { none, ownerMustTransfer, onlyMember, notMember }

/// Vì sao [meId] chưa rời ngay được. Chủ sở hữu phải chuyển quyền (hoặc xóa nếu là người duy nhất).
LeaveBlock leaveBlockFor(List<Member> members, String meId) => throw UnimplementedError();

/// Người nhận quyền chủ sở hữu hợp lệ: mọi thành viên khác mình, vai trò mạnh trước rồi theo tên (bỏ dấu).
List<Member> transferCandidates(List<Member> members, String meId) => throw UnimplementedError();

/// Người nhận vẫn là thành viên hiện tại (chưa bị gỡ trong lúc đang xác nhận) và khác mình.
bool isValidTransferTarget(List<Member> members, String meId, String targetId) => throw UnimplementedError();

/// Chỉ chủ sở hữu mới thấy và dùng được xóa/chuyển quyền.
bool canUseDanger(WorkspaceRole role) => role == WorkspaceRole.owner;
