// Trạng thái kết nối của app (WP-12): thao tác nào cần mạng, báo theo quyền trước rồi mới theo mạng, pha tải khi mở app, kiểu biểu ngữ. Logic thuần. (KHUNG — chưa cài đặt.)
import '../../core/models/workspace_role.dart';

enum NetNeed { immediate, needsNetwork }

class OfflineAction {
  const OfflineAction({required this.id, required this.icon, required this.label, required this.verb, required this.minRole, required this.need});
  final String id, icon;
  final String label, verb;
  final WorkspaceRole minRole;
  final NetNeed need;
}

const offlineActions = <OfflineAction>[];

enum GateReason { allowed, noPermission, needsNetwork }

GateReason gateAction(OfflineAction a, WorkspaceRole role, {required bool offline}) => GateReason.allowed;

enum LoadPhase { firstLaunch, cachedUpdating, cachedOffline, ready, error }

LoadPhase loadPhase({required bool hasCache, required bool loading, required bool offline, bool error = false}) => LoadPhase.ready;

enum BannerKind { none, offline, updating }

BannerKind bannerKind({required bool offline, required bool syncing}) => BannerKind.none;
