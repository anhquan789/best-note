import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart' show sharedPreferencesProvider;
import '../fake/fake_workspace_admin_repository.dart';
import '../local/local_workspace_admin_repository.dart';
import '../local/local_workspace_store.dart';
import '../repositories/workspace_admin_repository.dart';
import '../workspace/danger_policy.dart';
import '../workspace/workspace_policy.dart';
import '../rules/workspace_rules.dart';
import 'members_providers.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Release chưa có cổng máy chủ (TODO M1): không gian cá nhân lưu cục bộ, các thao tác cần máy chủ báo "chưa khả dụng".
final workspaceAdminRepositoryProvider = Provider<WorkspaceAdminRepository?>((ref) => ref.watch(releaseModeProvider) ? LocalWorkspaceAdminRepository(LocalWorkspaceStore(ref.watch(sharedPreferencesProvider))) : FakeWorkspaceAdminRepository());

/// Id không gian đang mở. TODO(M1): lưu lựa chọn cuối cùng của người dùng.
class CurrentWorkspaceIdNotifier extends Notifier<String> {
  @override
  String build() => ref.watch(releaseModeProvider) ? localWorkspaceId : 'w1';
  void set(String id) => state = id;
}

final currentWorkspaceIdProvider = NotifierProvider<CurrentWorkspaceIdNotifier, String>(CurrentWorkspaceIdNotifier.new);

class WorkspacesNotifier extends AsyncNotifier<List<WorkspaceSummary>> {
  @override
  Future<List<WorkspaceSummary>> build() async {
    final repo = ref.watch(workspaceAdminRepositoryProvider);
    if (repo == null) throw const WorkspaceAdminException(WorkspaceAdminError.unavailable);
    return repo.loadAll();
  }

  /// Đổi tên/màu không gian đang mở. Kiểm quyền, mạng và tên trước; lưu lỗi thì giữ nguyên tên cũ.
  Future<void> updateInfo({required String name, required int colorIndex}) async {
    final trimmed = name.trim();
    if (!canEditWorkspaceInfo(ref.read(currentRoleProvider))) throw const WorkspaceAdminException(WorkspaceAdminError.forbidden);
    if (ref.read(offlineProvider)) throw const WorkspaceAdminException(WorkspaceAdminError.needsNetwork);
    if (trimmed.isEmpty) throw const WorkspaceAdminException(WorkspaceAdminError.emptyName);
    if (trimmed.runes.length > workspaceNameMax) throw const WorkspaceAdminException(WorkspaceAdminError.nameTooLong);
    final base = await future;
    final repo = ref.read(workspaceAdminRepositoryProvider);
    if (repo == null) throw const WorkspaceAdminException(WorkspaceAdminError.unavailable);
    final id = ref.read(currentWorkspaceIdProvider);
    try {
      await repo.updateInfo(id, name: trimmed, colorIndex: colorIndex);
    } on WorkspaceAdminException {
      rethrow;
    } catch (_) {
      throw const WorkspaceAdminException(WorkspaceAdminError.needsNetwork);
    }
    final cur = state.asData?.value ?? base;
    state = AsyncData([for (final w in cur) w.id == id ? w.copyWith(name: trimmed, colorIndex: colorIndex) : w]);
  }

  WorkspaceAdminRepository _repo() => ref.read(workspaceAdminRepositoryProvider) ?? (throw const WorkspaceAdminException(WorkspaceAdminError.unavailable));

  void _needOwner() {
    if (!canUseDanger(ref.read(currentRoleProvider))) throw const WorkspaceAdminException(WorkspaceAdminError.forbidden);
  }

  void _needOnline() {
    if (ref.read(offlineProvider)) throw const WorkspaceAdminException(WorkspaceAdminError.needsNetwork);
  }

  /// Gọi máy chủ: lỗi quản trị giữ nguyên, lỗi khác (mạng) coi là cần mạng; thất bại thì KHÔNG đổi gì ở máy.
  Future<T> _call<T>(Future<T> Function() f) async {
    try {
      return await f();
    } on WorkspaceAdminException {
      rethrow;
    } catch (_) {
      throw const WorkspaceAdminException(WorkspaceAdminError.needsNetwork);
    }
  }

  /// Chuyển quyền chủ sở hữu của không gian đang mở cho [toId]; mình thành Quản trị viên. Cần mạng; không đổi gì nếu thất bại.
  Future<void> transferOwnership(String toId) async {
    _needOwner();
    _needOnline();
    final repo = _repo();
    final meId = ref.read(meIdProvider);
    final members = await ref.read(membersProvider.future);
    if (!isValidTransferTarget(members, meId, toId) || checkTransferOwnership(members, actorId: meId, targetId: toId) is! RuleOk) {
      throw const WorkspaceAdminException(WorkspaceAdminError.invalidTarget);
    }
    final id = ref.read(currentWorkspaceIdProvider);
    await _call(() => repo.transferOwnership(id, toId));
    ref.read(membersProvider.notifier).applyTransfer(meId, toId);
    ref.read(currentRoleProvider.notifier).set(WorkspaceRole.admin);
    final cur = state.asData?.value ?? const <WorkspaceSummary>[];
    state = AsyncData([for (final w in cur) w.id == id ? w.copyWith(role: WorkspaceRole.admin) : w]);
  }

  /// Rời không gian đang mở rồi chuyển sang nơi khác (trả mã nơi mới, rỗng nếu không còn nơi nào).
  Future<String> leaveCurrent({required bool wipeLocal}) async {
    _needOnline();
    final repo = _repo();
    final meId = ref.read(meIdProvider);
    final members = await ref.read(membersProvider.future);
    switch (leaveBlockFor(members, meId)) {
      case LeaveBlock.none:
        break;
      case LeaveBlock.ownerMustTransfer:
        throw const WorkspaceAdminException(WorkspaceAdminError.ownerMustTransfer);
      case LeaveBlock.onlyMember:
        throw const WorkspaceAdminException(WorkspaceAdminError.onlyMember);
      case LeaveBlock.notMember:
        throw const WorkspaceAdminException(WorkspaceAdminError.notMember);
    }
    final id = ref.read(currentWorkspaceIdProvider);
    await _call(() => repo.leave(id, wipeLocal: wipeLocal));
    final rest = [for (final w in state.asData?.value ?? const <WorkspaceSummary>[]) if (w.id != id) w];
    state = AsyncData(rest);
    final next = switchable(rest).firstOrNull?.id ?? '';
    ref.read(currentWorkspaceIdProvider.notifier).set(next);
    return next;
  }

  /// Yêu cầu xóa không gian đang mở (phải gõ đúng tên). Còn hoàn tác được trong hạn.
  Future<DeletionPlan> requestDelete(String typedName) async {
    _needOwner();
    _needOnline();
    final repo = _repo();
    final id = ref.read(currentWorkspaceIdProvider);
    final cur = await future;
    final w = cur.where((x) => x.id == id).firstOrNull;
    if (w == null) throw const WorkspaceAdminException(WorkspaceAdminError.notFound);
    if (checkDeleteWorkspace(role: ref.read(currentRoleProvider), workspaceName: w.name, typedName: typedName) is! RuleOk) {
      throw const WorkspaceAdminException(WorkspaceAdminError.nameMismatch);
    }
    final plan = await _call(() => repo.scheduleDelete(id, typedName: typedName));
    state = AsyncData([for (final x in state.asData?.value ?? cur) x.id == id ? x.copyWith(deletionUndoUntilUtc: plan.undoUntilUtc) : x]);
    return plan;
  }

  /// Hoàn tác yêu cầu xóa còn trong hạn.
  Future<void> undoDelete() async {
    _needOwner();
    _needOnline();
    final repo = _repo();
    final id = ref.read(currentWorkspaceIdProvider);
    final cur = await future;
    final until = cur.where((x) => x.id == id).firstOrNull?.deletionUndoUntilUtc;
    if (until == null) throw const WorkspaceAdminException(WorkspaceAdminError.notFound);
    if (!ref.read(clockProvider)().toUtc().isBefore(until)) throw const WorkspaceAdminException(WorkspaceAdminError.undoExpired);
    await _call(() => repo.undoDelete(id));
    state = AsyncData([for (final x in state.asData?.value ?? cur) x.id == id ? x.copyWith(clearDeletion: true) : x]);
  }

  /// Tạo được không gian chung (chỉ khi quản trị chạy trên máy chủ).
  bool get canCreate => false;

  Future<void> createShared(String name) async => throw UnimplementedError();

  /// Chuyển sang không gian [id]; không vào được nơi đã bị gỡ hay không tồn tại. Làm được cả khi ngoại tuyến (mở mục đã tải).
  Future<void> switchTo(String id) async {
    final all = await future;
    final target = all.where((w) => w.id == id).firstOrNull;
    if (target == null) throw const WorkspaceAdminException(WorkspaceAdminError.notFound);
    if (target.removed) throw const WorkspaceAdminException(WorkspaceAdminError.removed);
    ref.read(currentWorkspaceIdProvider.notifier).set(id);
  }
}

final workspacesProvider = AsyncNotifierProvider<WorkspacesNotifier, List<WorkspaceSummary>>(WorkspacesNotifier.new, retry: (_, _) => null);

/// Không gian đang mở trong danh sách (null khi chưa tải hay không có).
final currentWorkspaceProvider = Provider<WorkspaceSummary?>((ref) {
  final id = ref.watch(currentWorkspaceIdProvider);
  return ref.watch(workspacesProvider).asData?.value.where((w) => w.id == id).firstOrNull;
});
