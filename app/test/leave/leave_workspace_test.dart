import 'package:best_note/core/router/guards.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_workspace_admin_repository.dart';
import 'package:best_note/data/fake/fake_workspace_repository.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/workspace_admin_providers.dart';
import 'package:best_note/features/workspace/providers.dart';
import 'package:best_note/data/workspace/danger_policy.dart';
import 'package:best_note/data/repositories/workspace_admin_repository.dart';
import 'package:best_note/features/workspace/create_page.dart';
import 'package:best_note/features/workspace/join_page.dart';
import 'package:best_note/features/workspace_admin/ws_delete_page.dart';
import 'package:best_note/features/workspace_admin/ws_leave_page.dart';
import 'package:best_note/features/workspace_admin/ws_settings_page.dart';
import 'package:best_note/features/workspace_admin/ws_transfer_confirm_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/leave_harness.dart';
import '../support/test_fonts.dart';

/// Q343: tạo, tham gia, đổi thông tin, xóa, rời, chuyển quyền không gian: rời màn giữa lúc ghi.
class _Admin extends FakeWorkspaceAdminRepository {
  _Admin(this.gate);
  final Gate gate;
  static WorkspaceAdminException _error() => const WorkspaceAdminException(WorkspaceAdminError.forbidden);

  @override
  Future<void> updateInfo(String id, {required String name, required int colorIndex}) async {
    await gate.pass(_error);
    return super.updateInfo(id, name: name, colorIndex: colorIndex);
  }

  @override
  Future<void> transferOwnership(String id, String toMemberId) async {
    await gate.pass(_error);
    return super.transferOwnership(id, toMemberId);
  }

  @override
  Future<void> leave(String id, {required bool wipeLocal}) async {
    await gate.pass(_error);
    return super.leave(id, wipeLocal: wipeLocal);
  }

  @override
  Future<DeletionPlan> scheduleDelete(String id, {required String typedName}) async {
    await gate.pass(_error);
    return super.scheduleDelete(id, typedName: typedName);
  }
}

class _Create extends FakeWorkspaceRepository {
  _Create(this.gate);
  final Gate gate;
  static WorkspaceException _error() => const WorkspaceException('hỏng');

  @override
  Future<void> createWorkspace({required String name, required int colorIndex, required String icon}) async {
    await gate.pass(_error);
  }

  @override
  Future<void> acceptInvite(String token) => gate.pass(_error);
}

class _Editor extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.editor;
}

Future<void> _hold(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  final g = await tester.startGesture(tester.getCenter(f));
  await tester.pump();
  await tester.pump(const Duration(seconds: 4));
  await g.up();
  await wait(tester);
}

void main() {
  setUpAll(loadTestFonts);

  final cases = <({String name, Widget page, bool Function(String) isEditor, Override Function(Gate) repo, Future<void> Function(WidgetTester) act})>[
    (
      name: 'tạo không gian',
      page: const CreatePage(),
      isEditor: (_) => false,
      repo: (g) => workspaceRepositoryProvider.overrideWithValue(_Create(g)),
      act: (t) async {
        await t.enterText(find.byType(TextField).first, 'Đội mới');
        await t.pump();
        await press(t, find.text(vi.wsfCreateTitle).last);
      },
    ),
    (
      name: 'tham gia bằng lời mời',
      page: const JoinPage(token: 'ok'),
      isEditor: (_) => false,
      repo: (g) => workspaceRepositoryProvider.overrideWithValue(_Create(g)),
      act: (t) async {
        ProviderScope.containerOf(t.element(find.byType(JoinPage))).read(sessionProvider.notifier).signIn();
        await wait(t);
        final slider = find.byType(SlideToJoin);
        await t.ensureVisible(slider);
        await t.pump();
        await t.dragFrom(t.getTopLeft(slider) + Offset(20, t.getSize(slider).height / 2), const Offset(380, 0));
        await wait(t);
      },
    ),
    (
      name: 'đổi thông tin không gian',
      page: const WsSettingsPage(),
      isEditor: (_) => false,
      repo: (g) => workspaceAdminRepositoryProvider.overrideWithValue(_Admin(g)),
      act: (t) async {
        await t.enterText(find.byType(TextField).first, 'Tên mới');
        await t.pump();
        await press(t, find.text(vi.wsAdminSave));
      },
    ),
    (
      name: 'xóa không gian',
      page: const WsDeletePage(),
      isEditor: (_) => false,
      repo: (g) => workspaceAdminRepositoryProvider.overrideWithValue(_Admin(g)),
      act: (t) async {
        final name = t.widget<TextField>(find.byKey(const Key('delete-name-field'))).decoration!.hintText!;
        await t.enterText(find.byKey(const Key('delete-name-field')), name);
        await t.pump();
        await _hold(t, 'delete-confirm');
      },
    ),
    (
      name: 'rời không gian',
      page: const WsLeavePage(),
      isEditor: (_) => true,
      repo: (g) => workspaceAdminRepositoryProvider.overrideWithValue(_Admin(g)),
      act: (t) async {
        await press(t, find.byKey(const Key('leave-understand-switch')));
        await press(t, find.byKey(const Key('leave-confirm')));
      },
    ),
    (
      name: 'chuyển quyền',
      page: const WsTransferConfirmPage(toId: 'u2'),
      isEditor: (_) => false,
      repo: (g) => workspaceAdminRepositoryProvider.overrideWithValue(_Admin(g)),
      act: (t) async => _hold(t, 'transfer-hold'),
    ),
  ];

  for (final c in cases) {
    Future<(Gate, GoRouter)> start(WidgetTester tester) async {
      final gate = Gate();
      final editor = c.isEditor('');
      final router = await openPage(tester, (_) => c.page, [
        c.repo(gate),
        membersRepositoryProvider.overrideWithValue(FakeMembersRepository()),
        if (editor) currentRoleProvider.overrideWith(_Editor.new),
        if (editor) meIdProvider.overrideWithValue('u3'),
      ], !editor);
      await wait(tester);
      await c.act(tester);
      await leave(tester, router);
      return (gate, router);
    }

    for (final fail in [false, true]) {
      testWidgets('${c.name}: rời trang rồi mới ${fail ? 'hỏng thì báo' : 'xong'}', (tester) async {
        final (gate, _) = await start(tester);
        await release(tester, gate, fail: fail);
        if (fail) expect(find.byType(SnackBar), findsOneWidget);
        if (!fail) expect(gate.done, 1);
        expect(find.text('HOME'), findsOneWidget, reason: 'xong muộn không kéo người dùng đi nơi khác');
      });
    }

    testWidgets('${c.name}: mở lại màn, lần ghi cũ mới xong thì không lỗi và không bị kéo đi', (tester) async {
      final (gate, router) = await start(tester);
      await reopen(tester, router);
      await release(tester, gate);
      expect(find.byType(c.page.runtimeType), findsOneWidget);
    });
  }
}
