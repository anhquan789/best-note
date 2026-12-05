import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../fake/fake_workspace_admin_repository.dart';
import '../repositories/workspace_admin_repository.dart';
import '../workspace/danger_policy.dart';
import '../workspace/workspace_policy.dart';
import 'reminder_providers.dart' show releaseModeProvider;

/// Release chưa có cổng thật (TODO M1) nên null → giao diện báo "chưa khả dụng".
final workspaceAdminRepositoryProvider = Provider<WorkspaceAdminRepository?>((ref) => ref.watch(releaseModeProvider) ? null : FakeWorkspaceAdminRepository());

/// Id không gian đang mở. TODO(M1): lưu lựa chọn cuối cùng của người dùng.
class CurrentWorkspaceIdNotifier extends Notifier<String> {
  @override
  String build() => 'w1';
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

  /// Chuyển quyền chủ sở hữu của không gian đang mở cho [toId]; mình thành Quản trị viên. Cần mạng; không đổi gì nếu thất bại.
  Future<void> transferOwnership(String toId) => throw UnimplementedError();

  /// Rời không gian đang mở rồi chuyển sang nơi khác (trả mã nơi mới, rỗng nếu không còn nơi nào).
  Future<String> leaveCurrent({required bool wipeLocal}) => throw UnimplementedError();

  /// Yêu cầu xóa không gian đang mở (phải gõ đúng tên). Còn hoàn tác được trong hạn.
  Future<DeletionPlan> requestDelete(String typedName) => throw UnimplementedError();

  /// Hoàn tác yêu cầu xóa còn trong hạn.
  Future<void> undoDelete() => throw UnimplementedError();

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
