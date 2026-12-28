import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/local/local_workspace_admin_repository.dart';
import 'package:best_note/data/local/local_workspace_store.dart';
import 'package:best_note/data/workspace/cloud_workspace_repositories.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_functions_gateway.dart';

/// Q388: bản app mới hơn thêm một vai mà bản này không biết. Không gian vẫn phải có trong danh sách (quyền thấp nhất), không được biến mất.
void main() {
  test('vai lạ: không gian vẫn hiện, quyền người xem', () async {
    SharedPreferences.setMockInitialValues({});
    final store = InMemoryDocStore();
    await store.commit([
      DocWrite.set('workspaces/w1', {'name': 'Nhóm', 'ownerUid': 'u9', 'kind': 'shared'}),
      DocWrite.set('users/u1/memberships/w1', {'wid': 'w1', 'role': 'manager'}),
    ]);
    final repo = CloudWorkspaceAdminRepository(local: LocalWorkspaceAdminRepository(LocalWorkspaceStore(await SharedPreferences.getInstance())), store: store, functions: FakeFunctionsGateway(), uid: 'u1', wipe: (_) async {}, now: () => DateTime.utc(2026));
    final shared = [for (final w in await repo.loadAll()) if (w.id == 'w1') w];
    expect(shared, hasLength(1));
    expect(shared.single.role, WorkspaceRole.viewer);
  });
}
