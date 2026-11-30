import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../fake/fake_members_repository.dart';
import '../models/member.dart';
import '../repositories/members_repository.dart';

/// Bản release phải nối repository thật (M1); chỉ debug/test dùng bản giả.
final membersRepositoryProvider = Provider<MembersRepository>((ref) {
  if (kReleaseMode) throw UnimplementedError('MembersRepository thật chưa được nối (M1). Ghi đè membersRepositoryProvider.');
  return FakeMembersRepository();
});

/// Id của người đang dùng app. TODO(M1): lấy từ Firebase Auth uid.
final meIdProvider = Provider<String>((ref) => FakeMembersRepository.meId);

/// Vai trò [actor] được phép gán cho [target] đang giữ [from]? Chủ sở hữu không đổi được qua đây (dùng "Chuyển quyền chủ sở hữu").
/// Chủ sở hữu: admin, editor, commenter, viewer. Quản trị viên: chỉ editor, commenter, viewer và chỉ cho người đang ở các vai trò đó.
bool canAssign(WorkspaceRole actor, WorkspaceRole from, WorkspaceRole to) {
  if (from == WorkspaceRole.owner || to == WorkspaceRole.owner) return false;
  if (actor == WorkspaceRole.owner) return true;
  if (actor == WorkspaceRole.admin) return from != WorkspaceRole.admin && to != WorkspaceRole.admin;
  return false;
}

/// Có hiện nút đổi vai trò cho [target] không (không phải mình, có ít nhất một vai trò gán được).
bool canChangeRole(WorkspaceRole actor, String meId, Member target) =>
    target.id != meId && WorkspaceRole.values.any((r) => r != target.role && canAssign(actor, target.role, r));

/// Danh sách thành viên: NGUỒN DUY NHẤT cho màn Thành viên. Cập nhật lạc quan, hoàn lại khi repository lỗi.
class MembersNotifier extends AsyncNotifier<List<Member>> {
  @override
  Future<List<Member>> build() => ref.watch(membersRepositoryProvider).load();

  List<Member> get _items => state.asData?.value ?? const [];

  /// Đổi vai trò; trả vai trò cũ (để "Hoàn tác"). Quyền kiểm ở đây, nhưng Security Rules mới là chốt chặn thật.
  Future<WorkspaceRole> setRole(String id, WorkspaceRole role) async {
    final actor = ref.read(currentRoleProvider);
    final target = _items.where((m) => m.id == id).firstOrNull;
    if (target == null) throw const MemberException('Thành viên này không còn trong không gian làm việc');
    if (id == ref.read(meIdProvider)) throw const MemberException('Bạn không thể đổi vai trò của chính mình');
    if (!canAssign(actor, target.role, role)) throw const MemberException('Bạn không có quyền đặt vai trò này');
    final before = _items;
    final old = target.role;
    state = AsyncData([for (final m in before) m.id == id ? m.copyWith(role: role) : m]);
    try {
      await ref.read(membersRepositoryProvider).setRole(id, role);
    } on MemberException {
      _rollback(id, old);
      rethrow;
    } catch (_) {
      _rollback(id, old);
      throw const MemberException('Không đổi được vai trò. Kiểm tra mạng rồi thử lại.');
    }
    return old;
  }

  /// Hoàn lại đúng một thành viên, không đè lên thay đổi khác xảy ra trong lúc chờ.
  void _rollback(String id, WorkspaceRole old) =>
      state = AsyncData([for (final m in _items) m.id == id ? m.copyWith(role: old) : m]);
}

final membersProvider = AsyncNotifierProvider<MembersNotifier, List<Member>>(MembersNotifier.new, retry: (_, _) => null);

/// Lời mời đang chờ (chỉ Chủ sở hữu/Quản trị viên được xem).
final pendingInvitesProvider = FutureProvider<List<PendingInvite>>((ref) => ref.watch(membersRepositoryProvider).loadPending());
