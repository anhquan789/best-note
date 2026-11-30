import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/repositories/members_repository.dart';
import 'package:best_note/features/members/members_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

/// Repository luôn từ chối ghi, để thử hoàn lại. [during] chạy giữa lúc chờ (giả lập thay đổi xen vào).
class _Failing extends FakeMembersRepository {
  _Failing([this.during]);
  final void Function()? during;
  @override
  Future<void> setRole(String id, {required WorkspaceRole expected, required WorkspaceRole to}) async {
    during?.call();
    throw Exception('mạng');
  }
}

Future<ProviderContainer> pump(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, FakeMembersScenario s = FakeMembersScenario.normal, bool offline = false, double scale = 1, MembersRepository? repo}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [
    membersRepositoryProvider.overrideWithValue(repo ?? FakeMembersRepository(s)),
    currentRoleProvider.overrideWith(() => _Role(role)),
    offlineProvider.overrideWith(() => _Offline(offline)),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
      home: const MembersPage(),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  return c;
}

Finder sem(Pattern l) => find.byWidgetPredicate((w) => w is Semantics && w.properties.label != null && (l is RegExp ? l.hasMatch(w.properties.label!) : w.properties.label == l));

void main() {
  setUpAll(loadTestFonts);

  group('canAssign', () {
    test('chủ sở hữu gán được mọi vai trò trừ chủ; không đổi được chủ', () {
      expect(canAssign(WorkspaceRole.owner, WorkspaceRole.editor, WorkspaceRole.admin), isTrue);
      expect(canAssign(WorkspaceRole.owner, WorkspaceRole.editor, WorkspaceRole.owner), isFalse);
      expect(canAssign(WorkspaceRole.owner, WorkspaceRole.owner, WorkspaceRole.editor), isFalse);
    });
    test('quản trị viên không cấp/đổi quản trị viên', () {
      expect(canAssign(WorkspaceRole.admin, WorkspaceRole.editor, WorkspaceRole.viewer), isTrue);
      expect(canAssign(WorkspaceRole.admin, WorkspaceRole.editor, WorkspaceRole.admin), isFalse);
      expect(canAssign(WorkspaceRole.admin, WorkspaceRole.admin, WorkspaceRole.editor), isFalse);
    });
    test('editor trở xuống không đổi được ai', () {
      for (final a in [WorkspaceRole.editor, WorkspaceRole.commenter, WorkspaceRole.viewer]) {
        expect(canAssign(a, WorkspaceRole.viewer, WorkspaceRole.editor), isFalse);
      }
    });
  });

  testWidgets('hiển thị 6 thành viên, lời mời chờ và nút Mời cho chủ sở hữu', (tester) async {
    await pump(tester);
    expect(find.text('THÀNH VIÊN · 6'), findsOneWidget);
    expect(find.text('Linh Trần'), findsOneWidget);
    expect(find.text('Bạn'), findsOneWidget);
    expect(find.text('hung.vo@example.com'), findsOneWidget);
    expect(find.text('Mời'), findsOneWidget);
  });

  testWidgets('người xem: không thấy lời mời chờ, nút Mời, nút đổi vai trò', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.text('hung.vo@example.com'), findsNothing);
    expect(find.text('Mời'), findsNothing);
    expect(sem(RegExp('^Đổi vai trò của')), findsNothing);
  });

  testWidgets('lọc theo vai trò và tìm không dấu', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Quản trị viên · 1'));
    await tester.pump();
    expect(find.text('THÀNH VIÊN · 1'), findsOneWidget);
    expect(find.text('Minh Nguyễn'), findsNothing);
    await tester.tap(find.text('Tất cả · 6'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'tran');
    await tester.pump();
    expect(find.text('THÀNH VIÊN · 1'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump();
    expect(find.text('Không tìm thấy ai'), findsOneWidget);
  });

  testWidgets('đổi vai trò qua sheet, rồi Hoàn tác', (tester) async {
    final c = await pump(tester);
    await tester.tap(sem('Đổi vai trò của Minh Nguyễn'));
    await tester.pumpAndSettle();
    expect(find.text('Vai trò của Minh Nguyễn'), findsOneWidget);
    await tester.tap(find.text('Người chỉnh sửa').last);
    await tester.pump();
    await tester.tap(find.text('Lưu vai trò'));
    await tester.pumpAndSettle();
    expect(c.read(membersProvider).requireValue.firstWhere((m) => m.id == 'u4').role, WorkspaceRole.editor);
    expect(find.text('Đã đổi Minh Nguyễn thành Người chỉnh sửa'), findsOneWidget);
    await tester.tap(find.text('Hoàn tác'));
    await tester.pumpAndSettle();
    expect(c.read(membersProvider).requireValue.firstWhere((m) => m.id == 'u4').role, WorkspaceRole.commenter);
  });

  testWidgets('ngoại tuyến: không mở sheet, báo cần mạng', (tester) async {
    await pump(tester, offline: true);
    await tester.tap(sem('Đổi vai trò của Minh Nguyễn'));
    await tester.pumpAndSettle();
    expect(find.text('Cần có mạng để thực hiện thao tác này'), findsOneWidget);
    expect(find.text('Vai trò của Minh Nguyễn'), findsNothing);
  });

  testWidgets('repository lỗi: hoàn lại vai trò cũ và báo lỗi', (tester) async {
    final c = await pump(tester, repo: _Failing());
    await expectLater(c.read(membersProvider.notifier).setRole('u4', WorkspaceRole.viewer), throwsA(isA<MemberException>()));
    expect(c.read(membersProvider).requireValue.firstWhere((m) => m.id == 'u4').role, WorkspaceRole.commenter);
  });

  test('notifier chặn đổi chính mình và đổi chủ sở hữu', () async {
    final c = ProviderContainer(overrides: [membersRepositoryProvider.overrideWithValue(FakeMembersRepository()), currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.owner))]);
    addTearDown(c.dispose);
    await c.read(membersProvider.future);
    await expectLater(c.read(membersProvider.notifier).setRole('u1', WorkspaceRole.editor), throwsA(isA<MemberException>()));
    await expectLater(c.read(membersProvider.notifier).setRole('u9', WorkspaceRole.editor), throwsA(isA<MemberException>()));
  });

  group('xung đột và hoàn lại an toàn', () {
    Future<(ProviderContainer, FakeMembersRepository)> setup(WorkspaceRole role, {FakeMembersRepository? repo}) async {
      final r = repo ?? FakeMembersRepository();
      final c = ProviderContainer(overrides: [membersRepositoryProvider.overrideWithValue(r), currentRoleProvider.overrideWith(() => _Role(role))]);
      addTearDown(c.dispose);
      await c.read(membersProvider.future);
      return (c, r);
    }

    WorkspaceRole roleOf(ProviderContainer c, String id) => c.read(membersProvider).requireValue.firstWhere((m) => m.id == id).role;

    test('vai trò đã bị đổi ở nơi khác: ném conflict, danh sách về bản mới', () async {
      final (c, r) = await setup(WorkspaceRole.admin);
      r.changeElsewhere('u3', WorkspaceRole.viewer); // người khác hạ u3 trong lúc màn này còn hiện editor
      final err = await c.read(membersProvider.notifier).setRole('u3', WorkspaceRole.commenter).then<Object?>((_) => null, onError: (Object e) => e);
      expect(err, isA<MemberException>().having((e) => e.isConflict, 'isConflict', isTrue).having((e) => e.message, 'message', 'Vai trò của 田中 優子 vừa được đổi thành Người xem'));
      expect(roleOf(c, 'u3'), WorkspaceRole.viewer);
    });

    test('Hoàn tác không đè vai trò mới hơn do người khác đặt', () async {
      final (c, r) = await setup(WorkspaceRole.owner);
      final old = await c.read(membersProvider.notifier).setRole('u4', WorkspaceRole.editor);
      expect(old, WorkspaceRole.commenter);
      r.changeElsewhere('u4', WorkspaceRole.admin); // người khác nâng u4 lên quản trị viên
      await expectLater(c.read(membersProvider.notifier).setRole('u4', old, expected: WorkspaceRole.editor), throwsA(isA<MemberException>().having((e) => e.isConflict, 'isConflict', isTrue)));
      expect(roleOf(c, 'u4'), WorkspaceRole.admin);
    });

    test('lỗi mạng khi có thay đổi xen vào: không hoàn lại đè bản mới hơn', () async {
      late ProviderContainer c;
      final repo = _Failing(() => c.read(membersProvider.notifier).debugApplyRemote('u4', WorkspaceRole.admin));
      final (cc, _) = await setup(WorkspaceRole.owner, repo: repo);
      c = cc;
      await expectLater(c.read(membersProvider.notifier).setRole('u4', WorkspaceRole.viewer), throwsA(isA<MemberException>()));
      expect(roleOf(c, 'u4'), WorkspaceRole.admin, reason: 'đồng bộ đã đưa về bản mới trong lúc chờ, hoàn lại phải giữ nguyên');
    });

    test('lỗi mạng bình thường: hoàn lại đúng vai trò cũ', () async {
      final (c, _) = await setup(WorkspaceRole.owner, repo: _Failing());
      await expectLater(c.read(membersProvider.notifier).setRole('u4', WorkspaceRole.viewer), throwsA(isA<MemberException>()));
      expect(roleOf(c, 'u4'), WorkspaceRole.commenter);
    });
  });

  group('quyền xem thông tin', () {
    for (final role in [WorkspaceRole.editor, WorkspaceRole.commenter, WorkspaceRole.viewer]) {
      test('${role.name}: lời mời chờ rỗng và thành viên không có email ở tầng dữ liệu', () async {
        final c = ProviderContainer(overrides: [membersRepositoryProvider.overrideWithValue(FakeMembersRepository()), currentRoleProvider.overrideWith(() => _Role(role))]);
        addTearDown(c.dispose);
        expect(await c.read(pendingInvitesProvider.future), isEmpty);
        expect((await c.read(membersProvider.future)).every((m) => m.email == null), isTrue);
      });
    }
    for (final role in [WorkspaceRole.owner, WorkspaceRole.admin]) {
      test('${role.name}: thấy lời mời chờ và email', () async {
        final c = ProviderContainer(overrides: [membersRepositoryProvider.overrideWithValue(FakeMembersRepository()), currentRoleProvider.overrideWith(() => _Role(role))]);
        addTearDown(c.dispose);
        expect(await c.read(pendingInvitesProvider.future), hasLength(2));
        expect((await c.read(membersProvider.future)).every((m) => m.email != null), isTrue);
      });
    }
  });

  testWidgets('người xem: không thấy email và không tìm được theo email', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.text('linh@example.com'), findsNothing);
    expect(find.text('Tìm tên'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'linh@example');
    await tester.pump();
    expect(find.text('Không tìm thấy ai'), findsOneWidget);
  });

  testWidgets('quản trị viên thấy email và tìm được theo email', (tester) async {
    await pump(tester, role: WorkspaceRole.admin);
    expect(find.text('linh@example.com'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'linh@example');
    await tester.pump();
    expect(find.text('THÀNH VIÊN · 1'), findsOneWidget);
  });

  testWidgets('chỉ mình bạn: trạng thái trống có nút Mời', (tester) async {
    await pump(tester, s: FakeMembersScenario.empty);
    expect(find.text('Mới có mình bạn'), findsOneWidget);
  });

  testWidgets('lỗi tải: có nút Thử lại; đang tải: khung xương', (tester) async {
    await pump(tester, s: FakeMembersScenario.error);
    expect(find.text('Thử lại'), findsOneWidget);
    await pump(tester, s: FakeMembersScenario.loading);
    expect(sem('Đang tải thành viên'), findsOneWidget);
  });

  testWidgets('chữ 200% không tràn', (tester) async {
    await pump(tester, scale: 2);
    expect(tester.takeException(), isNull);
  });
}
