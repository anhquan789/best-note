import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../local/local_workspace_store.dart';
import '../workspace/workspace_policy.dart';
import 'workspace_admin_providers.dart';

/// Thông báo "bạn không còn ở không gian vừa mở" chờ hiện một lần: null = không có; rỗng = không rõ tên; còn lại = tên không gian.
class WorkspaceNoticeNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String name) => state = name;
  void clear() => state = null;
}

final workspaceNoticeProvider = NotifierProvider<WorkspaceNoticeNotifier, String?>(WorkspaceNoticeNotifier.new);

bool _isPersonalId(String id) => id == localWorkspaceId || id.startsWith('p_');

/// Về không gian cá nhân (vai chủ sở hữu: dữ liệu cá nhân không bị khóa theo vai ở nơi vừa mất) và báo người dùng một lần.
void _fallBackToPersonal(Ref ref, String name) {
  ref.read(currentWorkspaceIdProvider.notifier).set(localWorkspaceId);
  ref.read(currentRoleProvider.notifier).set(WorkspaceRole.owner);
  ref.read(workspaceNoticeProvider.notifier).set(name);
}

/// Hub đã xóa dữ liệu máy của các không gian [lost] (bị đuổi/không gian bị xóa, đã được máy chủ xác nhận): đang mở một trong số đó thì về cá nhân có thông báo.
final workspaceLostHandlerProvider = Provider<Future<void> Function(Set<String>)>((ref) {
  return (lost) async {
    final id = ref.read(currentWorkspaceIdProvider);
    if (_isPersonalId(id) || !lost.contains(id)) return;
    List<WorkspaceSummary> all = const [];
    try {
      all = await ref.read(workspacesProvider.future);
    } catch (_) {}
    _fallBackToPersonal(ref, all.where((w) => w.id == id).firstOrNull?.name ?? '');
  };
});

/// Danh sách không gian đổi: đang mở nơi đã bị gỡ hoặc không còn trong danh sách thì về cá nhân có thông báo. Chỉ xét khi danh sách đã tải xong.
final workspaceGuardProvider = Provider<void>((ref) {
  ref.listen(workspacesProvider, (prev, next) {
    final all = next.asData?.value;
    if (all == null) return;
    final id = ref.read(currentWorkspaceIdProvider);
    if (_isPersonalId(id)) return;
    final cur = all.where((w) => w.id == id).firstOrNull;
    if (cur != null && !cur.removed) return;
    final known = prev?.asData?.value.where((w) => w.id == id).firstOrNull;
    _fallBackToPersonal(ref, cur?.name ?? known?.name ?? '');
  });
});
