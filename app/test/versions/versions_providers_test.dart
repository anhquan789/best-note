import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_versions_repository.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/versions_providers.dart';
import 'package:best_note/data/repositories/versions_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  @override
  bool build() => true;
}

ProviderContainer make({WorkspaceRole role = WorkspaceRole.owner, bool offline = false, VersionsRepository? repo}) {
  final c = ProviderContainer(overrides: [
    versionsRepositoryProvider.overrideWithValue(repo ?? FakeVersionsRepository()),
    currentRoleProvider.overrideWith(() => _Role(role)),
    if (offline) offlineProvider.overrideWith(_Offline.new),
  ]);
  addTearDown(c.dispose);
  return c;
}

/// Providers lịch sử phiên bản: mới nhất lên đầu; khôi phục cần quyền sửa và cần mạng, thành công thì lịch sử có thêm bản mới.
void main() {
  test('versionHistoryProvider trả lịch sử mới nhất lên đầu', () async {
    final c = make();
    final h = await c.read(versionHistoryProvider('n1').future);
    expect(h, hasLength(5));
    for (var i = 1; i < h.length; i++) {
      expect(h[i - 1].createdAt.isAfter(h[i].createdAt) || h[i - 1].createdAt == h[i].createdAt, isTrue);
    }
  });

  test('khôi phục thành công: trả bản mới, lịch sử làm mới có 6 bản và bản mới nhất là bản vừa tạo', () async {
    final c = make();
    c.listen(versionHistoryProvider('n1'), (_, _) {});
    final h = await c.read(versionHistoryProvider('n1').future);
    final v = await c.read(versionRestoreProvider)('n1', h[3].id);
    expect(v.restoredFromId, h[3].id);
    expect(v.authorId, c.read(meIdProvider));
    final after = await c.read(versionHistoryProvider('n1').future);
    expect(after, hasLength(6));
    expect(after.first.id, v.id);
  });

  test('người xem và người bình luận không khôi phục được (forbidden), lịch sử không đổi', () async {
    for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
      final c = make(role: role);
      c.listen(versionHistoryProvider('n1'), (_, _) {});
      final h = await c.read(versionHistoryProvider('n1').future);
      await expectLater(c.read(versionRestoreProvider)('n1', h[2].id), throwsA(isA<VersionException>().having((e) => e.error, 'error', VersionError.forbidden)), reason: '$role');
      expect(await c.read(versionHistoryProvider('n1').future), hasLength(5), reason: '$role');
    }
  });

  test('ngoại tuyến: khôi phục bị khóa (needsNetwork) và không đụng kho', () async {
    final c = make(offline: true);
    final h = await c.read(versionHistoryProvider('n1').future);
    await expectLater(c.read(versionRestoreProvider)('n1', h[2].id), throwsA(isA<VersionException>().having((e) => e.error, 'error', VersionError.needsNetwork)));
    expect(await c.read(versionHistoryProvider('n1').future), hasLength(5));
  });

  test('phiên bản không có: notFound; kho chưa khả dụng (release) thì lịch sử lỗi và khôi phục lỗi', () async {
    final c = make();
    await expectLater(c.read(versionRestoreProvider)('n1', 'khong-co'), throwsA(isA<VersionException>().having((e) => e.error, 'error', VersionError.notFound)));
    final none = ProviderContainer(overrides: [versionsRepositoryProvider.overrideWithValue(null)]);
    addTearDown(none.dispose);
    await expectLater(none.read(versionHistoryProvider('n1').future), throwsA(isA<VersionException>()));
    await expectLater(none.read(versionRestoreProvider)('n1', 'v'), throwsA(isA<VersionException>()));
  });

  test('người khôi phục là người dùng hiện tại (meIdProvider), không phải tác giả bản cũ', () async {
    final c = make();
    final h = await c.read(versionHistoryProvider('n1').future);
    final v = await c.read(versionRestoreProvider)('n1', h.last.id);
    expect(v.authorId, c.read(meIdProvider));
  });
}
