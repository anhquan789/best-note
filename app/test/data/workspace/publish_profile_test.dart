import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/data/workspace/functions_gateway.dart';
import 'package:best_note/data/workspace/publish_profile.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_functions_gateway.dart';

/// Q190: tên mới lên tài khoản đăng nhập (làm mới token) RỒI mới đồng bộ vào không gian chung.
void main() {
  late FakeFirebaseAuthGateway gw;
  late FirebaseAuthRepository auth;
  late InMemoryDocStore store;
  late FakeFunctionsGateway fn;
  late String uid;

  setUp(() async {
    gw = FakeFirebaseAuthGateway();
    auth = FirebaseAuthRepository(gw);
    await auth.signUpWithEmail('lan@example.com', 'mat-khau-dai');
    uid = auth.currentUser!.id;
    store = InMemoryDocStore();
    fn = FakeFunctionsGateway();
    gw.calls.clear();
  });

  Future<void> publish() => publishProfileName(auth: auth, store: store, functions: fn, uid: uid, name: 'Lan Anh');

  test('tên được ghi lên tài khoản và người dùng hiện tại thấy tên mới', () async {
    await publish();
    expect(gw.currentUser!.displayName, 'Lan Anh');
    expect(auth.currentUser!.name, 'Lan Anh');
    expect(gw.calls, ['updateDisplayName']);
  });

  test('không có không gian chung thì không gọi hàm (Functions chưa deploy vẫn đổi tên được)', () async {
    await publish();
    expect(fn.calls, isEmpty);
  });

  test('có không gian chung: gọi syncMemberProfile SAU khi tài khoản đã có tên mới', () async {
    await store.commit([DocWrite.set('users/$uid/memberships/a', {'role': 'editor'})]);
    await publish();
    expect(fn.calls.single.$1, 'syncMemberProfile');
    expect(fn.calls.single.$2, isEmpty, reason: 'tên không gửi từ máy khách: Function lấy từ token');
  });

  test('tài khoản lỗi thì không gọi hàm; hàm lỗi thì ném ra để người dùng biết', () async {
    await store.commit([DocWrite.set('users/$uid/memberships/a', {'role': 'editor'})]);
    gw.failNext('network-request-failed');
    await expectLater(publish(), throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.network)));
    expect(fn.calls, isEmpty);
    fn.failure = const FunctionsFailure('unavailable');
    await expectLater(publish(), throwsA(anything));
  });
}
