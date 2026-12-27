import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_members_repository.dart';
import 'package:best_note/data/fake/fake_plan_gateway.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/plan_providers.dart';
import 'package:best_note/data/providers/report_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/plans/plans.dart';
import 'package:best_note/data/repositories/plan_gateway.dart';
import 'package:best_note/data/security/abuse_report.dart';
import 'package:best_note/data/repositories/members_repository.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/note_merge.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/features/auth/profile_page.dart';
import 'package:best_note/features/plans/plan_upgrade_page.dart';
import 'package:best_note/features/settings/report_page.dart';
import 'package:best_note/features/sync/sync_conflict_page.dart';
import 'package:best_note/features/sync/sync_rejected_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/leave_harness.dart';
import '../support/test_fonts.dart';

/// Q343: hồ sơ, gói, báo cáo, xung đột và thay đổi bị từ chối: rời màn giữa lúc ghi.
class _Members extends FakeMembersRepository {
  _Members(this.gate);
  final Gate gate;
  @override
  Future<void> setDisplayName(String id, String name) async {
    await gate.pass(() => const MemberException('hỏng'));
    return super.setDisplayName(id, name);
  }
}

class _Plan extends FakePlanGateway {
  _Plan(this.gate);
  final Gate gate;
  @override
  Future<PlanSnapshot> change(PlanId to) async {
    await gate.pass(() => const PlanException(PlanError.failed));
    return super.change(to);
  }
}

NoteConflict _conflict() {
  DocBlock b(String text) => DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: text);
  final mine = NoteDocument(id: 'n1', title: 'Họp', revision: 3, blocks: [b('của tôi')]);
  final theirs = NoteDocument(id: 'n1', title: 'Họp', revision: 2, blocks: [b('của đồng đội')]);
  final op = OutboxOp(opId: 'op1', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: DateTime.utc(2026, 11, 20), status: OutboxStatus.conflict, remote: '{}');
  return NoteConflict(op, mergeDocuments(mine, theirs));
}

const _rejected = RejectedChange(opId: 'op1', title: 'Menu', reason: '', lines: ['a'], canKeepAsNote: true);

void main() {
  setUpAll(loadTestFonts);

  final cases = <({String name, Widget page, List<Override> Function(Gate) overrides, Future<void> Function(WidgetTester) act})>[
    (
      name: 'đổi tên hồ sơ',
      page: const ProfilePage(),
      overrides: (g) => [membersRepositoryProvider.overrideWithValue(_Members(g))],
      act: (t) async {
        await t.enterText(find.descendant(of: find.byKey(const Key('profile-name')), matching: find.byType(TextField), matchRoot: true), 'Tên mới');
        await t.pump();
        await press(t, find.byKey(const Key('profile-save')));
      },
    ),
    (
      name: 'nâng gói',
      page: const PlanUpgradePage(),
      overrides: (g) => [planGatewayProvider.overrideWithValue(_Plan(g))],
      act: (t) async => press(t, find.byKey(const Key('choose-team'))),
    ),
    (
      name: 'gửi báo cáo',
      page: const ReportPage(kind: ReportKind.note, contentId: 'n2', workspaceId: 'w1'),
      overrides: (g) => [
            reportSenderProvider.overrideWithValue((r) async {
              await g.pass(() => const ReportActionException(ReportError.failed));
              return 'HT-1';
            }),
          ],
      act: (t) async {
        await press(t, find.byKey(const Key('report-reason-spam')));
        await press(t, find.byKey(const Key('report-send')));
      },
    ),
    (
      name: 'lưu bản gộp',
      page: const SyncConflictPage(opId: 'op1'),
      overrides: (g) => [
            noteConflictProvider('op1').overrideWith((ref) async => _conflict()),
            resolveConflictProvider.overrideWithValue((id, choices, title) => g.pass()),
          ],
      act: (t) async => press(t, find.text(vi.syncSaveMerge)),
    ),
    (
      name: 'giữ bản bị từ chối',
      page: const SyncRejectedPage(opId: 'op1'),
      overrides: (g) => [
            rejectedChangeProvider('op1').overrideWith((ref) async => _rejected),
            rejectedActionsProvider.overrideWithValue(RejectedActions(
              keepAsNewNote: (id) async {
                await g.pass();
                return 'new-1';
              },
              discard: (id) async {},
              copy: (id) async {},
            )),
          ],
      act: (t) async => press(t, find.text(vi.syncKeepMine)),
    ),
  ];

  for (final c in cases) {
    Future<(Gate, GoRouter)> start(WidgetTester tester) async {
      final gate = Gate();
      final router = await openPage(tester, (_) => c.page, c.overrides(gate));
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

  testWidgets('hồ sơ: mở lại, gõ tên khác, lần lưu cũ mới xong thì chữ mới còn', (tester) async {
    final c = cases.first;
    final gate = Gate();
    final router = await openPage(tester, (_) => c.page, c.overrides(gate));
    await wait(tester);
    await c.act(tester);
    await leave(tester, router);
    await reopen(tester, router);
    final field = find.descendant(of: find.byKey(const Key('profile-name')), matching: find.byType(TextField), matchRoot: true);
    await tester.enterText(field, 'Đang gõ dở');
    await tester.pump();
    await release(tester, gate);
    expect(tester.widget<TextField>(field).controller!.text, 'Đang gõ dở');
  });
}
