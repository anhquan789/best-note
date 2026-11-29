import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/workspace_role.dart';
import '../../core/router/guards.dart';
import '../../data/fake/fake_workspace_repository.dart';

export '../../core/models/workspace_role.dart';
export '../../core/state/app_state.dart';

enum InviteStatus { valid, needLogin, expired, revoked, alreadyMember, wrongAccount, notFound }

class Invite {
  const Invite({
    required this.status,
    this.workspaceName = 'Studio Hoa Mai',
    this.colorIndex = 0,
    this.inviterName = 'Linh Trần',
    this.role = WorkspaceRole.editor,
    this.memberCount = 6,
    this.sentTo = 'yamada@example.com',
    this.currentEmail = 'quan@example.com',
  });
  final InviteStatus status;
  final String workspaceName, inviterName, sentTo, currentEmail;
  final int colorIndex, memberCount;
  final WorkspaceRole role;
}

class WorkspaceException implements Exception {
  const WorkspaceException(this.message);
  final String message;
  @override
  String toString() => message;
}

/// Giao diện truy cập dữ liệu không gian làm việc.
abstract class WorkspaceRepository {
  Future<Invite> loadInvite(String token, {required bool signedIn});
  Future<void> acceptInvite(String token);
  Future<void> createWorkspace({required String name, required int colorIndex, required String icon});
}

/// Bản release phải được nối repository thật (M1); chỉ debug/test mới dùng bản giả để khỏi chấp nhận mọi token.
final workspaceRepositoryProvider = Provider<WorkspaceRepository>((ref) {
  if (kReleaseMode) {
    throw UnimplementedError('WorkspaceRepository thật chưa được nối (M1). Ghi đè workspaceRepositoryProvider.');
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
