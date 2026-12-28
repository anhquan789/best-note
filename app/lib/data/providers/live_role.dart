import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart' show sharedPreferencesProvider;
import '../firebase/firestore_remote_gateway.dart' show isPersonalWorkspaceId;
import '../workspace/last_workspace.dart';
import 'cloud_workspace_providers.dart' show cloudAdminUidProvider;
import 'workspace_admin_providers.dart' show currentWorkspaceIdProvider, workspacesProvider;

/// Làm mới vai của mình ở không gian chung ĐANG MỞ: người khác có thể hạ vai (chỉ xem), nâng vai hay chuyển quyền chủ khi app đang chạy, mà vai
/// ở máy chỉ đổi lúc chuyển không gian hay mở lại app. Vai (mã không gian → vai) lấy từ danh sách mà lượt đồng bộ vừa đọc, không đọc máy chủ thêm.
/// Không có trong danh sách (đọc lỗi, bị gỡ) thì giữ vai cũ; bị gỡ là việc của luồng "mất quyền".
final openRoleRefreshProvider = Provider<void Function(Map<String, String> roles)>((ref) => (roles) {
      final uid = ref.read(cloudAdminUidProvider), wid = ref.read(currentWorkspaceIdProvider);
      if (uid == null || wid.isEmpty || isPersonalWorkspaceId(wid)) return;
      final role = WorkspaceRole.values.asNameMap()[roles[wid]];
      if (role == null || ref.read(currentRoleProvider) == role) return;
      ref.read(currentRoleProvider.notifier).set(role);
      final prefs = ref.read(sharedPreferencesProvider);
      final last = LastWorkspace.read(prefs, uid);
      if (last?.id == wid) LastWorkspace.write(prefs, uid, LastWorkspace(id: wid, role: role, name: last!.name));
      ref.invalidate(workspacesProvider); // bảng chuyển không gian ghi đúng vai
    });
