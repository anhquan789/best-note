import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/data/workspace/danger_policy.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:best_note/data/providers/workspace_guard_providers.dart';
import 'package:flutter_test/flutter_test.dart';
import '../support/wait_until.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

DateTime clock = DateTime.utc(2026, 12, 5, 9);

class Ctx {
  Ctx(this.c, this.repo);
  final ProviderContainer c;
  final FakeWorkspaceAdminRepository repo;
}

Future<Ctx> boot({WorkspaceRole role = WorkspaceRole.owner, String me = FakeMembersRepository.meId, bool offline = false, bool release = false, FakeMembersScenario members = FakeMembersScenario.normal}) async {
  clock = DateTime.utc(2026, 12, 5, 9);
  final repo = FakeWorkspaceAdminRepository(now: () => clock);
  final c = ProviderContainer(overrides: [
    currentRoleProvider.overrideWith(() => _Role(role)),
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(release),
    clockProvider.overrideWithValue(() => clock),
    meIdProvider.overrideWithValue(me),
    membersRepositoryProvider.overrideWithValue(FakeMembersRepository(members)),
    workspaceAdminRepositoryProvider.overrideWithValue(release ? null : repo), // release: chưa có cổng máy chủ (ý của test)
  ]);
  addTearDown(c.dispose);
  c.listen(workspacesProvider, (_, _) {});
  c.listen(membersProvider, (_, _) {});
  if (!release) await c.read(workspacesProvider.future);
  await c.read(membersProvider.future);
  return Ctx(c, repo);
}

Future<void> expectError(Future<void> f, WorkspaceAdminError e) => expectLater(f, throwsA(isA<WorkspaceAdminException>().having((x) => x.error, 'error', e)));

WorkspaceSummary ws(Ctx x, String id) => x.c.read(workspacesProvider).requireValue.firstWhere((w) => w.id == id);

/// SCR-WS-TRANSFER-CONFIRM, SCR-WS-LEAVE, SCR-WS-DELETE: trạng thái và thao tác.
void main() {
  group('chuyển quyền chủ sở hữu', () {
    test('thành công: người nhận thành chủ, mình thành quản trị viên; luôn đúng một chủ', () async {
      final x = await boot();
      await x.c.read(workspacesProvider.notifier).transferOwnership('u3');
      final members = x.c.read(membersProvider).requireValue;
      expect(members.firstWhere((m) => m.id == 'u3').role, WorkspaceRole.owner);
      expect(members.firstWhere((m) => m.id == 'u1').role, WorkspaceRole.admin);
      expect(members.where((m) => m.role == WorkspaceRole.owner).length, 1);
      expect(x.c.read(currentRoleProvider), WorkspaceRole.admin);
      expect(ws(x, 'w1').role, WorkspaceRole.admin);
    });
    test('không phải chủ sở hữu: bị từ chối, không đổi gì', () async {
      final x = await boot(role: WorkspaceRole.admin);
      await expectError(x.c.read(workspacesProvider.notifier).transferOwnership('u3'), WorkspaceAdminError.forbidden);
      expect(x.c.read(membersProvider).requireValue.firstWhere((m) => m.id == 'u1').role, WorkspaceRole.owner);
    });
    test('người nhận không hợp lệ (mình, người không có trong không gian): invalidTarget', () async {
      final x = await boot();
      final n = x.c.read(workspacesProvider.notifier);
      await expectError(n.transferOwnership('u1'), WorkspaceAdminError.invalidTarget);
      await expectError(n.transferOwnership('khong-co'), WorkspaceAdminError.invalidTarget);
      expect(x.c.read(currentRoleProvider), WorkspaceRole.owner);
    });
    test('ngoại tuyến: cần mạng, mọi thứ giữ nguyên', () async {
      final x = await boot(offline: true);
      await expectError(x.c.read(workspacesProvider.notifier).transferOwnership('u3'), WorkspaceAdminError.needsNetwork);
      expect(x.c.read(currentRoleProvider), WorkspaceRole.owner);
      expect(x.c.read(membersProvider).requireValue.firstWhere((m) => m.id == 'u3').role, WorkspaceRole.editor);
    });
    test('máy chủ lỗi: không đổi gì ở máy', () async {
      final x = await boot();
      x.repo.failDanger = true;
      await expectError(x.c.read(workspacesProvider.notifier).transferOwnership('u3'), WorkspaceAdminError.needsNetwork);
      expect(x.c.read(currentRoleProvider), WorkspaceRole.owner);
      expect(x.c.read(membersProvider).requireValue.firstWhere((m) => m.id == 'u1').role, WorkspaceRole.owner);
    });
    test('release không có cổng: chưa khả dụng', () async {
      final x = await boot(release: true);
      await expectError(x.c.read(workspacesProvider.notifier).transferOwnership('u3'), WorkspaceAdminError.unavailable);
    });
  });

  group('rời không gian', () {
    test('thành viên thường rời được: nơi này biến khỏi danh sách, chuyển sang nơi khác, ghi nhận có xóa dữ liệu trên máy', () async {
      final x = await boot(role: WorkspaceRole.editor, me: 'u3');
      final next = await x.c.read(workspacesProvider.notifier).leaveCurrent(wipeLocal: true);
      expect(next, 'w2');
      expect(x.c.read(currentWorkspaceIdProvider), 'w2');
      expect(x.c.read(workspacesProvider).requireValue.any((w) => w.id == 'w1'), isFalse);
      expect(x.repo.lastLeaveWipe, isTrue);
    });
    test('giữ dữ liệu trên máy khi chọn không xóa', () async {
      final x = await boot(role: WorkspaceRole.editor, me: 'u3');
      await x.c.read(workspacesProvider.notifier).leaveCurrent(wipeLocal: false);
      expect(x.repo.lastLeaveWipe, isFalse);
    });
    test('chủ sở hữu chưa rời được: phải chuyển quyền trước', () async {
      final x = await boot();
      await expectError(x.c.read(workspacesProvider.notifier).leaveCurrent(wipeLocal: true).then((_) {}), WorkspaceAdminError.ownerMustTransfer);
      expect(x.c.read(workspacesProvider).requireValue.any((w) => w.id == 'w1'), isTrue);
    });
    test('chủ sở hữu là thành viên duy nhất: chỉ có thể xóa', () async {
      final x = await boot(members: FakeMembersScenario.empty);
      await expectError(x.c.read(workspacesProvider.notifier).leaveCurrent(wipeLocal: true).then((_) {}), WorkspaceAdminError.onlyMember);
    });
    test('không còn là thành viên: notMember', () async {
      final x = await boot(role: WorkspaceRole.editor, me: 'khong-co');
      await expectError(x.c.read(workspacesProvider.notifier).leaveCurrent(wipeLocal: true).then((_) {}), WorkspaceAdminError.notMember);
    });
    test('ngoại tuyến: vẫn là thành viên, không đổi gì', () async {
      final x = await boot(role: WorkspaceRole.editor, me: 'u3', offline: true);
      await expectError(x.c.read(workspacesProvider.notifier).leaveCurrent(wipeLocal: true).then((_) {}), WorkspaceAdminError.needsNetwork);
      expect(x.c.read(workspacesProvider).requireValue.any((w) => w.id == 'w1'), isTrue);
      expect(x.repo.lastLeaveWipe, isNull);
    });
    test('tự rời: không bị báo "mất quyền" (đặt không gian mới trước khi bỏ nơi cũ khỏi danh sách), kể cả khi hết nơi để mở', () async {
      final x = await boot(role: WorkspaceRole.editor, me: 'u3');
      x.c.listen(workspaceGuardProvider, (_, _) {});
      await x.c.read(workspacesProvider.notifier).leaveCurrent(wipeLocal: true);
      await waitUntil(() => x.c.read(currentWorkspaceIdProvider) == 'w2');
      expect(x.c.read(currentWorkspaceIdProvider), 'w2');
      expect(x.c.read(workspaceNoticeProvider), isNull);
      expect(x.c.read(lostWorkspaceIdsProvider), isEmpty);
    });
    test('đang ở nơi cuối cùng: rời xong không còn nơi nào (mã rỗng)', () async {
      final x = await boot(role: WorkspaceRole.editor, me: 'u3');
      final n = x.c.read(workspacesProvider.notifier);
      await n.leaveCurrent(wipeLocal: true);
      x.c.read(currentWorkspaceIdProvider.notifier).set('w3');
      x.c.invalidate(membersProvider);
      await x.c.read(membersProvider.future);
      await n.leaveCurrent(wipeLocal: true);
      expect(x.c.read(currentWorkspaceIdProvider), 'w2');
      x.c.read(currentWorkspaceIdProvider.notifier).set('w2');
      x.c.invalidate(membersProvider);
      await x.c.read(membersProvider.future);
      expect(await n.leaveCurrent(wipeLocal: true), '');
    });
  });

  group('xóa không gian', () {
    test('gõ sai tên: nameMismatch, chưa có gì bị đánh dấu xóa', () async {
      final x = await boot();
      await expectError(x.c.read(workspacesProvider.notifier).requestDelete('studio hoa mai').then((_) {}), WorkspaceAdminError.nameMismatch);
      expect(ws(x, 'w1').pendingDeletion, isFalse);
    });
    test('gõ đúng tên (bỏ khoảng trắng thừa): đánh dấu xóa kèm hạn hoàn tác 7 ngày; biến khỏi nơi chuyển sang được', () async {
      final x = await boot();
      final plan = await x.c.read(workspacesProvider.notifier).requestDelete('  Studio   Hoa Mai ');
      expect(plan.undoUntilUtc, clock.add(const Duration(days: 7)));
      expect(ws(x, 'w1').pendingDeletion, isTrue);
      expect(switchable(x.c.read(workspacesProvider).requireValue).any((w) => w.id == 'w1'), isFalse);
    });
    test('hoàn tác trong hạn: không gian trở lại bình thường', () async {
      final x = await boot();
      final n = x.c.read(workspacesProvider.notifier);
      await n.requestDelete('Studio Hoa Mai');
      clock = clock.add(const Duration(days: 3));
      await n.undoDelete();
      expect(ws(x, 'w1').pendingDeletion, isFalse);
    });
    test('hoàn tác sau hạn: undoExpired, vẫn đang chờ xóa', () async {
      final x = await boot();
      final n = x.c.read(workspacesProvider.notifier);
      await n.requestDelete('Studio Hoa Mai');
      clock = clock.add(const Duration(days: 7));
      await expectError(n.undoDelete(), WorkspaceAdminError.undoExpired);
      expect(ws(x, 'w1').pendingDeletion, isTrue);
    });
    test('chỉ chủ sở hữu được xóa', () async {
      final x = await boot(role: WorkspaceRole.admin);
      await expectError(x.c.read(workspacesProvider.notifier).requestDelete('Studio Hoa Mai').then((_) {}), WorkspaceAdminError.forbidden);
    });
    test('ngoại tuyến: cần mạng, chưa có gì bị đánh dấu xóa', () async {
      final x = await boot(offline: true);
      await expectError(x.c.read(workspacesProvider.notifier).requestDelete('Studio Hoa Mai').then((_) {}), WorkspaceAdminError.needsNetwork);
      expect(ws(x, 'w1').pendingDeletion, isFalse);
    });
    test('máy chủ lỗi: không đánh dấu xóa ở máy', () async {
      final x = await boot();
      x.repo.failDanger = true;
      await expectError(x.c.read(workspacesProvider.notifier).requestDelete('Studio Hoa Mai').then((_) {}), WorkspaceAdminError.needsNetwork);
      expect(ws(x, 'w1').pendingDeletion, isFalse);
    });
    test('release không có cổng: chưa khả dụng', () async {
      final x = await boot(release: true);
      await expectError(x.c.read(workspacesProvider.notifier).requestDelete('x').then((_) {}), WorkspaceAdminError.unavailable);
    });
  });

  test('canUseDanger khớp với vai trò hiện tại', () async {
    final x = await boot(role: WorkspaceRole.admin);
    expect(canUseDanger(x.c.read(currentRoleProvider)), isFalse);
  });
}
