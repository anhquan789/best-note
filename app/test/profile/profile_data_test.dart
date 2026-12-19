import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/profile/profile_name.dart';
import 'package:best_note/data/repositories/members_repository.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q138: kiểm tên hiển thị và ghi tên qua repository thành viên (tầng dữ liệu của Hồ sơ).
void main() {
  group('validateProfileName', () {
    test('rỗng hoặc chỉ khoảng trắng: empty', () {
      expect(validateProfileName(''), ProfileNameError.empty);
      expect(validateProfileName('   '), ProfileNameError.empty);
    });
    test('quá 40 ký tự (đếm ký tự hiển thị, sau khi cắt khoảng trắng): tooLong; đúng 40 thì hợp lệ', () {
      expect(validateProfileName('a' * 40), isNull);
      expect(validateProfileName('a' * 41), ProfileNameError.tooLong);
      expect(validateProfileName('  ${'a' * 40}  '), isNull);
      expect(validateProfileName('田' * 40), isNull);
      expect(validateProfileName('👩‍👩‍👧' * 14), isNull, reason: 'mỗi emoji ghép là một ký tự hiển thị');
    });
    test('tên bình thường hợp lệ', () => expect(validateProfileName('Quân Phạm'), isNull));
  });

  group('profileInitial', () {
    test('chữ cái đầu viết hoa; tên rỗng là "?"', () {
      expect(profileInitial('quân'), 'Q');
      expect(profileInitial('  田中'), '田');
      expect(profileInitial(''), '?');
      expect(profileInitial('   '), '?');
    });
  });

  group('FakeMembersRepository.setDisplayName', () {
    test('đổi tên và chữ cái đầu của đúng người, người khác không đổi', () async {
      final repo = FakeMembersRepository();
      await repo.setDisplayName('u1', 'Quân Mới');
      final all = await repo.load();
      final me = all.firstWhere((m) => m.id == 'u1');
      expect((me.name, me.initial), ('Quân Mới', 'Q'));
      expect(all.firstWhere((m) => m.id == 'u2').name, 'Linh Trần');
      expect(me.role, WorkspaceRole.owner);
    });
    test('không có người đó: ném MemberException', () async {
      await expectLater(FakeMembersRepository().setDisplayName('khong-co', 'X'), throwsA(isA<MemberException>()));
    });
  });

  test('Member.copyWith đổi được tên và chữ cái đầu', () {
    const m = Member(id: 'u', name: 'A', initial: 'A', colorIndex: 1, role: WorkspaceRole.editor);
    final n = m.copyWith(name: 'Bình', initial: 'B');
    expect((n.name, n.initial, n.colorIndex, n.role), ('Bình', 'B', 1, WorkspaceRole.editor));
  });

  group('MembersNotifier.renameMe', () {
    Future<ProviderContainer> boot(MembersRepository repo) async {
      final c = ProviderContainer(overrides: [membersRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      await c.read(membersProvider.future);
      return c;
    }

    String nameOf(ProviderContainer c) => c.read(membersProvider).requireValue.firstWhere((m) => m.id == FakeMembersRepository.meId).name;

    test('ghi thành công: danh sách đổi tên và chữ cái đầu, tên được cắt khoảng trắng', () async {
      final c = await boot(FakeMembersRepository());
      await c.read(membersProvider.notifier).renameMe('  Hà Lê  ');
      final me = c.read(membersProvider).requireValue.firstWhere((m) => m.id == FakeMembersRepository.meId);
      expect((me.name, me.initial), ('Hà Lê', 'H'));
    });
    test('tên không hợp lệ: ném ArgumentError và không đổi gì', () async {
      final c = await boot(FakeMembersRepository());
      await expectLater(c.read(membersProvider.notifier).renameMe('   '), throwsArgumentError);
      expect(nameOf(c), 'Quân Phạm');
    });
    test('kho ném MemberException: hoàn lại tên cũ và ném lại', () async {
      final c = await boot(_Failing(const MemberException('lỗi kho')));
      await expectLater(c.read(membersProvider.notifier).renameMe('Tên mới'), throwsA(isA<MemberException>()));
      expect(nameOf(c), 'Quân Phạm');
    });
    test('kho lỗi lạ (mạng): hoàn lại tên cũ và ném MemberException chung', () async {
      final c = await boot(_Failing(Exception('mạng')));
      await expectLater(c.read(membersProvider.notifier).renameMe('Tên mới'), throwsA(isA<MemberException>()));
      expect(nameOf(c), 'Quân Phạm');
    });
    test('thành viên của mình không còn trong danh sách: ném MemberException', () async {
      final c = await boot(_NoMe());
      await expectLater(c.read(membersProvider.notifier).renameMe('Tên mới'), throwsA(isA<MemberException>()));
    });
  });
}

class _Failing extends FakeMembersRepository {
  _Failing(this.error);
  final Object error;
  @override
  Future<void> setDisplayName(String id, String name) async => throw error;
}

class _NoMe extends FakeMembersRepository {
  @override
  Future<List<Member>> load() async => [for (final m in await super.load()) if (m.id != FakeMembersRepository.meId) m];
}
