import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/router/guards.dart';
import '../../data/fake/fake_workspace_repository.dart';
import '../../data/models/invite.dart';
import '../../data/repositories/workspace_repository.dart';

export '../../core/models/workspace_role.dart';
export '../../core/state/app_state.dart';
export '../../data/models/invite.dart';
export '../../data/repositories/workspace_repository.dart';

/// Bản release phải được nối repository thật (M1); chỉ debug/test mới dùng bản giả để khỏi chấp nhận mọi token.
final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  if (kReleaseMode) {
    throw UnimplementedError('The real WorkspaceRepository is not wired yet (M1). Override workspaceRepositoryProvider.');
  }
  return FakeWorkspaceRepository();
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
