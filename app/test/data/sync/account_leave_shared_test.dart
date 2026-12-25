import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/doc_store.dart';
import 'package:best_note/data/firebase/firebase_auth_repository.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/data/sync/account_deletion.dart';
import 'package:best_note/data/workspace/functions_gateway.dart';
import 'package:best_note/data/workspace/leave_shared.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../support/fake_functions_gateway.dart';

class _Marker implements PendingDeletionMarker {
  bool value = false;
  @override
  bool get isSet => value;
  @override
  Future<void> set() async => value = true;
  @override
  Future<void> clear() async => value = false;
}

class _ListFails extends InMemoryDocStore {
  _ListFails(this.error);
  final Object error;
  @override
  Future<List<DocSnap>> list(String collectionPath, {required int limit}) => Future.error(error);
}

/// Q187 phần 2: rời không gian chung NGAY TRƯỚC khi xóa tài khoản; bị chặn thì chưa đụng gì.
void main() {
  late FakeFunctionsGateway fn;
  late InMemoryDocStore store;
  setUp(() {
    fn = FakeFunctionsGateway();
    store = InMemoryDocStore();
  });

  Future<void> leave([DocStore? s]) => leaveSharedWorkspaces(store: s ?? store, functions: fn, uid: 'me');

  group('leaveSharedWorkspaces', () {
    test('không có không gian chung (hoặc chỉ p_) thì không gọi hàm: Functions chưa deploy vẫn xóa được tài khoản', () async {
      await leave();
      await store.commit([DocWrite.set('users/me/memberships/p_me', {'role': 'owner'})]);
      await leave();
      await leave(_ListFails(const DocPermissionDenied()));
      expect(fn.calls, isEmpty);
    });

    test('có không gian chung thì gọi leaveAllWorkspaces', () async {
      await store.commit([DocWrite.set('users/me/memberships/a', {'role': 'editor'})]);
      await leave();
      expect(fn.calls.single.$1, 'leaveAllWorkspaces');
    });

    test('mất mạng khi đọc danh sách: ném lỗi mạng, không coi là không có gì', () async {
      await expectLater(leave(_ListFails(const DocUnavailable())), throwsA(isA<DocUnavailable>()));
    });

    test('hàm từ chối: ném lỗi quản trị tương ứng', () async {
      await store.commit([DocWrite.set('users/me/memberships/a', {'role': 'owner'})]);
      for (final (code, message, want) in [
        ('failed-precondition', 'ownerMustTransfer', WorkspaceAdminError.ownerMustTransfer),
        ('failed-precondition', 'recentLoginRequired', WorkspaceAdminError.recentLoginRequired),
        ('unavailable', '', WorkspaceAdminError.needsNetwork),
      ]) {
        fn.failure = FunctionsFailure(code, message);
        await expectLater(leave(), throwsA(isA<WorkspaceAdminException>().having((e) => e.error, 'error', want)));
      }
    });
  });

  group('AccountDeleter', () {
    late FirebaseAuthRepository auth;
    late _Marker marker;
    late List<String> events;
    late String uid;

    setUp(() async {
      auth = FirebaseAuthRepository(FakeFirebaseAuthGateway());
      await auth.signUpWithEmail('lan@example.com', 'mat-khau-dai');
      uid = auth.currentUser!.id;
      await store.commit([DocWrite.set('users/$uid', {'name': 'Lan'})]);
      marker = _Marker();
      events = [];
    });

    AccountDeleter make({Object? fail}) => AccountDeleter(
          service: AccountDeletionService(store: store, uid: uid),
          auth: auth,
          marker: marker,
          stopSync: () => events.add('stopSync'),
          leaveShared: () async {
            events.add('leave');
            if (fail != null) throw fail;
          },
        );

    test('rời trước mọi việc khác', () async {
      await make().run();
      expect(events, ['leave', 'stopSync']);
      expect(auth.currentUser, isNull);
    });

    test('rời thất bại: không tắt đồng bộ, không đặt dấu, không xóa gì', () async {
      await expectLater(make(fail: const WorkspaceAdminException(WorkspaceAdminError.ownerMustTransfer)).run(), throwsA(isA<WorkspaceAdminException>()));
      expect(events, ['leave']);
      expect(marker.isSet, isFalse);
      expect(await store.get('users/$uid'), isNotNull);
      expect(auth.currentUser, isNotNull);
    });

    test('chạy tiếp lần xóa dở (đã có dấu): không gọi lại hàm đòi đăng nhập gần đây', () async {
      marker.value = true;
      expect(await make(fail: const WorkspaceAdminException(WorkspaceAdminError.recentLoginRequired)).resumeIfPending(), isTrue);
      expect(events, ['stopSync']);
    });
  });
}
