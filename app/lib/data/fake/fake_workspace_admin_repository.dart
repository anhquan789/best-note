import '../../core/models/workspace_role.dart';
import '../repositories/workspace_admin_repository.dart';
import '../workspace/danger_policy.dart';
import '../workspace/workspace_policy.dart';

/// Dữ liệu mẫu: ba không gian (khớp prototype ws-switcher), tùy chọn thêm một nơi đã bị gỡ. Chỉ debug và test.
class FakeWorkspaceAdminRepository implements WorkspaceAdminRepository {
  FakeWorkspaceAdminRepository({bool withRemoved = false, DateTime Function()? now})
      : _now = now ?? DateTime.now,
        _items = [
          const WorkspaceSummary(id: 'w1', name: 'Studio Hoa Mai', initial: 'S', colorIndex: 0, role: WorkspaceRole.owner),
          const WorkspaceSummary(id: 'w2', name: 'Kuma 開発チーム', initial: 'K', colorIndex: 1, role: WorkspaceRole.editor, unread: 3),
          const WorkspaceSummary(id: 'w3', name: 'Gia đình', initial: 'G', colorIndex: 2, role: WorkspaceRole.viewer),
          if (withRemoved) const WorkspaceSummary(id: 'w4', name: 'Nhóm cũ', initial: 'N', colorIndex: 3, role: WorkspaceRole.viewer, removed: true),
        ];
  List<WorkspaceSummary> _items;
  final DateTime Function() _now;

  /// Lần rời gần nhất: có xóa dữ liệu trên máy không (để test).
  bool? lastLeaveWipe;
  bool failDanger = false;
  DateTime get now => _now().toUtc();

  @override
  Future<List<WorkspaceSummary>> loadAll() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    return List.of(_items);
  }

  @override
  Future<void> updateInfo(String id, {required String name, required int colorIndex}) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final cur = _items.where((w) => w.id == id).firstOrNull;
    if (cur == null) throw const WorkspaceAdminException(WorkspaceAdminError.notFound);
    _items = [for (final w in _items) w.id == id ? w.copyWith(name: name, colorIndex: colorIndex) : w];
  }

  WorkspaceSummary _find(String id) => _items.where((w) => w.id == id).firstOrNull ?? (throw const WorkspaceAdminException(WorkspaceAdminError.notFound));

  Future<void> _danger() async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    if (failDanger) throw Exception('mạng');
  }

  @override
  Future<void> transferOwnership(String id, String toMemberId) async {
    await _danger();
    final cur = _find(id);
    _items = [for (final w in _items) w.id == cur.id ? w.copyWith(role: WorkspaceRole.admin) : w];
  }

  @override
  Future<void> leave(String id, {required bool wipeLocal}) async {
    await _danger();
    _find(id);
    lastLeaveWipe = wipeLocal;
    _items = [for (final w in _items) if (w.id != id) w];
  }

  @override
  Future<DeletionPlan> scheduleDelete(String id, {required String typedName}) async {
    await _danger();
    final cur = _find(id);
    if (typedName.trim().replaceAll(RegExp(r'\s+'), ' ') != cur.name) throw const WorkspaceAdminException(WorkspaceAdminError.nameMismatch);
    final plan = scheduleDeletion(now);
    _items = [for (final w in _items) w.id == id ? w.copyWith(deletionUndoUntilUtc: plan.undoUntilUtc) : w];
    return plan;
  }

  @override
  Future<void> undoDelete(String id) async {
    await _danger();
    final cur = _find(id);
    final until = cur.deletionUndoUntilUtc;
    if (until == null) throw const WorkspaceAdminException(WorkspaceAdminError.notFound);
    if (!now.isBefore(until)) throw const WorkspaceAdminException(WorkspaceAdminError.undoExpired);
    _items = [for (final w in _items) w.id == id ? w.copyWith(clearDeletion: true) : w];
  }
}
