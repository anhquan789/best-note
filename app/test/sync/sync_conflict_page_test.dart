import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/conflict_resolver.dart';
import 'package:best_note/data/sync/note_merge.dart';
import 'package:best_note/features/sync/sync_conflict_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

DocBlock b(String id, String text) => DocBlock(id: id, kind: DocBlockKind.paragraph, text: text);

NoteConflict sample({String mineTitle = 'Họp kế hoạch quý 4', String theirsTitle = 'Họp kế hoạch quý 4'}) {
  final mine = NoteDocument(id: 'n1', title: mineTitle, revision: 3, blocks: [b('a', 'Mục tiêu: ra bản beta trước 10/12.'), b('s', 'Phạm vi: lịch, ghi chú.'), b('c', 'Chốt phạm vi 1.0 (của tôi)'), b('m', 'Việc: gửi báo giá')]);
  final theirs = NoteDocument(id: 'n1', title: theirsTitle, revision: 2, blocks: [b('a', 'Mục tiêu: ra bản beta cho 5 khách trước 15/12.'), b('s', 'Phạm vi: lịch, ghi chú.'), b('c', 'Chốt phạm vi 1.0 (của đồng đội)')]);
  final op = OutboxOp(opId: 'op1', entity: 'note', entityId: 'n1', kind: OutboxKind.update, payload: '{}', baseRevision: 1, createdAt: DateTime.utc(2026, 11, 20), status: OutboxStatus.conflict, remote: '{}');
  return NoteConflict(op, mergeDocuments(mine, theirs));
}

class Calls {
  final resolved = <(String, Map<String, MergeChoice>, MergeChoice)>[];
  Object? failWith;
}

Future<Calls> pump(
  WidgetTester tester, {
  NoteConflict? conflict,
  bool loading = false,
  WorkspaceRole role = WorkspaceRole.editor,
  bool dark = false,
  double scale = 1,
  bool openFromHome = false,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final calls = Calls();
  final c = conflict ?? sample();
  final container = ProviderContainer(overrides: [
    noteConflictProvider('op1').overrideWith((ref) => loading ? Completer<NoteConflict?>().future : Future.value(conflict ?? c)),
    resolveConflictProvider.overrideWithValue((opId, choices, title) async {
      if (calls.failWith != null) throw calls.failWith!;
      calls.resolved.add((opId, choices, title));
    }),
    currentRoleProvider.overrideWith(() => _Role(role)),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    key: UniqueKey(),
    container: container,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: openFromHome
          ? Builder(builder: (ctx) => Scaffold(body: Center(child: TextButton(onPressed: () => Navigator.of(ctx).push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: SyncConflictPage(opId: 'op1')))), child: const Text('mở')))))
          : const Scaffold(body: SyncConflictPage(opId: 'op1')),
    ),
  ));
  if (openFromHome) {
    await tester.tap(find.text('mở'));
    await tester.pumpAndSettle();
  }
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return calls;
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  group('bố cục và nội dung', () {
    testWidgets('mặc định: tab "Bản gộp", thông báo nêu số chỗ trùng, hai chỗ trùng có chọn "Giữ cả hai" sẵn', (tester) async {
      await pump(tester);
      expect(find.text('Gộp thay đổi'), findsOneWidget);
      expect(find.textContaining('chỉ cần chọn cách gộp ở 2 chỗ trùng'), findsOneWidget);
      expect(find.textContaining('Họp kế hoạch quý 4'), findsWidgets);
      expect(find.byKey(const ValueKey('cf-pick-a-both')), findsOneWidget);
      expect(find.byKey(const ValueKey('cf-pick-c-both')), findsOneWidget);
      expect(find.text('Trùng chỗ'), findsNWidgets(2));
      expect(find.text('Tự gộp'), findsWidgets);
    });

    testWidgets('giữ cả hai: cả hai bản của chỗ trùng đều hiện trong bản gộp; bộ đếm báo không mất chữ nào', (tester) async {
      await pump(tester);
      expect(find.text('Mục tiêu: ra bản beta trước 10/12.'), findsOneWidget);
      expect(find.text('Mục tiêu: ra bản beta cho 5 khách trước 15/12.'), findsOneWidget);
      expect(find.textContaining('không mất chữ nào'), findsOneWidget);
      expect(find.textContaining('5/5'), findsOneWidget, reason: '2 chỗ trùng × 2 bản + 1 khối tự gộp');
    });

    testWidgets('chọn "Của bạn" ở một chỗ: chỉ còn bản của bạn ở chỗ đó, bộ đếm giảm và đổi lời', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('cf-pick-a-mine')));
      await tester.pump();
      expect(find.text('Mục tiêu: ra bản beta trước 10/12.'), findsOneWidget);
      expect(find.text('Mục tiêu: ra bản beta cho 5 khách trước 15/12.'), findsNothing);
      expect(find.textContaining('4/5'), findsOneWidget);
      expect(find.textContaining('không mất chữ nào'), findsNothing);
      expect(find.textContaining('chỉnh sửa trong bản gộp'), findsOneWidget);
    });

    testWidgets('chọn "Của đồng đội" rồi đổi lại "Giữ cả hai": trở về như ban đầu', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('cf-pick-c-theirs')));
      await tester.pump();
      expect(find.text('Chốt phạm vi 1.0 (của tôi)'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('cf-pick-c-both')));
      await tester.pump();
      expect(find.text('Chốt phạm vi 1.0 (của tôi)'), findsOneWidget);
      expect(find.textContaining('5/5'), findsOneWidget);
    });

    testWidgets('chuyển tab xem nguyên bản của bạn và của đồng đội', (tester) async {
      await pump(tester);
      await tester.tap(find.byKey(const ValueKey('cf-tab-mine')));
      await tester.pump();
      expect(find.text('Việc: gửi báo giá'), findsOneWidget);
      expect(find.text('Mục tiêu: ra bản beta cho 5 khách trước 15/12.'), findsNothing);
      await tester.tap(find.byKey(const ValueKey('cf-tab-theirs')));
      await tester.pump();
      expect(find.text('Việc: gửi báo giá'), findsNothing);
      expect(find.text('Mục tiêu: ra bản beta cho 5 khách trước 15/12.'), findsOneWidget);
    });

    testWidgets('tiêu đề khác nhau cũng là một chỗ trùng có chọn riêng', (tester) async {
      await pump(tester, conflict: sample(mineTitle: 'Tiêu đề của tôi', theirsTitle: 'Tiêu đề của họ'));
      expect(find.textContaining('ở 3 chỗ trùng'), findsOneWidget);
      expect(find.byKey(const ValueKey('cf-pick-title-both')), findsOneWidget);
      await tester.tap(find.byKey(const ValueKey('cf-pick-title-theirs')));
      await tester.pump();
      expect(find.text('Tiêu đề của họ'), findsWidgets);
    });
  });

  group('lưu và để sau', () {
    testWidgets('"Lưu bản gộp" gửi đúng lựa chọn rồi hiện màn hoàn tất', (tester) async {
      final calls = await pump(tester);
      await tester.tap(find.byKey(const ValueKey('cf-pick-a-mine')));
      await tester.tap(find.byKey(const ValueKey('cf-pick-c-theirs')));
      await tester.pump();
      await tester.tap(find.text('Lưu bản gộp'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(calls.resolved, hasLength(1));
      final (opId, choices, title) = calls.resolved.single;
      expect(opId, 'op1');
      expect(choices, {'a': MergeChoice.mine, 'c': MergeChoice.theirs});
      expect(title, MergeChoice.both);
      expect(find.text('Đã gộp xong'), findsOneWidget);
      expect(find.textContaining('sẽ được gửi lên máy chủ'), findsOneWidget);
      expect(find.text('Xong'), findsOneWidget);
    });

    testWidgets('lưu lỗi: hiện thông báo, ở lại màn gộp với lựa chọn nguyên vẹn, có thể thử lại', (tester) async {
      final calls = await pump(tester);
      calls.failWith = StateError('Xung đột này không còn cần xử lý.');
      await tester.tap(find.byKey(const ValueKey('cf-pick-a-theirs')));
      await tester.pump();
      await tester.tap(find.text('Lưu bản gộp'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Chưa lưu được bản gộp. Thử lại nhé.'), findsOneWidget);
      expect(find.text('Đã gộp xong'), findsNothing);
      expect(find.textContaining('4/5'), findsOneWidget);
      calls.failWith = null;
      await tester.tap(find.text('Lưu bản gộp'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Đã gộp xong'), findsOneWidget);
    });

    testWidgets('bấm đúp "Lưu bản gộp" chỉ lưu một lần', (tester) async {
      final calls = await pump(tester);
      await tester.tap(find.text('Lưu bản gộp'));
      await tester.tap(find.text('Lưu bản gộp'), warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(calls.resolved, hasLength(1));
    });

    testWidgets('"Để sau" quay lại và không lưu gì', (tester) async {
      final calls = await pump(tester, openFromHome: true);
      await tester.tap(find.text('Để sau'));
      await tester.pumpAndSettle();
      expect(find.text('mở'), findsOneWidget);
      expect(calls.resolved, isEmpty);
    });

    testWidgets('người xem/bình luận không lưu được: nút "Lưu bản gộp" bị khóa', (tester) async {
      for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
        final calls = await pump(tester, role: role);
        await tester.tap(find.text('Lưu bản gộp'), warnIfMissed: false);
        await tester.pump();
        expect(calls.resolved, isEmpty, reason: role.name);
      }
    });
  });

  group('trạng thái khác', () {
    testWidgets('đang tải: khung chờ, chưa có nút lưu', (tester) async {
      await pump(tester, loading: true);
      expect(find.byKey(const ValueKey('cf-loading')), findsOneWidget);
      expect(find.text('Lưu bản gộp'), findsNothing);
    });

    testWidgets('xung đột không còn (đã xử lý ở nơi khác): thông báo và nút quay lại', (tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final container = ProviderContainer(overrides: [noteConflictProvider('op1').overrideWith((ref) async => null)]);
      addTearDown(container.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(container: container, child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: SyncConflictPage(opId: 'op1')))));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Xung đột này đã được xử lý'), findsOneWidget);
      expect(find.text('Lưu bản gộp'), findsNothing);
    });
  });

  group('trợ năng', () {
    testWidgets('nút chọn và nút dưới cùng cao tối thiểu 44dp', (tester) async {
      await pump(tester);
      for (final k in ['cf-pick-a-both', 'cf-pick-a-mine', 'cf-pick-a-theirs', 'cf-tab-mine']) {
        expect(tester.getSize(find.byKey(ValueKey(k))).height, greaterThanOrEqualTo(44), reason: k);
      }
      expect(tester.getSize(find.ancestor(of: find.text('Lưu bản gộp'), matching: find.byType(Container)).first).height, greaterThanOrEqualTo(44));
    });

    testWidgets('200% cỡ chữ không tràn (bản gộp, tab của bạn, màn hoàn tất)', (tester) async {
      await pump(tester, scale: 2, conflict: sample(mineTitle: 'Rất dài ' * 10, theirsTitle: 'Khác ' * 10));
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('cf-tab-mine')));
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.tap(find.byKey(const ValueKey('cf-tab-merge')));
      await tester.pump();
      await tester.tap(find.text('Lưu bản gộp'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    });
  });

  for (final dark in [false, true]) {
    testWidgets('golden gộp mặc định ${dark ? 'dark' : 'light'}', (tester) async {
      await pump(tester, dark: dark);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sync_conflict_default_${dark ? 'dark' : 'light'}.png'));
    });
    testWidgets('golden gộp đã chọn một phần ${dark ? 'dark' : 'light'}', (tester) async {
      await pump(tester, dark: dark);
      await tester.tap(find.byKey(const ValueKey('cf-pick-a-mine')));
      await tester.pump();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sync_conflict_partial_${dark ? 'dark' : 'light'}.png'));
    });
    testWidgets('golden hoàn tất ${dark ? 'dark' : 'light'}', (tester) async {
      await pump(tester, dark: dark);
      await tester.tap(find.text('Lưu bản gộp'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sync_conflict_done_${dark ? 'dark' : 'light'}.png'));
    });
  }
}
