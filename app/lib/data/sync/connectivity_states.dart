// Trạng thái kết nối của app (WP-12): thao tác nào cần mạng, báo theo quyền trước rồi mới theo mạng, pha tải khi mở app, kiểu biểu ngữ. Logic thuần.
import '../../core/models/workspace_role.dart';

enum NetNeed { immediate, needsNetwork }

/// Một thao tác người dùng có thể làm, và nó cần mạng hay làm được ngay (ghi vào hàng đợi, đồng bộ sau).
/// Tên thao tác và động từ ghép vào câu "Cần mạng để …" nằm trong ARB (`FlowsL10n.offlineActionLabel/Verb`).
class OfflineAction {
  const OfflineAction({required this.id, required this.icon, required this.minRole, required this.need});
  final String id, icon;
  final WorkspaceRole minRole;
  final NetNeed need;
}

const offlineActions = <OfflineAction>[
  OfflineAction(id: 'ws-create', icon: 'users', minRole: WorkspaceRole.viewer, need: NetNeed.needsNetwork),
  OfflineAction(id: 'ws-delete', icon: 'trash', minRole: WorkspaceRole.owner, need: NetNeed.needsNetwork),
  OfflineAction(id: 'invite', icon: 'user_plus', minRole: WorkspaceRole.admin, need: NetNeed.needsNetwork),
  OfflineAction(id: 'invite-link', icon: 'link', minRole: WorkspaceRole.admin, need: NetNeed.needsNetwork),
  OfflineAction(id: 'search-remote', icon: 'search', minRole: WorkspaceRole.viewer, need: NetNeed.needsNetwork),
  OfflineAction(id: 'gcal', icon: 'calendar', minRole: WorkspaceRole.viewer, need: NetNeed.needsNetwork),
  OfflineAction(id: 'delete-account', icon: 'alert', minRole: WorkspaceRole.viewer, need: NetNeed.needsNetwork),
  OfflineAction(id: 'read', icon: 'eye', minRole: WorkspaceRole.viewer, need: NetNeed.immediate),
  OfflineAction(id: 'edit', icon: 'edit', minRole: WorkspaceRole.editor, need: NetNeed.immediate),
  OfflineAction(id: 'event', icon: 'calendar', minRole: WorkspaceRole.editor, need: NetNeed.immediate),
  OfflineAction(id: 'comment', icon: 'note', minRole: WorkspaceRole.commenter, need: NetNeed.immediate),
  OfflineAction(id: 'trash-restore', icon: 'refresh', minRole: WorkspaceRole.editor, need: NetNeed.immediate),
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

/// Trang "chưa có dữ liệu, cần mạng" (SCR-SYNC-OFFLINE): ngoại tuyến, máy chưa có ghi chú nào và chưa từng đồng bộ (mở app lần đầu).
/// Đã từng đồng bộ mà vẫn rỗng là rỗng thật; còn dữ liệu cục bộ thì hiện danh sách như thường.
bool showOfflineNoData({required bool offline, required int noteCount, required DateTime? lastSyncedAt}) => offline && noteCount == 0 && lastSyncedAt == null;
