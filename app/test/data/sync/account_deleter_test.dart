import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/data/sync/account_deletion.dart';
import 'package:flutter_test/flutter_test.dart';

const email = 'lan.anh@example.com', pw = 'mat-khau-bi-mat';

class _Marker implements PendingDeletionMarker {
  bool value = false;
  @override
  bool get isSet => value;
  @override
  Future<void> set() async => value = true;
  @override
  Future<void> clear() async => value = false;
}

/// Q163: điều phối xóa tài khoản: đồng bộ tắt trước, đám mây rồi mới tài khoản đăng nhập; dấu "đang xóa" ở máy để lần mở sau tiếp tục.
void main() {
  late FakeFirebaseAuthGateway gw;
  late FirebaseAuthRepository auth;
  late InMemoryDocStore store;
  late _Marker marker;
  late List<String> events;
  late String uid;

  setUp(() async {
    gw = FakeFirebaseAuthGateway();
    auth = FirebaseAuthRepository(gw);
    await auth.signUpWithEmail(email, pw);
    uid = auth.currentUser!.id;
    store = InMemoryDocStore();
    await store.commit([
      DocWrite.set('users/$uid', {'name': 'Lan'}),
      DocWrite.set('workspaces/p_$uid', {'name': 'Nhà'}),
      DocWrite.set('workspaces/p_$uid/members/$uid', {'role': 'owner'}),
      DocWrite.set('workspaces/p_$uid/notes/n1', {'title': 'x'}),
    ]);
    marker = _Marker();
    events = [];
  });

  AccountDeleter make() => AccountDeleter(
        service: AccountDeletionService(store: store, uid: uid),
        auth: auth,
        marker: marker,
        stopSync: () => events.add('stopSync'),
      );

  test('chạy đủ: tắt đồng bộ, đánh dấu, xóa đám mây, xóa tài khoản, bỏ dấu; dữ liệu trên máy không bị đụng', () async {
    await make().run();
    expect(events, ['stopSync']);
    expect(await store.get('workspaces/p_$uid'), isNull);
    expect(await store.get('users/$uid'), isNull);
    expect(auth.currentUser, isNull);
    expect(marker.isSet, false);
  });

  test('tài khoản chưa xóa được vì cần đăng nhập lại: đám mây đã sạch nhưng dấu còn để mở lại là tiếp tục', () async {
    gw.failNext('requires-recent-login');
    await expectLater(make().run(), throwsA(isA<AuthException>().having((e) => e.code, 'code', AuthErrorCode.sessionExpired)));
    expect(marker.isSet, true);
    expect(await store.get('workspaces/p_$uid'), isNull);
    expect(auth.currentUser, isNotNull);
    await auth.reauthenticateWithPassword(pw);
    await make().run();
    expect(marker.isSet, false);
    expect(auth.currentUser, isNull);
  });

  test('lỗi đám mây: không xóa tài khoản đăng nhập, dấu còn', () async {
    final failing = _FailingStore(store);
    final d = AccountDeleter(service: AccountDeletionService(store: failing, uid: uid), auth: auth, marker: marker, stopSync: () {});
    await expectLater(d.run(), throwsA(isA<DocUnavailable>()));
    expect(auth.currentUser, isNotNull);
    expect(marker.isSet, true);
  });

  test('resumeIfPending: không có dấu thì không làm gì (không gọi mạng); có dấu thì chạy tiếp và trả true', () async {
    expect(await make().resumeIfPending(), false);
    expect(events, isEmpty);
    expect(await store.get('workspaces/p_$uid'), isNotNull);
    marker.value = true;
    expect(await make().resumeIfPending(), true);
    expect(await store.get('workspaces/p_$uid'), isNull);
    expect(auth.currentUser, isNull);
  });

  test('resumeIfPending nuốt lỗi (mạng, cần đăng nhập lại): trả false, dấu còn, không ném ở lúc mở app', () async {
    marker.value = true;
    gw.failNext('requires-recent-login');
    expect(await make().resumeIfPending(), false);
    expect(marker.isSet, true);
  });
}

class _FailingStore extends InMemoryDocStore {
  _FailingStore(this.base);
  final InMemoryDocStore base;
  @override
  Future<Map<String, Object?>?> get(String path) => base.get(path);
  @override
  Future<List<DocSnap>> list(String c, {required int limit}) => base.list(c, limit: limit);
  @override
  Future<void> commit(List<DocWrite> writes) => Future.error(const DocUnavailable());
}
