import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/guards.dart';
import '../../data/fake/fake_workspace_repository.dart';
import '../../core/state/prefs.dart' show sharedPreferencesProvider;
import '../../data/local/local_workspace_repository.dart';
import '../../data/local/local_workspace_store.dart';
import '../../data/providers/reminder_providers.dart' show releaseModeProvider;
import '../../data/models/invite.dart';
import '../../data/repositories/workspace_repository.dart';
import '../../data/providers/cloud_workspace_providers.dart';
import '../../data/providers/sync_providers.dart' show syncNowActionProvider;
import '../../data/providers/workspace_admin_providers.dart' show workspacesProvider;
import '../../data/workspace/cloud_invites.dart';

export '../../core/models/workspace_role.dart';
export '../../core/state/app_state.dart';
export '../../data/models/invite.dart';
export '../../data/repositories/workspace_repository.dart';

/// Không gian vừa tham gia, chờ người dùng bấm "Mở ghi chú". Đổi tài khoản thì bỏ.
class JoinedWorkspaceNotifier extends Notifier<String?> {
  @override
  String? build() {
    ref.watch(cloudAdminUidProvider);
    return null;
  }

  void set(String? id) => state = id;
}

final joinedWorkspaceProvider = NotifierProvider<JoinedWorkspaceNotifier, String?>(JoinedWorkspaceNotifier.new);

/// Bản release phải được nối repository thật (M1); chỉ debug/test mới dùng bản giả để khỏi chấp nhận mọi token.
final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  // Release chưa nối máy chủ: không gian cá nhân cục bộ, lời mời báo chưa khả dụng (R0).
  if (!ref.watch(releaseModeProvider)) return FakeWorkspaceRepository();
  final local = LocalWorkspaceRepository(store: LocalWorkspaceStore(ref.watch(sharedPreferencesProvider)));
  // Có máy chủ: lời mời thật. Chưa đăng nhập thì màn tham gia chỉ mời đăng nhập.
  final functions = ref.watch(functionsGatewayProvider);
  if (functions == null) return local;
  return CloudInviteRepository(
    local: local,
    functions: functions,
    onAccepted: (wid) => ref.read(joinedWorkspaceProvider.notifier).set(wid),
    onJoined: () async {
      ref.invalidate(workspacesProvider);
      await ref.read(syncNowActionProvider)();
    },
  );
});

/// Tải lời mời theo token; phụ thuộc trạng thái đăng nhập để ra "cần đăng nhập".
/// Tắt tự thử lại của Riverpod 3 để lỗi hiện ngay và người dùng chủ động bấm "Thử lại".
final inviteProvider = FutureProvider.autoDispose.family<Invite, String>(
  (ref, token) {
    final signedIn = ref.watch(sessionProvider.select((s) => s.signedIn));
    return ref.watch(workspaceRepositoryProvider).loadInvite(token, signedIn: signedIn);
  },
  retry: (_, _) => null,
);
