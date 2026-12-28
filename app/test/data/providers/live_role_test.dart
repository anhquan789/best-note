import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/live_role.dart';
import 'package:best_note/data/providers/sync_providers.dart' show docStoreProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Ws extends CurrentWorkspaceIdNotifier {
  _Ws(this.id);
  final String id;
  @override
  String build() => id;
}

class _Down extends InMemoryDocStore {
  @override
  Future<Map<String, Object?>?> get(String path) async => throw const DocUnavailable();
}

/// Q386: người khác đổi vai của mình (hạ xuống chỉ xem, nâng lên, chuyển quyền chủ) khi app đang mở: vai ở máy phải theo, không đợi mở lại app.
void main() {
  ProviderContainer make(InMemoryDocStore store, {String wid = 'w1'}) {
    final c = ProviderContainer(overrides: [
      cloudAdminUidProvider.overrideWithValue('u'),
      docStoreProvider.overrideWithValue(store),
      currentWorkspaceIdProvider.overrideWith(() => _Ws(wid)),
    ]);
    addTearDown(c.dispose);
    c.read(currentRoleProvider.notifier).set(WorkspaceRole.editor);
    return c;
  }

  Future<InMemoryDocStore> serverWith(String role) async {
    final s = InMemoryDocStore();
    await s.commit([DocWrite.set('workspaces/w1/members/u', {'role': role})]);
    return s;
  }

  test('bị hạ xuống chỉ xem: vai ở máy đổi theo', () async {
    final c = make(await serverWith('viewer'));
    await c.read(openRoleRefreshProvider)();
    expect(c.read(currentRoleProvider), WorkspaceRole.viewer);
  });

  test('được chuyển quyền chủ: thành chủ sở hữu', () async {
    final c = make(await serverWith('owner'));
    await c.read(openRoleRefreshProvider)();
    expect(c.read(currentRoleProvider), WorkspaceRole.owner);
  });

  test('vai không đổi: không làm gì', () async {
    final c = make(await serverWith('editor'));
    await c.read(openRoleRefreshProvider)();
    expect(c.read(currentRoleProvider), WorkspaceRole.editor);
  });

  test('không đọc được (mất mạng) hoặc không còn thấy dòng thành viên: giữ vai cũ, việc bị gỡ do luồng khác xử lý', () async {
    final offline = make(_Down());
    await offline.read(openRoleRefreshProvider)();
    expect(offline.read(currentRoleProvider), WorkspaceRole.editor);
    final gone = make(InMemoryDocStore());
    await gone.read(openRoleRefreshProvider)();
    expect(gone.read(currentRoleProvider), WorkspaceRole.editor);
  });

  test('không gian cá nhân: không đọc máy chủ', () async {
    final c = make(_Down(), wid: 'local-ws');
    await c.read(openRoleRefreshProvider)();
    expect(c.read(currentRoleProvider), WorkspaceRole.editor);
  });
}
