import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/data/workspace/workspace_policy.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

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

class _FailingRepo extends FakeWorkspaceAdminRepository {
  @override
  Future<void> updateInfo(String id, {required String name, required int colorIndex}) async => throw Exception('mạng');
}

ProviderContainer boot({WorkspaceRole role = WorkspaceRole.owner, bool offline = false, WorkspaceAdminRepository? repo, bool release = false}) {
  final c = ProviderContainer(overrides: [
    currentRoleProvider.overrideWith(() => _Role(role)),
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (repo != null) workspaceAdminRepositoryProvider.overrideWithValue(repo) else if (release) workspaceAdminRepositoryProvider.overrideWithValue(null), // ý của test: chưa có cổng máy chủ
  ]);
  addTearDown(c.dispose);
  return c;
}

Future<void> expectError(Future<void> f, WorkspaceAdminError e) => expectLater(f, throwsA(isA<WorkspaceAdminException>().having((x) => x.error, 'error', e)));

/// SCR-WS-SETTINGS / SCR-WS-SWITCHER: danh sách, đổi tên/màu, chuyển không gian.
void main() {
  group('bản giả', () {
    test('có ba không gian mẫu, không gian đầu là của chủ sở hữu', () async {
      final all = await FakeWorkspaceAdminRepository().loadAll();
      expect(all.map((w) => w.id), ['w1', 'w2', 'w3']);
      expect(all.first.role, WorkspaceRole.owner);
      expect(all.any((w) => w.unread > 0), isTrue);
    });
    test('updateInfo ghi tên và màu; không gian không có thì ném notFound', () async {
      final r = FakeWorkspaceAdminRepository();
      await r.updateInfo('w1', name: 'Tên mới', colorIndex: 4);
      final w1 = (await r.loadAll()).first;
      expect((w1.name, w1.colorIndex, w1.initial), ('Tên mới', 4, 'T'));
      await expectError(r.updateInfo('zz', name: 'x', colorIndex: 0), WorkspaceAdminError.notFound);
    });
    test('kịch bản có nơi đã bị gỡ', () async {
      final all = await FakeWorkspaceAdminRepository(withRemoved: true).loadAll();
      expect(removedFrom(all), hasLength(1));
    });
  });

  group('WorkspacesNotifier', () {
    test('tải danh sách; không gian đang mở mặc định là w1', () async {
      final c = boot();
      final all = await c.read(workspacesProvider.future);
      expect(all, hasLength(3));
      expect(c.read(currentWorkspaceIdProvider), 'w1');
      expect(c.read(currentWorkspaceProvider)!.name, all.first.name);
    });
    test('release chưa có cổng: báo unavailable', () async {
      final c = boot(release: true);
      await expectLater(c.read(workspacesProvider.future), throwsA(isA<WorkspaceAdminException>().having((e) => e.error, 'error', WorkspaceAdminError.unavailable)));
      expect(c.read(currentWorkspaceProvider), isNull);
    });
    test('đổi tên và màu: cắt khoảng trắng, danh sách cập nhật', () async {
      final c = boot();
      await c.read(workspacesProvider.future);
      await c.read(workspacesProvider.notifier).updateInfo(name: '  Studio Mới  ', colorIndex: 2);
      final w = c.read(currentWorkspaceProvider)!;
      expect((w.name, w.colorIndex, w.initial), ('Studio Mới', 2, 'S'));
    });
    test('quản trị viên đổi được; editor, commenter, viewer bị từ chối', () async {
      for (final role in [WorkspaceRole.editor, WorkspaceRole.commenter, WorkspaceRole.viewer]) {
        final c = boot(role: role);
        await c.read(workspacesProvider.future);
        await expectError(c.read(workspacesProvider.notifier).updateInfo(name: 'X', colorIndex: 0), WorkspaceAdminError.forbidden);
        expect(c.read(currentWorkspaceProvider)!.name, isNot('X'), reason: role.name);
      }
      final a = boot(role: WorkspaceRole.admin);
      await a.read(workspacesProvider.future);
      await a.read(workspacesProvider.notifier).updateInfo(name: 'Admin đổi', colorIndex: 1);
      expect(a.read(currentWorkspaceProvider)!.name, 'Admin đổi');
    });
    test('ngoại tuyến: cần mạng, tên cũ được giữ', () async {
      final c = boot(offline: true);
      final before = (await c.read(workspacesProvider.future)).first.name;
      await expectError(c.read(workspacesProvider.notifier).updateInfo(name: 'X', colorIndex: 0), WorkspaceAdminError.needsNetwork);
      expect(c.read(currentWorkspaceProvider)!.name, before);
    });
    test('tên rỗng và tên quá dài bị từ chối; đúng 60 ký tự thì được', () async {
      final c = boot();
      await c.read(workspacesProvider.future);
      final n = c.read(workspacesProvider.notifier);
      await expectError(n.updateInfo(name: '   ', colorIndex: 0), WorkspaceAdminError.emptyName);
      await expectError(n.updateInfo(name: 'a' * 61, colorIndex: 0), WorkspaceAdminError.nameTooLong);
      await n.updateInfo(name: 'a' * 60, colorIndex: 0);
      expect(c.read(currentWorkspaceProvider)!.name, 'a' * 60);
    });
    test('lưu lỗi thì giữ tên cũ và báo cần mạng', () async {
      final c = boot(repo: _FailingRepo());
      final before = (await c.read(workspacesProvider.future)).first.name;
      await expectError(c.read(workspacesProvider.notifier).updateInfo(name: 'Mới', colorIndex: 0), WorkspaceAdminError.needsNetwork);
      expect(c.read(currentWorkspaceProvider)!.name, before);
    });
    test('chuyển không gian: đổi id đang mở, cho phép khi ngoại tuyến', () async {
      final c = boot(offline: true);
      await c.read(workspacesProvider.future);
      await c.read(workspacesProvider.notifier).switchTo('w2');
      expect(c.read(currentWorkspaceIdProvider), 'w2');
      expect(c.read(currentWorkspaceProvider)!.id, 'w2');
    });
    test('không chuyển được tới nơi không có hoặc đã bị gỡ', () async {
      final c = boot(repo: FakeWorkspaceAdminRepository(withRemoved: true));
      final all = await c.read(workspacesProvider.future);
      final gone = removedFrom(all).single;
      await expectError(c.read(workspacesProvider.notifier).switchTo(gone.id), WorkspaceAdminError.removed);
      await expectError(c.read(workspacesProvider.notifier).switchTo('zz'), WorkspaceAdminError.notFound);
      expect(c.read(currentWorkspaceIdProvider), 'w1');
    });
  });
}
