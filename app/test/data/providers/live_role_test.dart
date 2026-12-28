import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart' show sharedPreferencesProvider;
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/live_role.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/workspace/last_workspace.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _Ws extends CurrentWorkspaceIdNotifier {
  _Ws(this.id);
  final String id;
  @override
  String build() => id;
}

/// Q386: người khác đổi vai của mình (hạ xuống chỉ xem, nâng lên, chuyển quyền chủ) khi app đang mở: vai ở máy phải theo, không đợi mở lại app.
/// Vai lấy từ danh sách không gian mà lượt đồng bộ đã đọc sẵn, nên không tốn lượt đọc máy chủ nào thêm.
void main() {
  late SharedPreferences prefs;

  Future<ProviderContainer> make({String wid = 'w1'}) async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    LastWorkspace.write(prefs, 'u', const LastWorkspace(id: 'w1', name: 'Nhóm', role: WorkspaceRole.editor));
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      cloudAdminUidProvider.overrideWithValue('u'),
      currentWorkspaceIdProvider.overrideWith(() => _Ws(wid)),
    ]);
    addTearDown(c.dispose);
    c.read(currentRoleProvider.notifier).set(WorkspaceRole.editor);
    return c;
  }

  for (final role in [WorkspaceRole.viewer, WorkspaceRole.owner]) {
    test('máy chủ ghi ${role.name}: vai ở máy đổi theo và được nhớ cho lần mở sau', () async {
      final c = await make();
      c.read(openRoleRefreshProvider)({'w1': role.name, 'w2': 'admin'});
      expect(c.read(currentRoleProvider), role);
      final last = LastWorkspace.read(prefs, 'u')!;
      expect((last.id, last.name, last.role), ('w1', 'Nhóm', role));
    });
  }

  test('không có trong danh sách (đọc lỗi, bị gỡ): giữ vai cũ', () async {
    final c = await make();
    for (final roles in [<String, String>{}, {'w2': 'viewer'}]) {
      c.read(openRoleRefreshProvider)(roles);
      expect(c.read(currentRoleProvider), WorkspaceRole.editor);
    }
  });

  test('vai lạ của bản app mới hơn: chỉ xem, đúng như danh sách không gian ghi', () async {
    final c = await make();
    c.read(openRoleRefreshProvider)({'w1': 'vai-moi'});
    expect(c.read(currentRoleProvider), WorkspaceRole.viewer);
    expect(LastWorkspace.read(prefs, 'u')!.role, WorkspaceRole.viewer);
  });

  test('đang ở không gian cá nhân: không đụng tới vai', () async {
    final c = await make(wid: 'local-ws');
    c.read(openRoleRefreshProvider)({'w1': 'viewer', 'local-ws': 'viewer'});
    expect(c.read(currentRoleProvider), WorkspaceRole.editor);
  });
}
