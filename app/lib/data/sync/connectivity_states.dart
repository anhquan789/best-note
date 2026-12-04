// Trạng thái kết nối của app (WP-12): thao tác nào cần mạng, báo theo quyền trước rồi mới theo mạng, pha tải khi mở app, kiểu biểu ngữ. Logic thuần.
import '../../core/models/workspace_role.dart';

enum NetNeed { immediate, needsNetwork }

/// Một thao tác người dùng có thể làm, và nó cần mạng hay làm được ngay (ghi vào hàng đợi, đồng bộ sau).
/// [label] là tên thao tác ở danh sách; [verb] ghép vào câu "Cần mạng để [verb]".
class OfflineAction {
  const OfflineAction({required this.id, required this.icon, required this.label, required this.verb, required this.minRole, required this.need});
  final String id, icon;
  final String label, verb;
  final WorkspaceRole minRole;
  final NetNeed need;
}

const offlineActions = <OfflineAction>[
  OfflineAction(id: 'ws-create', icon: 'users', label: 'Tạo không gian làm việc', verb: 'tạo không gian làm việc', minRole: WorkspaceRole.viewer, need: NetNeed.needsNetwork),
  OfflineAction(id: 'ws-delete', icon: 'trash', label: 'Xóa không gian làm việc', verb: 'xóa không gian làm việc', minRole: WorkspaceRole.owner, need: NetNeed.needsNetwork),
  OfflineAction(id: 'invite', icon: 'user_plus', label: 'Mời thành viên', verb: 'mời thành viên', minRole: WorkspaceRole.admin, need: NetNeed.needsNetwork),
  OfflineAction(id: 'invite-link', icon: 'link', label: 'Tạo hoặc thu hồi liên kết mời', verb: 'tạo hoặc thu hồi liên kết mời', minRole: WorkspaceRole.admin, need: NetNeed.needsNetwork),
  OfflineAction(id: 'search-remote', icon: 'search', label: 'Tìm trong dữ liệu chưa tải', verb: 'tìm trong dữ liệu chưa tải', minRole: WorkspaceRole.viewer, need: NetNeed.needsNetwork),
  OfflineAction(id: 'gcal', icon: 'calendar', label: 'Kết nối Lịch Google', verb: 'kết nối Lịch Google', minRole: WorkspaceRole.viewer, need: NetNeed.needsNetwork),
  OfflineAction(id: 'delete-account', icon: 'alert', label: 'Xóa tài khoản', verb: 'xóa tài khoản', minRole: WorkspaceRole.viewer, need: NetNeed.needsNetwork),
  OfflineAction(id: 'read', icon: 'eye', label: 'Đọc ghi chú và lịch đã tải', verb: 'đọc ghi chú và lịch đã tải', minRole: WorkspaceRole.viewer, need: NetNeed.immediate),
  OfflineAction(id: 'edit', icon: 'edit', label: 'Sửa ghi chú', verb: 'sửa ghi chú', minRole: WorkspaceRole.editor, need: NetNeed.immediate),
  OfflineAction(id: 'event', icon: 'calendar', label: 'Tạo và sửa sự kiện', verb: 'tạo và sửa sự kiện', minRole: WorkspaceRole.editor, need: NetNeed.immediate),
  OfflineAction(id: 'comment', icon: 'note', label: 'Thêm bình luận', verb: 'thêm bình luận', minRole: WorkspaceRole.commenter, need: NetNeed.immediate),
  OfflineAction(id: 'trash-restore', icon: 'refresh', label: 'Khôi phục từ Thùng rác', verb: 'khôi phục từ Thùng rác', minRole: WorkspaceRole.editor, need: NetNeed.immediate),
];

enum GateReason { allowed, noPermission, needsNetwork }

/// Có làm được [a] bây giờ không. Thiếu quyền thì báo về QUYỀN trước (kể cả khi ngoại tuyến); đủ quyền mà thao tác cần mạng lúc đang ngoại tuyến thì báo cần mạng.
GateReason gateAction(OfflineAction a, WorkspaceRole role, {required bool offline}) {
  if (role.index > a.minRole.index) return GateReason.noPermission; // owner < admin < editor < commenter < viewer theo thứ tự khai báo
  if (offline && a.need == NetNeed.needsNetwork) return GateReason.needsNetwork;
  return GateReason.allowed;
}

/// Pha hiển thị khi mở màn dữ liệu: dữ liệu đã lưu hiện NGAY (mạng cập nhật sau, không chờ); chỉ lần đầu (chưa có gì trên máy) mới phải chờ khung xương.
enum LoadPhase { firstLaunch, cachedUpdating, cachedOffline, ready, error }

LoadPhase loadPhase({required bool hasCache, required bool loading, required bool offline, bool error = false}) {
  if (!hasCache) {
    if (loading) return LoadPhase.firstLaunch;
    return error ? LoadPhase.error : LoadPhase.ready;
  }
  if (offline) return LoadPhase.cachedOffline;
  return loading ? LoadPhase.cachedUpdating : LoadPhase.ready;
}

enum BannerKind { none, offline, updating }

BannerKind bannerKind({required bool offline, required bool syncing}) => offline ? BannerKind.offline : (syncing ? BannerKind.updating : BannerKind.none);
