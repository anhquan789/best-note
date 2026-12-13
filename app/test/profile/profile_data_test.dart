import 'package:best_note/core/models/workspace_role.dart';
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
}
