import '../../core/models/workspace_role.dart';
import '../local/local_workspace_store.dart' show localWorkspaceId;
import '../errors/err_code.dart';
import '../firebase/doc_store.dart';
import '../models/member.dart';
import '../repositories/members_repository.dart';
import '../repositories/workspace_admin_repository.dart';
import '../firebase/firestore_remote_gateway.dart' show isPersonalCloudId;
import 'danger_policy.dart';
import 'functions_gateway.dart';
import 'workspace_policy.dart';

/// Lý do hỏng do Function trả (mã callable + mã lý do) → lỗi hiển thị của quản trị không gian. Không đưa mã kỹ thuật ra giao diện.
WorkspaceAdminError adminErrorOf(FunctionsFailure f) => switch (f.code) {
      'unauthenticated' => WorkspaceAdminError.recentLoginRequired,
      'permission-denied' => WorkspaceAdminError.forbidden,
      'not-found' => WorkspaceAdminError.notFound,
      'resource-exhausted' => WorkspaceAdminError.limitReached,
      'unavailable' || 'deadline-exceeded' => WorkspaceAdminError.needsNetwork,
      'failed-precondition' => switch (f.message) {
          'recentLoginRequired' => WorkspaceAdminError.recentLoginRequired,
          'ownerMustTransfer' => WorkspaceAdminError.ownerMustTransfer,
          'onlyMember' => WorkspaceAdminError.onlyMember,
          'pendingDeletion' => WorkspaceAdminError.pendingDeletion,
          'nameMismatch' => WorkspaceAdminError.nameMismatch,
          'undoExpired' => WorkspaceAdminError.undoExpired,
          'notPendingDelete' => WorkspaceAdminError.notFound,
          _ => WorkspaceAdminError.unavailable,
        },
      _ => WorkspaceAdminError.unavailable,
    };

/// Như [adminErrorOf] cho thao tác trên thành viên: [denied] khi thiếu quyền, [fallback] cho lỗi còn lại.
ErrCode memberErrorOf(FunctionsFailure f, {required ErrCode denied, required ErrCode fallback}) => switch (adminErrorOf(f)) {
      WorkspaceAdminError.forbidden => denied,
      WorkspaceAdminError.notFound => ErrCode.memberGone,
      WorkspaceAdminError.pendingDeletion => ErrCode.workspacePendingDeletion,
      WorkspaceAdminError.needsNetwork => ErrCode.serverUnreachable,
      _ => fallback,
    };

/// Số trang tối đa đọc một lần (memberships, members).
const _listLimit = 200;

/// Số màu chọn được (khớp `eventColors` của token và `WORKSPACE_COLOR_COUNT` ở functions).
const _colorCount = 8;

/// Màu avatar ổn định theo mã (chỉ số vào `eventColors`, nơi dùng lấy phần dư theo bảng màu).
int _colorOf(String id) => id.codeUnits.fold(0, (a, b) => a + b);

/// Tạo không gian chung (chỉ kho trên máy chủ làm được).
abstract class SharedWorkspaceCreator {
  /// Trả mã không gian mới.
  Future<String> create(String name);
}

/// Quản trị không gian trên máy chủ (R3 lát A3): danh sách lấy từ `users/{uid}/memberships`, mọi thay đổi quyền đi qua Cloud Functions
/// (Rules không cho client ghi). Không gian cá nhân trên máy vẫn do [local] giữ. Lỗi mạng KHÔNG bao giờ được coi là thành công.
class CloudWorkspaceAdminRepository implements WorkspaceAdminRepository, SharedWorkspaceCreator {
  CloudWorkspaceAdminRepository({required this.local, required this.store, required this.functions, required this.uid, required this.wipe, required this.now});
  final WorkspaceAdminRepository local;
  final DocStore store;
  final FunctionsGateway functions;
  final String uid;

  /// Xóa dữ liệu của một không gian khỏi máy.
  final Future<void> Function(String wid) wipe;
  final DateTime Function() now;

  @override
  Future<List<WorkspaceSummary>> loadAll() async {
    final mine = await local.loadAll();
    try {
      return [...mine, ...await _shared()];
    } catch (_) {
      // Ngoại tuyến hay máy chủ lỗi: vẫn mở được không gian trên máy; không có gì để mở thì nói rõ cần mạng.
      if (mine.isNotEmpty) return mine;
      throw const WorkspaceAdminException(WorkspaceAdminError.needsNetwork);
    }
  }

  Future<List<WorkspaceSummary>> _shared() async {
    final out = <WorkspaceSummary>[];
    for (final m in await store.list('users/$uid/memberships', limit: _listLimit)) {
      if (isPersonalCloudId(m.id)) continue;
      // Vai bản app mới hơn thêm vào: hiện với quyền thấp nhất, như danh sách thành viên; bỏ qua thì cả không gian biến mất (Q388).
      final role = m.data['role'] is String ? WorkspaceRole.values.asNameMap()[m.data['role']] ?? WorkspaceRole.viewer : null;
      final Map<String, Object?>? ws;
      try {
        ws = await store.get('workspaces/${m.id}');
      } on DocPermissionDenied {
        continue; // chỉ mục cũ: đã bị gỡ
      }
      if (ws == null || role == null) continue;
      final name = '${ws['name'] ?? ''}';
      final deleteAt = ws['deleteAt'];
      final color = ws['colorIndex'];
      out.add(WorkspaceSummary(id: m.id, name: name, initial: initialOf(name), colorIndex: color is int ? color : _colorOf(m.id), role: role, deletionUndoUntilUtc: deleteAt is DateTime ? deleteAt.toUtc() : null));
    }
    return out;
  }

  Future<Map<String, Object?>> _call(String function, Map<String, Object?> data) async {
    try {
      return await functions.call(function, data);
    } on FunctionsFailure catch (f) {
      throw WorkspaceAdminException(adminErrorOf(f));
    }
  }

  @override
  Future<String> create(String name) async => '${(await _call('createWorkspace', {'name': name.trim()}))['workspaceId']}';

  @override
  Future<void> updateInfo(String id, {required String name, required int colorIndex}) async {
    if (id == localWorkspaceId) return local.updateInfo(id, name: name, colorIndex: colorIndex);
    // Màu của không gian chưa đặt màu là số suy từ mã: đưa về trong bảng màu trước khi gửi.
    await _call('updateWorkspaceInfo', {'workspaceId': id, 'name': name, 'colorIndex': colorIndex % _colorCount});
  }

  @override
  Future<void> transferOwnership(String id, String toMemberId) async => _call('transferOwnership', {'workspaceId': id, 'targetUid': toMemberId});

  @override
  Future<void> leave(String id, {required bool wipeLocal}) async {
    await _call('leaveWorkspace', {'workspaceId': id});
    if (wipeLocal) await wipe(id);
  }

  @override
  Future<DeletionPlan> scheduleDelete(String id, {required String typedName}) async {
    final res = await _call('scheduleDeleteWorkspace', {'workspaceId': id, 'confirmName': typedName.trim()});
    final at = res['deleteAt'];
    final requested = now().toUtc();
    return DeletionPlan(requestedAtUtc: requested, undoUntilUtc: at is int ? DateTime.fromMillisecondsSinceEpoch(at, isUtc: true) : scheduleDeletion(requested).undoUntilUtc);
  }

  @override
  Future<void> undoDelete(String id) async => _call('undoDeleteWorkspace', {'workspaceId': id});
}

/// Thành viên của một không gian chung: đọc `workspaces/{wid}/members` (tên, vai; không có email), đổi vai và đuổi qua Functions.
class CloudMembersRepository implements MembersRepository {
  CloudMembersRepository({required this.store, required this.functions, required this.wid, required this.local});
  final DocStore store;
  final FunctionsGateway functions;
  final String wid;

  /// Đổi tên hiển thị của chính mình lưu ở máy (đẩy lên không gian chung bằng `syncMemberProfile` là lát sau).
  final MembersRepository local;

  String get _members => 'workspaces/$wid/members';

  Member _member(String id, Map<String, Object?> d) {
    final name = '${d['displayName'] ?? ''}';
    return Member(id: id, name: name, initial: name.isEmpty ? '?' : initialOf(name), colorIndex: _colorOf(id), role: WorkspaceRole.values.asNameMap()[d['role']] ?? WorkspaceRole.viewer);
  }

  Future<T> _read<T>(Future<T> Function() read) async {
    try {
      return await read();
    } on DocUnavailable {
      throw MemberException(ErrCode.serverUnreachable.msg);
    } on DocPermissionDenied {
      throw MemberException(ErrCode.membersLoadFail.msg);
    }
  }

  @override
  Future<List<Member>> load() => _read(() async => [for (final d in await store.list(_members, limit: _listLimit)) _member(d.id, d.data)]);

  /// Lời mời thật là lát A4.
  @override
  Future<List<PendingInvite>> loadPending() async => const [];

  Future<void> _call(String function, Map<String, Object?> data, {required ErrCode denied, required ErrCode fallback}) async {
    try {
      await functions.call(function, data);
    } on FunctionsFailure catch (f) {
      throw MemberException(memberErrorOf(f, denied: denied, fallback: fallback).msg);
    }
  }

  @override
  Future<void> setRole(String id, {required WorkspaceRole expected, required WorkspaceRole to}) async {
    final current = await _read(() => store.get('$_members/$id'));
    if (current == null) throw MemberException(ErrCode.memberGone.msg);
    final member = _member(id, current);
    if (member.role != expected) throw MemberException.conflict(member);
    await _call('setMemberRole', {'workspaceId': wid, 'targetUid': id, 'role': to.name}, denied: ErrCode.noPermSetRole, fallback: ErrCode.roleChangeFailed);
  }

  @override
  Future<void> setDisplayName(String id, String name) async {
    await local.load(); // kho trên máy tạo hàng "tôi" lúc tải; đang ở không gian chung thì có thể chưa tải lần nào
    await local.setDisplayName(id, name);
  }

  @override
  Future<void> remove(String id) => _call('removeMember', {'workspaceId': wid, 'targetUid': id}, denied: ErrCode.noPermRemoveMember, fallback: ErrCode.memberRemoveFailed);
}
