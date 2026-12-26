import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/local/local_workspace_store.dart' show localWorkspaceId;
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/sync_providers.dart' show docStoreProvider;
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/data/providers/workspace_guard_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/fake_functions_gateway.dart';

/// Q267: mở lại app vào đúng không gian đang dùng, theo từng tài khoản, với đúng vai ngay từ đầu.
class OfflineStore extends InMemoryDocStore {
  bool offline = false;
  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) => offline ? Future.error(Exception('mạng')) : super.list(collectionPath, limit: limit);
}

late OfflineStore store;
late SharedPreferences prefs;
late FirebaseAuthRepository auth;
late String uid;

Future<ProviderContainer> _launch() async {
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    useLocalDataProvider.overrideWithValue(true),
    releaseModeProvider.overrideWithValue(true),
    authRepositoryProvider.overrideWithValue(auth),
    docStoreProvider.overrideWithValue(store),
    functionsGatewayProvider.overrideWithValue(FakeFunctionsGateway()),
    currentRoleProvider.overrideWith(LocalModeRoleNotifier.new),
    workspaceAbsentCheckProvider.overrideWithValue(() async {}),
  ]);
  addTearDown(c.dispose);
  if (auth.currentUser != null) c.read(sessionProvider.notifier).signIn(uid: auth.currentUser!.id); // như app thật: phiên đã đăng nhập
  c.listen(workspaceGuardProvider, (_, _) {});
  c.listen(currentRoleProvider, (_, _) {});
  return c;
}

Future<void> _load(ProviderContainer c) async {
  await c.read(workspacesProvider.future);
  await pumpEventQueue();
}

/// Lần dùng trước: chuyển sang không gian chung 'b' (vai Người chỉnh sửa).
Future<void> _useShared() async {
  final c = await _launch();
  await _load(c);
  await c.read(workspacesProvider.notifier).switchTo('b');
  c.dispose();
}

void main() {
  setUp(() async {
    SharedPreferences.setMockInitialValues({'pref.localWs.name': 'Nhà'});
    prefs = await SharedPreferences.getInstance();
    auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
    await auth.signUpWithEmail('lan@example.com', 'mat-khau-dai');
    uid = auth.currentUser!.id;
    store = OfflineStore();
    await store.commit([
      DocWrite.set('users/$uid/memberships/b', {'wid': 'b', 'role': 'editor'}),
      DocWrite.set('workspaces/b', {'name': 'Gia đình'}),
      DocWrite.set('workspaces/b/members/$uid', {'role': 'editor'}),
    ]);
  });

  test('mở lại vào đúng không gian, đúng vai ngay từ lần đọc đầu tiên', () async {
    await _useShared();
    final c = await _launch();
    expect(c.read(currentWorkspaceIdProvider), 'b');
    expect(c.read(currentRoleProvider), WorkspaceRole.editor);
  });

  test('không có mạng vẫn mở đúng không gian, không báo mất quyền', () async {
    await _useShared();
    store.offline = true;
    final c = await _launch();
    await _load(c);
    expect(c.read(currentWorkspaceIdProvider), 'b');
    expect(c.read(currentRoleProvider), WorkspaceRole.editor);
    expect(c.read(workspaceNoticeProvider), isNull);
  });

  test('vai đổi trên máy chủ lúc app đóng: theo vai mới khi danh sách về', () async {
    await _useShared();
    await store.commit([DocWrite.set('users/$uid/memberships/b', {'wid': 'b', 'role': 'viewer'})]);
    final c = await _launch();
    await _load(c);
    expect(c.read(currentRoleProvider), WorkspaceRole.viewer);
    c.dispose();
    expect((await _launch()).read(currentRoleProvider), WorkspaceRole.viewer);
  });

  test('có mã không gian đã lưu mà không có vai: chỉ xem, không bao giờ tự cho sửa', () async {
    await _useShared();
    for (final k in prefs.getKeys().where((k) => k.startsWith('pref.workspace.role.')).toList()) {
      await prefs.remove(k);
    }
    expect((await _launch()).read(currentRoleProvider), WorkspaceRole.viewer);
  });

  test('không còn là thành viên: về cá nhân kèm câu báo có tên; lần mở sau ở cá nhân', () async {
    await _useShared();
    await store.commit([DocWrite.delete('users/$uid/memberships/b'), DocWrite.delete('workspaces/b/members/$uid')]);
    final c = await _launch(); // đồng bộ đang tắt (mặc định): vẫn phải phát hiện được
    await _load(c);
    expect(c.read(currentWorkspaceIdProvider), localWorkspaceId);
    expect(c.read(currentRoleProvider), WorkspaceRole.owner);
    expect(c.read(workspaceNoticeProvider), 'Gia đình');
    c.dispose();
    expect((await _launch()).read(currentWorkspaceIdProvider), localWorkspaceId);
  });

  test('rời không gian cuối cùng (mã rỗng): không nhớ mã rỗng, mở lại về cá nhân', () async {
    await _useShared();
    final c = await _launch();
    c.read(currentWorkspaceIdProvider.notifier).set('');
    c.dispose();
    final again = await _launch();
    expect(again.read(currentWorkspaceIdProvider), localWorkspaceId);
    expect(again.read(currentRoleProvider), WorkspaceRole.owner);
  });

  test('chỉ vắng khỏi danh sách mà máy chủ vẫn ghi là thành viên: không kết luận bị gỡ', () async {
    await _useShared();
    await store.commit([DocWrite.delete('users/$uid/memberships/b')]);
    final c = await _launch();
    await _load(c);
    expect(c.read(currentWorkspaceIdProvider), 'b');
    expect(c.read(workspaceNoticeProvider), isNull);
  });

  test('đăng xuất rồi tài khoản khác: không lộ lựa chọn của người trước; người cũ quay lại vẫn còn', () async {
    await _useShared();
    final c = await _launch();
    expect(c.read(currentWorkspaceIdProvider), 'b');
    await auth.signOut();
    c.read(sessionProvider.notifier).signOut();
    await pumpEventQueue();
    expect(c.read(currentWorkspaceIdProvider), localWorkspaceId);
    expect(c.read(currentRoleProvider), WorkspaceRole.owner);
    await auth.signUpWithEmail('minh@example.com', 'mat-khau-dai');
    c.read(sessionProvider.notifier).signIn(uid: auth.currentUser!.id);
    await pumpEventQueue();
    expect(c.read(currentWorkspaceIdProvider), localWorkspaceId);
    await auth.signOut();
    c.read(sessionProvider.notifier).signOut();
    await auth.signInWithEmail('lan@example.com', 'mat-khau-dai');
    c.read(sessionProvider.notifier).signIn(uid: uid);
    await pumpEventQueue();
    expect(c.read(currentWorkspaceIdProvider), 'b');
    expect(c.read(currentRoleProvider), WorkspaceRole.editor);
  });
}
