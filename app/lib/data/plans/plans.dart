// Gói và giới hạn (Gói WP-16 lát 1). Logic thuần, chưa cài đặt. Số liệu là MINH HỌA (chờ quyết định G1), không có giá.
import '../../core/models/workspace_role.dart';

enum PlanId { free, team }

enum LimitKind { workspaces, members, storage }

/// Số liệu gói đã chốt chưa. false: mọi chỗ hiển thị phải ghi "số liệu minh họa, chưa chốt".
const planFiguresFinal = false;

const bytesPerGb = 1024 * 1024 * 1024;

class PlanLimits {
  const PlanLimits({required this.workspaces, required this.members, required this.storageBytes, required this.historyDays});
  final int workspaces, members, storageBytes, historyDays;
}

class PlanUsage {
  const PlanUsage({this.workspaces = 0, this.members = 0, this.storageBytes = 0});
  final int workspaces, members, storageBytes;
}

PlanLimits planLimits(PlanId id) => throw UnimplementedError();

int usedOf(PlanUsage u, LimitKind k) => throw UnimplementedError();
int limitOf(PlanLimits l, LimitKind k) => throw UnimplementedError();

enum LimitLevel { ok, near, full, over }

/// ok < 80%; near từ 80% tới dưới 100%; full đúng bằng giới hạn; over vượt giới hạn.
LimitLevel levelFor(int used, int limit) => throw UnimplementedError();

/// Thêm [by] đơn vị nữa còn nằm trong giới hạn không.
bool canAdd(LimitKind k, PlanUsage u, PlanLimits l, {int by = 1}) => throw UnimplementedError();

/// Những loại đang vượt giới hạn (ví dụ sau khi hạ gói).
List<LimitKind> overLimitKinds(PlanUsage u, PlanLimits l) => throw UnimplementedError();

enum PlanAction { read, edit, comment, export, restoreVersion, createWorkspace, inviteMember, uploadFile }

/// Việc đọc, sửa, bình luận, xuất, khôi phục luôn được; việc thêm mới ([createWorkspace], [inviteMember], [uploadFile]) bị chặn khi đã chạm hoặc vượt giới hạn tương ứng.
bool actionAllowed(PlanAction a, PlanUsage u, PlanLimits l, {int uploadBytes = 0}) => throw UnimplementedError();

class DowngradeOutcome {
  const DowngradeOutcome({required this.overKinds, required this.deletesData});
  final List<LimitKind> overKinds;
  final bool deletesData;
}

/// Hạ từ [from] xuống [to] với mức dùng [u]: không bao giờ xóa dữ liệu; chỉ cho biết loại nào đang vượt.
DowngradeOutcome downgrade(PlanId from, PlanId to, PlanUsage u) => throw UnimplementedError();

/// Chỉ Chủ sở hữu mua/quản lý gói; Chủ sở hữu và Quản trị viên xem được mức dùng; còn lại chỉ thấy tên gói.
bool canManagePlan(WorkspaceRole r) => throw UnimplementedError();
bool canSeeUsage(WorkspaceRole r) => throw UnimplementedError();

/// Số mục tạo khi ngoại tuyến vượt giới hạn lúc đồng bộ: những mục vượt không bị mất mà được giữ lại chờ dọn hoặc nâng cấp.
int offlineOverflow({required int pendingCreates, required int used, required int limit}) => throw UnimplementedError();
