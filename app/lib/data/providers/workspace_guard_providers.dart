import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../local/local_workspace_store.dart';
import '../workspace/workspace_policy.dart';
import '../firebase/firestore_remote_gateway.dart' show isPersonalWorkspaceId;
import 'cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'workspace_peers.dart' show peersCacheProvider;
import 'sync_providers.dart' show syncCoordinatorProvider, docStoreProvider;
import 'workspace_admin_providers.dart';
import '../workspace/last_workspace.dart';
import '../firebase/doc_store.dart' show DocPermissionDenied;
import '../../core/state/prefs.dart' show sharedPreferencesProvider;

/// Thông báo "bạn không còn ở không gian vừa mở" chờ hiện một lần: null = không có; rỗng = không rõ tên; còn lại = tên không gian.
class WorkspaceNoticeNotifier extends Notifier<String?> {
  @override
  String? build() => null;
  void set(String name) => state = name;
  void clear() => state = null;
}

final workspaceNoticeProvider = NotifierProvider<WorkspaceNoticeNotifier, String?>(WorkspaceNoticeNotifier.new);

/// Số thay đổi chưa gửi đã mất theo nơi vừa bị đưa ra, chờ báo một lần (Q319).
class LostUnsentNotifier extends Notifier<int> {
  @override
  int build() {
    ref.watch(cloudAdminUidProvider); // đổi tài khoản thì bỏ
    return 0;
  }

  void add(int n) => state += n;
  void clear() => state = 0;
}

final lostUnsentProvider = NotifierProvider<LostUnsentNotifier, int>(LostUnsentNotifier.new);

/// Phần mất ở nơi KHÔNG đang mở: không có câu "đã chuyển về cá nhân" để ghép vào nên báo riêng.
class LostUnsentElsewhereNotifier extends Notifier<int> {
  @override
  int build() => 0;
  void set(int n) => state = n;
}

final lostUnsentElsewhereProvider = NotifierProvider<LostUnsentElsewhereNotifier, int>(LostUnsentElsewhereNotifier.new);

/// Các không gian đã MẤT quyền (máy chủ xác nhận, hoặc đã bị gỡ rõ ràng): trình soạn đang mở ở đó không được ghi nữa (chữ vẫn còn trên màn hình).
class LostWorkspaceIdsNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    ref.watch(cloudAdminUidProvider); // đổi tài khoản thì bỏ: người khác có thể vẫn còn quyền
    return const {};
  }

  void add(String id) {
    state = {...state, id};
    // Không còn là thành viên: quên tên những người ở đó (bị gỡ, hoặc không gian bị xóa).
    final uid = ref.read(cloudAdminUidProvider);
    if (uid != null) unawaited(ref.read(peersCacheProvider).forget(uid, id));
  }

  /// Được mời lại: các không gian [ids] có quyền trở lại.
  void restore(Set<String> ids) {
    if (state.any(ids.contains)) state = state.difference(ids);
  }
}

final lostWorkspaceIdsProvider = NotifierProvider<LostWorkspaceIdsNotifier, Set<String>>(LostWorkspaceIdsNotifier.new);

/// Không gian đang mở vắng khỏi danh sách: danh sách có thể thiếu vì mạng chập chờn, nên KHÔNG kết luận bị đuổi; chỉ xin một lượt đồng bộ,
/// hub (đã được máy chủ xác nhận `members/{uid}`) mới xóa dữ liệu và báo qua [workspaceLostHandlerProvider]. Thay được trong test.
final workspaceAbsentCheckProvider = Provider<Future<void> Function()>((ref) => () => ref.read(syncCoordinatorProvider).syncNow());

bool _isPersonalId(String id) => id.isEmpty || isPersonalWorkspaceId(id);

/// Về không gian cá nhân (vai chủ sở hữu: dữ liệu cá nhân không bị khóa theo vai ở nơi vừa mất) và báo người dùng một lần.
void _fallBackToPersonal(Ref ref, String lostId, String name) {
  ref.read(lostWorkspaceIdsProvider.notifier).add(lostId);
  ref.read(currentWorkspaceIdProvider.notifier).set(localWorkspaceId);
  ref.read(currentRoleProvider.notifier).set(WorkspaceRole.owner);
  ref.read(workspaceNoticeProvider.notifier).set(name);
}

/// Hub đã xóa dữ liệu máy của các không gian [lost] (bị đuổi/không gian bị xóa, đã được máy chủ xác nhận): đang mở một trong số đó thì về cá nhân có thông báo;
/// luôn làm mới danh sách để bảng chuyển không còn nơi vừa mất.
final workspaceLostHandlerProvider = Provider<Future<void> Function(Set<String>)>((ref) {
  return (lost) async {
    for (final id in lost) {
      ref.read(lostWorkspaceIdsProvider.notifier).add(id);
    }
    final id = ref.read(currentWorkspaceIdProvider);
    if (!_isPersonalId(id) && lost.contains(id)) {
      List<WorkspaceSummary> all = const [];
      try {
        all = await ref.read(workspacesProvider.future);
      } catch (_) {}
      // Trong lúc chờ, người dùng có thể đã chuyển nơi khác hoặc guard đã xử lý: chỉ báo khi vẫn đang ở nơi đã mất.
      if (ref.mounted && ref.read(currentWorkspaceIdProvider) == id) _fallBackToPersonal(ref, id, all.where((w) => w.id == id).firstOrNull?.name ?? '');
    }
    if (!ref.mounted) return;
    // Câu chuyển về cá nhân (nếu có) đã lấy con số này; còn lại là mất ở nơi khác.
    final unsent = ref.read(lostUnsentProvider);
    if (unsent > 0 && ref.read(workspaceNoticeProvider) == null) {
      ref.read(lostUnsentProvider.notifier).clear();
      ref.read(lostUnsentElsewhereProvider.notifier).set(unsent);
    }
    ref.invalidate(workspacesProvider);
  };
});

/// Đồng bộ tắt (mặc định) thì hub không xác nhận được, nên hỏi thẳng máy chủ: chỉ kết luận bị gỡ khi đọc được và không còn
/// `members/{uid}` (cùng điều kiện hub dùng). Lỗi mạng thì giữ nguyên. Không xóa dữ liệu máy; việc đó vẫn của hub.
Future<void> _confirmGone(Ref ref, String id) async {
  if (!ref.mounted) return;
  final uid = ref.read(cloudAdminUidProvider), store = ref.read(docStoreProvider);
  if (uid == null || store == null || ref.read(currentWorkspaceIdProvider) != id) return;
  try {
    if (await store.get('workspaces/$id/members/$uid') != null) return;
  } on DocPermissionDenied {
    // bị gỡ: quy tắc không cho đọc nữa
  } catch (_) {
    return;
  }
  if (!ref.mounted || ref.read(currentWorkspaceIdProvider) != id) return;
  _fallBackToPersonal(ref, id, LastWorkspace.read(ref.read(sharedPreferencesProvider), uid)?.name ?? '');
}

/// Danh sách không gian đổi: đang mở nơi đã bị gỡ rõ ràng thì về cá nhân có thông báo; vắng khỏi danh sách thì chỉ xin đồng bộ (xem [workspaceAbsentCheckProvider]).
final workspaceGuardProvider = Provider<void>((ref) {
  ref.listen(workspacesProvider, (prev, next) {
    final all = next.asData?.value;
    if (all == null || next.isLoading) return; // đang tải lại: Riverpod vẫn đưa danh sách CŨ, chưa kết luận được gì
    ref.read(lostWorkspaceIdsProvider.notifier).restore({for (final w in all) if (!w.removed) w.id});
    final id = ref.read(currentWorkspaceIdProvider);
    if (_isPersonalId(id)) return;
    final cur = all.where((w) => w.id == id).firstOrNull;
    if (cur == null) {
      unawaited(ref.read(workspaceAbsentCheckProvider)().catchError((Object _) {}).then((_) => _confirmGone(ref, id)));
      return;
    }
    if (!cur.removed) return rememberWorkspace(ref, cur);
    _fallBackToPersonal(ref, id, cur.name);
  });
});
