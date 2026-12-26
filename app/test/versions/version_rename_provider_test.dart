import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_versions_repository.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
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

ProviderContainer make({WorkspaceRole role = WorkspaceRole.owner, bool offline = false, bool release = false}) {
  final c = ProviderContainer(overrides: [
    if (release) releaseModeProvider.overrideWithValue(true) else versionsRepositoryProvider.overrideWithValue(FakeVersionsRepository()),
    currentRoleProvider.overrideWith(() => _Role(role)),
    if (offline) offlineProvider.overrideWith(_Offline.new),
  ]);
  addTearDown(c.dispose);
  return c;
}

Future<void> expectError(Future<Object?> f, VersionError e) async {
  try {
    await f;
    fail('đáng lẽ phải lỗi $e');
  } on VersionException catch (x) {
    expect(x.error, e);
  }
}

/// Đặt tên phiên bản: cần quyền sửa và mạng; không đổi nội dung; thành công thì lịch sử làm mới có tên.
void main() {
  test('fake: rename đổi tên đúng bản, nội dung nguyên vẹn; bản lạ → notFound', () async {
    final repo = FakeVersionsRepository();
    final before = await repo.history('n1');
    final v = await repo.rename('n1', before[1].id, '  Trước khi họp ');
    expect(v.name, 'Trước khi họp');
    final after = await repo.history('n1');
    expect(after.map((x) => x.name), [null, 'Trước khi họp', null, null, null]);
    expect(identical(after[1].doc, before[1].doc), isTrue);
    await expectError(repo.rename('n1', 'khong-co', 'x'), VersionError.notFound);
  });

  test('fake: tên rỗng xóa tên', () async {
    final repo = FakeVersionsRepository();
    final id = (await repo.history('n1'))[0].id;
    await repo.rename('n1', id, 'Bản chốt');
    expect((await repo.rename('n1', id, '')).name, isNull);
  });

  test('provider: thành công → trả bản có tên và lịch sử làm mới hiện tên', () async {
    final c = make();
    c.listen(versionHistoryProvider('n1'), (_, _) {});
    final h = await c.read(versionHistoryProvider('n1').future);
    final v = await c.read(versionRenameProvider)('n1', h[2].id, 'Bản gửi khách');
    expect(v.name, 'Bản gửi khách');
    final after = await c.read(versionHistoryProvider('n1').future);
    expect(after.firstWhere((x) => x.id == h[2].id).name, 'Bản gửi khách');
    expect(after.length, h.length, reason: 'đặt tên không tạo phiên bản mới');
  });

  test('người xem và người bình luận không đặt được tên (forbidden)', () async {
    for (final r in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
      final c = make(role: r);
      await expectError(c.read(versionRenameProvider)('n1', 'n1-v1', 'x'), VersionError.forbidden);
    }
  });

  test('người chỉnh sửa trở lên đặt được', () async {
    for (final r in [WorkspaceRole.editor, WorkspaceRole.admin, WorkspaceRole.owner]) {
      final c = make(role: r);
      expect((await c.read(versionRenameProvider)('n1', 'n1-v1', 'x')).name, 'x');
    }
  });

  test('ngoại tuyến: cần mạng', () async {
    await expectError(make(offline: true).read(versionRenameProvider)('n1', 'n1-v1', 'x'), VersionError.needsNetwork);
  });

  test('release chưa có bản thật: báo lỗi (chưa khả dụng), không sập', () async {
    await expectError(make(release: true).read(versionRenameProvider)('n1', 'n1-v1', 'x'), VersionError.failed);
  });
}
