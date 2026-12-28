import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart' show sharedPreferencesProvider;
import '../firebase/firestore_remote_gateway.dart' show isPersonalWorkspaceId;
import '../workspace/last_workspace.dart';
import 'cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'sync_providers.dart' show docStoreProvider;
import 'workspace_admin_providers.dart' show currentWorkspaceIdProvider, workspacesProvider;

/// Làm mới vai của mình ở không gian chung ĐANG MỞ: người khác có thể hạ vai (chỉ xem), nâng vai hay chuyển quyền chủ khi app đang chạy, mà vai
/// ở máy chỉ đổi lúc chuyển không gian hay mở lại app. Một lần đọc dòng thành viên của mình mỗi lượt đồng bộ. Không đọc được thì giữ vai cũ;
/// không còn dòng thành viên (bị gỡ) là việc của luồng "mất quyền", không xử lý ở đây.
final openRoleRefreshProvider = Provider<Future<void> Function()>((ref) => () => refreshOpenRole(ref));

Future<void> refreshOpenRole(Ref ref) async {
  final uid = ref.read(cloudAdminUidProvider), store = ref.read(docStoreProvider);
  final wid = ref.read(currentWorkspaceIdProvider);
  if (uid == null || store == null || wid.isEmpty || isPersonalWorkspaceId(wid)) return;
  final Map<String, Object?>? doc;
  try {
    doc = await store.get('workspaces/$wid/members/$uid');
  } catch (_) {
    return;
  }
  final role = WorkspaceRole.values.asNameMap()[doc?['role']];
  if (role == null || !ref.mounted || ref.read(currentWorkspaceIdProvider) != wid || ref.read(currentRoleProvider) == role) return;
  ref.read(currentRoleProvider.notifier).set(role);
  final prefs = ref.read(sharedPreferencesProvider);
  final last = LastWorkspace.read(prefs, uid);
  if (last?.id == wid) LastWorkspace.write(prefs, uid, LastWorkspace(id: wid, role: role, name: last!.name));
  ref.invalidate(workspacesProvider); // bảng chuyển không gian ghi đúng vai
}
