import 'package:flutter/foundation.dart' show visibleForTesting;
import '../errors/err_code.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../drift/drift_members_repository.dart';
import 'auth_providers.dart' show soleUserModeProvider;
import 'database_providers.dart';
import '../fake/fake_members_repository.dart';
import '../models/member.dart';
import '../profile/profile_name.dart';
import '../rules/workspace_rules.dart';
import '../workspace/workspace_policy.dart';
import '../repositories/members_repository.dart';
import '../local/local_workspace_store.dart' show localWorkspaceId;
import '../workspace/cloud_workspace_repositories.dart';
import 'cloud_workspace_providers.dart';
import 'sync_providers.dart' show docStoreProvider;
import 'workspace_admin_providers.dart' show currentWorkspaceIdProvider;

/// Bản release phải nối repository thật (M1); chỉ debug/test dùng bản giả.
final membersRepositoryProvider = Provider<MembersRepository>((ref) {
  final own = ref.watch(ownMembersRepositoryProvider);
  if (ref.watch(cloudAdminUidProvider) == null) return own;
  final wid = ref.watch(currentWorkspaceIdProvider);
  if (wid == localWorkspaceId) return own;
  return CloudMembersRepository(store: ref.watch(docStoreProvider)!, functions: ref.watch(functionsGatewayProvider)!, wid: wid, local: own);
});

/// Kho hồ sơ/thành viên của TÀI KHOẢN: luôn dùng DB gốc và outbox gốc, không theo không gian đang mở (đổi tên hồ sơ ở w1 không ghi vào outbox của w1).
final ownMembersRepositoryProvider = Provider<MembersRepository>((ref) => _ownMembersRepository(ref));

MembersRepository _ownMembersRepository(Ref ref) {
  if (ref.watch(useLocalDataProvider)) {
    // Phiên cục bộ: người dùng duy nhất của máy là Chủ sở hữu, chưa có tên (tự đặt ở Hồ sơ).
    final me = ref.watch(soleUserModeProvider) ? Member(id: ref.watch(meIdProvider), name: '', initial: '?', colorIndex: 0, role: WorkspaceRole.owner) : null;
    return DriftMembersRepository(ref.watch(baseDatabaseProvider), outbox: ref.watch(baseOutboxRecorderProvider), ensureMe: me);
  }
  return FakeMembersRepository();
}

/// Id của người đang dùng app. Phiên cục bộ dùng id người dùng cục bộ; TODO(M1): lấy từ Firebase Auth uid.
final meIdProvider = Provider<String>((ref) => ref.watch(soleUserModeProvider) ? ref.watch(currentUserIdProvider) : FakeMembersRepository.meId);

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

/// Danh sách thành viên: NGUỒN DUY NHẤT cho màn Thành viên. Email chỉ có với Chủ sở hữu/Quản trị viên (các vai trò khác chỉ thấy tên).
/// Cập nhật lạc quan, hoàn lại khi lỗi và phát hiện xung đột như `CalendarNotifier`.
class MembersNotifier extends AsyncNotifier<List<Member>> {
  @override
  Future<List<Member>> build() async {
    final canAdmin = ref.watch(currentRoleProvider.select((r) => r.canAdmin));
    final all = await ref.watch(membersRepositoryProvider).load();
    return canAdmin ? all : [for (final m in all) m.withoutEmail()];
  }

  List<Member> get _items => state.asData?.value ?? const [];

  /// Áp dụng việc chuyển quyền chủ sở hữu từ [fromId] sang [toId] vào danh sách (sau khi máy chủ đã xác nhận).
  void applyTransfer(String fromId, String toId) => state = AsyncData(applyOwnershipTransfer(_items, fromId: fromId, toId: toId));

  /// Đổi vai trò của [id] sang [to]; trả vai trò cũ (để "Hoàn tác"). [expected] là vai trò người dùng đã thấy (mặc định: đang có).
  /// Vai trò đã bị đổi ở nơi khác: ném [MemberException.conflict] và danh sách quay về bản mới. Hoàn tác truyền
  /// `expected: vai trò vừa đặt` nên không bao giờ đè lên vai trò mới hơn. Quyền kiểm ở đây, Security Rules mới là chốt chặn thật.
  Future<WorkspaceRole> setRole(String id, WorkspaceRole to, {WorkspaceRole? expected}) async {
    final actor = ref.read(currentRoleProvider);
    final target = _items.where((m) => m.id == id).firstOrNull;
    if (target == null) throw MemberException(ErrCode.memberGone.msg);
    if (id == ref.read(meIdProvider)) throw MemberException(ErrCode.cannotChangeOwnRole.msg);
    final seen = expected ?? target.role;
    if (!canAssign(actor, seen, to)) throw MemberException(ErrCode.noPermSetRole.msg);
    final optimistic = target.copyWith(role: to);
    _swap(target, optimistic);
    try {
      await ref.read(membersRepositoryProvider).setRole(id, expected: seen, to: to);
    } on MemberException catch (e) {
      _swap(optimistic, e.remote == null ? target : _keepEmailPolicy(e.remote!));
      rethrow;
    } catch (_) {
      _swap(optimistic, target);
      throw MemberException(ErrCode.roleChangeFailed.msg);
    }
    return seen;
  }

  /// Đổi tên hiển thị của chính mình (đã kiểm bằng [validateProfileName] ở nơi gọi; tên không hợp lệ ném [ArgumentError]).
  /// Cập nhật lạc quan, hoàn lại khi ghi lỗi.
  Future<void> renameMe(String raw) async {
    if (validateProfileName(raw) != null) throw ArgumentError.value(raw, 'raw');
    final name = raw.trim();
    final id = ref.read(meIdProvider);
    final target = _items.where((m) => m.id == id).firstOrNull;
    if (target == null) throw MemberException(ErrCode.memberGone.msg);
    final optimistic = target.copyWith(name: name, initial: profileInitial(name));
    _swap(target, optimistic);
    try {
      await ref.read(membersRepositoryProvider).setDisplayName(id, name);
    } on MemberException {
      _swap(optimistic, target);
      rethrow;
    } catch (_) {
      _swap(optimistic, target);
      throw MemberException(ErrCode.saveFailed.msg);
    }
  }

  /// Xóa thành viên [id]; trả thành viên đã xóa (để hoàn tác khi cần). Kiểm quyền bằng [canRemoveMember].
  Future<Member> remove(String id) async {
    final actor = ref.read(currentRoleProvider);
    final all = _items;
    final target = all.where((m) => m.id == id).firstOrNull;
    if (target == null) throw MemberException(ErrCode.memberGone.msg);
    if (!canRemoveMember(actor, ref.read(meIdProvider), target, all)) throw MemberException(ErrCode.noPermRemoveMember.msg);
    state = AsyncData([for (final m in all) if (m.id != id) m]);
    try {
      await ref.read(membersRepositoryProvider).remove(id);
    } on MemberException {
      _restore(target, all);
      rethrow;
    } catch (_) {
      _restore(target, all);
      throw MemberException(ErrCode.memberRemoveFailed.msg);
    }
    return target;
  }

  /// Đưa [target] về đúng chỗ cũ (theo [before]) nếu chưa có trong danh sách hiện tại.
  void _restore(Member target, List<Member> before) {
    final cur = state.asData?.value ?? const <Member>[];
    if (cur.any((m) => m.id == target.id)) return;
    final ids = {...cur.map((m) => m.id), target.id};
    state = AsyncData([for (final m in before) if (ids.contains(m.id)) (m.id == target.id ? target : cur.firstWhere((c) => c.id == m.id))]);
  }

  /// Chỉ cho test: mô phỏng đồng bộ đưa về vai trò mới của [id] trong lúc một thao tác đang chờ.
  @visibleForTesting
  void debugApplyRemote(String id, WorkspaceRole role) =>
      state = AsyncData([for (final m in _items) m.id == id ? m.copyWith(role: role) : m]);

  Member _keepEmailPolicy(Member m) => ref.read(currentRoleProvider).canAdmin ? m : m.withoutEmail();

  /// Thay [expected] bằng [replacement] CHỈ khi trong danh sách hiện tại thành viên đó vẫn đúng là [expected] (cùng đối tượng).
  /// Nếu trong lúc chờ có thay đổi khác lên thành viên này (đồng bộ về bản mới, đổi tiếp) thì giữ bản hiện tại, không hoàn lại nhầm.
  void _swap(Member expected, Member replacement) {
    final cur = state.asData?.value;
    if (cur == null) return;
    final now = cur.where((m) => m.id == expected.id).firstOrNull;
    if (!identical(now, expected)) return;
    state = AsyncData([for (final m in cur) m.id == expected.id ? replacement : m]);
  }
}

final membersProvider = AsyncNotifierProvider<MembersNotifier, List<Member>>(MembersNotifier.new, retry: (_, _) => null);

/// Lời mời đang chờ (có email người được mời): chỉ Chủ sở hữu/Quản trị viên; vai trò khác nhận danh sách rỗng ngay tại tầng dữ liệu.
/// Security Rules mới là chốt chặn thật.
final pendingInvitesProvider = FutureProvider<List<PendingInvite>>((ref) async {
  if (!ref.watch(currentRoleProvider.select((r) => r.canAdmin))) return const [];
  return ref.watch(membersRepositoryProvider).loadPending();
});
