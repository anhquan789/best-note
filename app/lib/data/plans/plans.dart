// Gói và giới hạn (Gói WP-16 lát 1). Logic thuần. Số liệu là MINH HỌA (chờ quyết định G1), không có giá.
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

/// Giới hạn từng gói. SỐ LIỆU MINH HỌA (theo prototype), chưa chốt giá hay mức cuối cùng (quyết định G1); không có giá ở đây.
PlanLimits planLimits(PlanId id) => switch (id) {
      PlanId.free => const PlanLimits(workspaces: 3, members: 10, storageBytes: 1 * bytesPerGb, historyDays: 30),
      PlanId.team => const PlanLimits(workspaces: 10, members: 50, storageBytes: 20 * bytesPerGb, historyDays: 365),
    };

int usedOf(PlanUsage u, LimitKind k) => switch (k) {
      LimitKind.workspaces => u.workspaces,
      LimitKind.members => u.members,
      LimitKind.storage => u.storageBytes,
    };

int limitOf(PlanLimits l, LimitKind k) => switch (k) {
      LimitKind.workspaces => l.workspaces,
      LimitKind.members => l.members,
      LimitKind.storage => l.storageBytes,
    };

enum LimitLevel { ok, near, full, over }

/// ok < 80%; near từ 80% tới dưới 100%; full đúng bằng giới hạn; over vượt giới hạn. Giới hạn không dương: coi như đã đầy.
LimitLevel levelFor(int used, int limit) {
  if (used > limit) return LimitLevel.over;
  if (used == limit || limit <= 0) return LimitLevel.full;
  return used * 100 >= limit * 80 ? LimitLevel.near : LimitLevel.ok;
}

/// Thêm [by] đơn vị nữa còn nằm trong giới hạn không.
bool canAdd(LimitKind k, PlanUsage u, PlanLimits l, {int by = 1}) => usedOf(u, k) + by <= limitOf(l, k);

/// Những loại đang vượt giới hạn (ví dụ sau khi hạ gói); đúng bằng giới hạn chưa tính là vượt.
List<LimitKind> overLimitKinds(PlanUsage u, PlanLimits l) => [for (final k in LimitKind.values) if (usedOf(u, k) > limitOf(l, k)) k];

enum PlanAction { read, edit, comment, export, restoreVersion, createWorkspace, inviteMember, uploadFile }

/// Việc đọc, sửa, bình luận, xuất, khôi phục luôn được; việc thêm mới ([createWorkspace], [inviteMember], [uploadFile]) bị chặn khi thêm nữa sẽ vượt giới hạn tương ứng.
bool actionAllowed(PlanAction a, PlanUsage u, PlanLimits l, {int uploadBytes = 0}) => switch (a) {
      PlanAction.createWorkspace => canAdd(LimitKind.workspaces, u, l),
      PlanAction.inviteMember => canAdd(LimitKind.members, u, l),
      PlanAction.uploadFile => canAdd(LimitKind.storage, u, l, by: uploadBytes),
      _ => true,
    };

class DowngradeOutcome {
  const DowngradeOutcome({required this.overKinds, required this.deletesData});
  final List<LimitKind> overKinds;
  final bool deletesData;
}

/// Hạ (hoặc nâng) từ [from] xuống [to] với mức dùng [u]: KHÔNG BAO GIỜ xóa dữ liệu; chỉ cho biết loại nào đang vượt (chặn thêm mới, vẫn đọc/sửa/xuất).
DowngradeOutcome downgrade(PlanId from, PlanId to, PlanUsage u) => DowngradeOutcome(overKinds: overLimitKinds(u, planLimits(to)), deletesData: false);

/// Chỉ Chủ sở hữu mua/quản lý gói; Chủ sở hữu và Quản trị viên xem được mức dùng; còn lại chỉ thấy tên gói.
bool canManagePlan(WorkspaceRole r) => r == WorkspaceRole.owner;
bool canSeeUsage(WorkspaceRole r) => r.index <= WorkspaceRole.admin.index;

/// Số mục tạo khi ngoại tuyến vượt giới hạn lúc đồng bộ: những mục vượt không bị mất mà được giữ lại chờ dọn hoặc nâng cấp.
int offlineOverflow({required int pendingCreates, required int used, required int limit}) {
  final room = limit > used ? limit - used : 0;
  return pendingCreates > room ? pendingCreates - room : 0;
}
