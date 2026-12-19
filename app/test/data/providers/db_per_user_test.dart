import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/database_file_name.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:drift/drift.dart' show ApplyInterceptor, QueryExecutor, QueryInterceptor;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// LOGIC-FIRST SYNC-DESIGN lát 0: DB cục bộ tách theo người dùng, người sau không thấy dữ liệu của người trước.
class _CloseSpy extends QueryInterceptor {
  _CloseSpy(this.closed);
  final List<int> closed;
  @override
  Future<void> close(QueryExecutor inner) {
    closed.add(1);
    return inner.close();
  }
}

void main() {
  group('databaseFileNameFor', () {
    test('phiên cục bộ giữ tên tệp cũ để không mất dữ liệu đang có', () {
      expect(databaseFileNameFor('local'), 'best_note.sqlite');
      expect(databaseFileNameFor(''), 'best_note.sqlite');
    });
    test('mỗi uid một tệp riêng, khác nhau theo uid', () {
      expect(databaseFileNameFor('abc123'), 'best_note_abc123.sqlite');
      expect(databaseFileNameFor('abc123'), isNot(databaseFileNameFor('xyz789')));
    });
    test('uid chứa ký tự lạ không thể thoát khỏi thư mục dữ liệu và không trùng nhau', () {
      final a = databaseFileNameFor('../../etc/passwd');
      final b = databaseFileNameFor('..__etc_passwd');
      expect(a, isNot(contains('/')));
      expect(a, isNot(contains('..')));
      expect(a, endsWith('.sqlite'));
      expect(a, isNot(b));
      expect(databaseFileNameFor('a/b'), isNot(databaseFileNameFor('a_b')));
    });
    test('hai uid khác nhau chỉ ở hoa/thường vẫn ra tên khác (hệ tệp không phân biệt hoa thường)', () {
      expect(databaseFileNameFor('AbC').toLowerCase(), isNot(databaseFileNameFor('abc').toLowerCase()));
    });
  });

  group('appDatabaseProvider theo người dùng', () {
    late List<String> opened;
    late FakeFirebaseAuthGateway gw;

    ProviderContainer make({List<int>? closed}) {
      opened = [];
      gw = FakeFirebaseAuthGateway();
      final c = ProviderContainer(overrides: [
        releaseModeProvider.overrideWithValue(true),
        firebaseReadyProvider.overrideWithValue(true),
        firebaseAuthGatewayProvider.overrideWithValue(gw),
        bootRoleOverride(debug: false),
        appDatabaseOpenerProvider.overrideWithValue((String uid) {
          opened.add(uid);
          return closed == null ? NativeDatabase.memory() : NativeDatabase.memory().interceptWith(_CloseSpy(closed));
        }),
      ]);
      addTearDown(c.dispose);
      return c;
    }

    Future<void> putMember(AppDatabase db, String id) =>
        db.into(db.memberRows).insert(MemberRowsCompanion.insert(id: id, name: 'N $id', initial: 'N', role: 0));

    test('mở DB theo uid hiện tại: chưa đăng nhập = local', () {
      final c = make();
      c.read(sessionProvider);
      c.read(appDatabaseProvider);
      expect(opened, ['local']);
    });

    test('đăng nhập tài khoản A rồi B: mỗi người một DB, B không thấy dữ liệu của A', () async {
      final c = make();
      c.read(sessionProvider);
      final authA = await c.read(emailAuthProvider)!.signUpWithEmail('a@example.com', 'secret1');
      c.read(sessionProvider.notifier).signIn();
      final dbA = c.read(appDatabaseProvider);
      await putMember(dbA, 'only-a');
      expect(opened.last, authA.id);

      await c.read(authRepositoryProvider).signOut();
      c.read(sessionProvider.notifier).signOut();
      final dbLocal = c.read(appDatabaseProvider);
      expect(identical(dbLocal, dbA), isFalse);
      expect((await dbLocal.select(dbLocal.memberRows).get()), isEmpty);

      final authB = await c.read(emailAuthProvider)!.signUpWithEmail('b@example.com', 'secret2');
      c.read(sessionProvider.notifier).signIn();
      final dbB = c.read(appDatabaseProvider);
      expect(opened.last, authB.id);
      expect(authB.id, isNot(authA.id));
      expect((await dbB.select(dbB.memberRows).get()), isEmpty);
    });

    test('DB của người trước được đóng khi đổi người dùng', () async {
      final closed = <int>[];
      final c = make(closed: closed);
      c.read(sessionProvider);
      final dbLocal = c.read(appDatabaseProvider);
      await putMember(dbLocal, 'x');
      expect(closed, isEmpty);
      await c.read(emailAuthProvider)!.signUpWithEmail('a@example.com', 'secret1');
      c.read(sessionProvider.notifier).signIn();
      c.read(appDatabaseProvider);
      await pumpEventQueue();
      expect(closed.length, 1);
    });

    test('đổi trạng thái nhưng cùng uid thì không mở lại DB', () {
      final c = make();
      c.read(sessionProvider);
      c.read(appDatabaseProvider);
      c.read(appDatabaseProvider);
      expect(opened, ['local']);
    });
  });

  test('bộ mở mặc định ở debug/test là DB trong bộ nhớ (không chạm đĩa)', () {
    final c = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(false)]);
    addTearDown(c.dispose);
    final QueryExecutor Function(String) opener = c.read(appDatabaseOpenerProvider);
    final ex = opener('anyone');
    expect(ex, isA<NativeDatabase>());
  });
}
