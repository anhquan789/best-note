import 'package:best_note/core/services/connectivity_service.dart';
import 'package:best_note/core/services/fake_connectivity_service.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/core/router/guards.dart' show sessionProvider;
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/cloud_workspace_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart' show docStoreProvider;
import 'package:best_note/data/workspace/functions_gateway.dart';
import 'package:best_note/data/workspace/pending_profile_name.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../support/fake_functions_gateway.dart';

/// Q192: đổi tên lúc ngoại tuyến thì giữ dấu bền, tự đẩy lại khi có mạng hoặc mở app; không đẩy nhầm sang tài khoản khác.
void main() {
  late SharedPreferences prefs;
  late FakeFirebaseAuthGateway gw;
  late FirebaseAuthRepository auth;
  late InMemoryDocStore store;
  late FakeFunctionsGateway fn;
  late FakeConnectivityService net;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    prefs = await SharedPreferences.getInstance();
    gw = FakeFirebaseAuthGateway();
    auth = FirebaseAuthRepository(gw);
    await auth.signUpWithEmail('lan@example.com', 'mat-khau-dai');
    store = InMemoryDocStore();
    await store.commit([DocWrite.set('users/${auth.currentUser!.id}/memberships/a', {'role': 'editor'})]);
    fn = FakeFunctionsGateway();
    net = FakeConnectivityService();
    gw.calls.clear();
  });

  /// Một lần "mở app": provider mới, cùng ổ lưu và cùng phiên đăng nhập.
  ProviderContainer open() {
    final c = ProviderContainer(overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      useLocalDataProvider.overrideWithValue(true),
      authRepositoryProvider.overrideWithValue(auth),
      docStoreProvider.overrideWithValue(store),
      functionsGatewayProvider.overrideWithValue(fn),
      connectivityServiceProvider.overrideWithValue(net),
    ]);
    addTearDown(c.dispose);
    c.read(sessionProvider.notifier).signIn();
    return c;
  }

  Future<void> settle() async {
    for (var i = 0; i < 10; i++) {
      await Future<void>.delayed(Duration.zero);
    }
  }

  Future<void> renameOffline(ProviderContainer c, String name) async {
    fn.failure = const FunctionsFailure('unavailable');
    await expectLater(c.read(publishProfileNameProvider)!(name), throwsA(anything));
    fn.failure = null;
    fn.calls.clear();
    gw.calls.clear();
  }

  String? pending() => PendingProfileNames(prefs).read(auth.currentUser!.id);

  test('đẩy thành công thì không để lại dấu', () async {
    await open().read(publishProfileNameProvider)!('Lan Anh');
    expect(pending(), isNull);
  });

  test('đẩy lỗi: giữ dấu; mở lại app có mạng thì đẩy đúng một lần', () async {
    await renameOffline(open(), 'Lan Anh');
    expect(pending(), 'Lan Anh');
    final c = open();
    c.listen(profileNameRetryProvider, (_, _) {});
    await settle();
    expect(fn.calls.map((x) => x.$1), ['syncMemberProfile']);
    expect(gw.currentUser!.displayName, 'Lan Anh');
    expect(pending(), isNull);
    final again = open();
    again.listen(profileNameRetryProvider, (_, _) {});
    await settle();
    expect(fn.calls, hasLength(1));
  });

  test('có mạng trở lại khi app đang mở thì đẩy', () async {
    final c = open();
    c.listen(profileNameRetryProvider, (_, _) {});
    await settle();
    net.setOnline(false);
    await settle();
    await renameOffline(c, 'Lan Anh');
    await settle();
    expect(fn.calls, isEmpty);
    net.setOnline(true);
    await settle();
    expect(fn.calls.map((x) => x.$1), ['syncMemberProfile']);
    expect(pending(), isNull);
  });

  test('đổi tài khoản: không đẩy tên của tài khoản trước', () async {
    await renameOffline(open(), 'Tên của Lan');
    final first = auth.currentUser!.id;
    await auth.signOut();
    await auth.signUpWithEmail('minh@example.com', 'mat-khau-dai');
    gw.calls.clear();
    final c = open();
    c.listen(profileNameRetryProvider, (_, _) {});
    await settle();
    expect(fn.calls, isEmpty);
    expect(gw.calls, isNot(contains('updateDisplayName')));
    expect(PendingProfileNames(prefs).read(first), 'Tên của Lan');
  });

  test('đăng xuất thì bỏ dấu', () async {
    final c = open();
    await renameOffline(c, 'Lan Anh');
    final uid = auth.currentUser!.id;
    await c.read(authControllerProvider.notifier).signOut();
    expect(PendingProfileNames(prefs).read(uid), isNull);
  });

  test('hai lượt đẩy chồng nhau không đẩy trùng', () async {
    final c = open();
    await renameOffline(c, 'Lan Anh');
    c.listen(profileNameRetryProvider, (_, _) {});
    await Future.wait([c.read(publishProfileNameProvider)!('Lan Anh'), settle()]);
    await settle();
    expect(fn.calls, hasLength(1));
    expect(pending(), isNull);
  });
}
