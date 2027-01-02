import 'dart:async';

import '../errors/err_code.dart';
import '../../core/models/workspace_role.dart';
import '../models/member.dart';
import '../profile/profile_name.dart';
import '../repositories/members_repository.dart';

enum FakeMembersScenario { normal, empty, loading, error }

/// Dữ liệu mẫu theo design/prototype/assets/js/data.js (6 người) và ws-members.html (2 lời mời); chỉ dùng cho debug và test.
class FakeMembersRepository implements MembersRepository {
  FakeMembersRepository([this.scenario = FakeMembersScenario.normal, DateTime? now]) : _now = now ?? DateTime.now().toUtc();
  final FakeMembersScenario scenario;
  final DateTime _now;
  List<Member>? _items;

  /// Id của "tôi" trong dữ liệu mẫu (chủ sở hữu).
  static const meId = 'u1';

  @override
  Future<List<Member>> load() async {
    if (scenario == FakeMembersScenario.loading) return Completer<List<Member>>().future;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (scenario == FakeMembersScenario.error) throw MemberException(ErrCode.membersLoadFail.msg);
    return _items ??= [
      const Member(id: 'u1', name: 'Quân Phạm', initial: 'Q', colorIndex: 0, email: 'quan@example.com', role: WorkspaceRole.owner, online: true),
      if (scenario != FakeMembersScenario.empty) ...const [
        Member(id: 'u2', name: 'Linh Trần', initial: 'L', colorIndex: 3, email: 'linh@example.com', role: WorkspaceRole.admin, online: true),
        Member(id: 'u3', name: '田中 優子', initial: '田', colorIndex: 1, email: 'tanaka@example.com', role: WorkspaceRole.editor),
        Member(id: 'u4', name: 'Minh Nguyễn', initial: 'M', colorIndex: 4, email: 'minh@example.com', role: WorkspaceRole.commenter),
        Member(id: 'u5', name: '佐藤 健', initial: '佐', colorIndex: 2, email: 'sato@example.com', role: WorkspaceRole.viewer),
        Member(id: 'u6', name: 'Hà Lê', initial: 'H', colorIndex: 5, email: 'ha@example.com', role: WorkspaceRole.editor),
      ],
    ];
  }

  @override
  Future<List<PendingInvite>> loadPending() async {
    if (scenario == FakeMembersScenario.empty) return const [];
    return [
      PendingInvite(id: 'p1', email: 'hung.vo@example.com', role: WorkspaceRole.editor, sentAt: _now.subtract(const Duration(hours: 2))),
      PendingInvite(id: 'p2', email: 'yamada@example.com', role: WorkspaceRole.viewer, sentAt: _now.subtract(const Duration(days: 1))),
    ];
  }

  @override
  Future<void> setRole(String id, {required WorkspaceRole expected, required WorkspaceRole to}) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final items = _items ?? await load();
    final cur = items.where((m) => m.id == id).firstOrNull;
    if (cur == null) throw MemberException(ErrCode.memberGone.msg);
    if (cur.role != expected) throw MemberException.conflict(cur);
    _items = [for (final m in items) m.id == id ? m.copyWith(role: to) : m];
  }

  @override
  Future<void> setDisplayName(String id, String name) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    final items = _items ?? await load();
    if (!items.any((m) => m.id == id)) throw MemberException(ErrCode.memberGone.msg);
    _items = [for (final m in items) m.id == id ? m.copyWith(name: name, initial: profileInitial(name)) : m];
  }

  @override
  Future<void> remove(String id) async {
    await Future<void>.delayed(const Duration(milliseconds: 200));
    final items = _items ?? await load();
    if (!items.any((m) => m.id == id)) throw MemberException(ErrCode.memberGone.msg);
    _items = [for (final m in items) if (m.id != id) m];
  }

  /// Giả lập người khác đổi vai trò ở nơi khác (dùng trong test và để thử xung đột).
  void changeElsewhere(String id, WorkspaceRole role) {
    final items = _items;
    if (items == null) return;
    _items = [for (final m in items) m.id == id ? m.copyWith(role: role) : m];
  }
}
