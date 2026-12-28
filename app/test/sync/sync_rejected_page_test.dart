import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_widgets.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/features/sync/sync_rejected_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

const sample = RejectedChange(
  opId: 'op1',
  title: 'Menu tiệc cuối năm',
  reason: 'Hà Lê hạ vai trò của bạn xuống Người xem lúc bạn ngoại tuyến.',
  lines: ['Khoảng 24 người. Hỏi dị ứng: hải sản, đậu phộng.', '☐ Thêm món chay cho 3 người', '田中さんは辛い物が苦手'],
  canKeepAsNote: true,
);

class Calls {
  final kept = <String>[], discarded = <String>[], copied = <String>[];
  Object? failWith;
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<Calls> pump(
  WidgetTester tester, {
  RejectedChange? change = sample,
  bool loading = false,
  WorkspaceRole role = WorkspaceRole.editor,
  bool dark = false,
  double scale = 1,
  bool openFromHome = false,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final calls = Calls();
  final container = ProviderContainer(overrides: [
    rejectedChangeProvider('op1').overrideWith((ref) => loading ? Completer<RejectedChange?>().future : Future.value(change)),
    rejectedActionsProvider.overrideWithValue(RejectedActions(
      keepAsNewNote: (id) async {
        if (calls.failWith != null) throw calls.failWith!;
        calls.kept.add(id);
        return 'new-1';
      },
      discard: (id) async {
        if (calls.failWith != null) throw calls.failWith!;
        calls.discarded.add(id);
      },
      copy: (id) async => calls.copied.add(id),
    )),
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
          ? Builder(builder: (ctx) => Scaffold(body: Center(child: TextButton(onPressed: () => Navigator.of(ctx).push(MaterialPageRoute<void>(builder: (_) => const Scaffold(body: SyncRejectedPage(opId: 'op1')))), child: const Text('mở')))))
          : const Scaffold(body: SyncRejectedPage(opId: 'op1')),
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

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  group('nội dung', () {
    testWidgets('mục không có chữ nào (liên kết, lệnh xóa): không có nút "Sao chép" để đè bảng tạm bằng chuỗi rỗng, vẫn bỏ được', (tester) async {
      await pump(tester, change: const RejectedChange(opId: 'op1', title: '', reason: 'permission_denied', lines: [], canKeepAsNote: false));
      expect(find.text('Sao chép'), findsNothing);
      expect(find.text('Bỏ'), findsOneWidget);
    });

    testWidgets('hiện tiêu đề, lý do bị từ chối và đủ nội dung đã nhập; có ghi chú trấn an', (tester) async {
      await pump(tester);
      expect(find.text('Thay đổi bị từ chối'), findsWidgets);
      expect(find.textContaining('Menu tiệc cuối năm'), findsWidgets);
      expect(find.textContaining('Hà Lê hạ vai trò của bạn'), findsOneWidget);
      expect(find.text('Khoảng 24 người. Hỏi dị ứng: hải sản, đậu phộng.'), findsOneWidget);
      expect(find.text('☐ Thêm món chay cho 3 người'), findsOneWidget);
      expect(find.textContaining('Chúng tôi không xóa chữ nào bạn đã gõ'), findsOneWidget);
      expect(find.textContaining('vẫn đồng bộ bình thường'), findsOneWidget);
    });

    testWidgets('không có lý do thì dùng câu mặc định', (tester) async {
      await pump(tester, change: const RejectedChange(opId: 'op1', title: 'X', reason: '', lines: ['a'], canKeepAsNote: true));
      expect(find.text('Máy chủ không nhận thay đổi này.'), findsOneWidget);
    });

    testWidgets('loại không phải ghi chú: không có nút "Giữ bản của tôi", báo không có nội dung văn bản', (tester) async {
      await pump(tester, change: const RejectedChange(opId: 'op1', title: 'Gửi báo giá', reason: 'x', lines: [], canKeepAsNote: false));
      expect(find.text('Giữ bản của tôi'), findsNothing);
      expect(find.text('Không có nội dung văn bản để hiển thị.'), findsOneWidget);
      expect(find.text('Bỏ'), findsOneWidget);
    });
  });

  group('hành động', () {
    testWidgets('"Giữ bản của tôi" tạo ghi chú mới rồi hiện màn hoàn tất có nút mở ghi chú mới', (tester) async {
      final calls = await pump(tester);
      await tester.tap(find.text('Giữ bản của tôi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(calls.kept, ['op1']);
      expect(find.text('Đã tạo ghi chú mới'), findsOneWidget);
      expect(find.text('Mở ghi chú mới'), findsOneWidget);
      expect(find.text('Về trung tâm đồng bộ'), findsOneWidget);
    });

    // Q207: ở không gian chung, người không được sửa không tạo ghi chú ở đó; nút đổi thành lưu vào không gian cá nhân
    // (keep_rejected_personal_test.dart).
    testWidgets('người xem/bình luận không tạo được ghi chú ở không gian chung: nút ghi rõ nơi lưu khác, vẫn sao chép và bỏ được', (tester) async {
      for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
        final calls = await pump(tester, role: role);
        expect(find.text('Giữ bản của tôi'), findsNothing, reason: role.name);
        expect(find.text('Lưu vào không gian cá nhân'), findsOneWidget, reason: role.name);
        expect(calls.kept, isEmpty, reason: role.name);
        await tester.tap(find.text('Sao chép'));
        await tester.pump();
        expect(calls.copied, ['op1'], reason: role.name);
      }
    });

    testWidgets('"Sao chép" gọi sao chép và báo đã sao chép', (tester) async {
      final calls = await pump(tester);
      await tester.tap(find.text('Sao chép'));
      await tester.pump();
      expect(calls.copied, ['op1']);
      expect(find.text('Đã sao chép nội dung'), findsOneWidget);
    });

    testWidgets('"Bỏ" hỏi xác nhận: Hủy giữ nguyên; Đồng ý bỏ rồi hiện màn hoàn tất', (tester) async {
      final calls = await pump(tester);
      await tester.tap(find.text('Bỏ'));
      await tester.pumpAndSettle();
      expect(find.text('Bỏ nội dung này?'), findsOneWidget);
      await tester.tap(find.text('Hủy'));
      await tester.pumpAndSettle();
      expect(calls.discarded, isEmpty);
      await tester.tap(find.text('Bỏ'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(PillButton, 'Bỏ').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(calls.discarded, ['op1']);
      expect(find.text('Đã bỏ thay đổi'), findsOneWidget);
    });

    testWidgets('lỗi khi giữ/bỏ: thông báo, ở lại màn, nội dung nguyên vẹn, thử lại được', (tester) async {
      final calls = await pump(tester);
      calls.failWith = StateError('x');
      await tester.tap(find.text('Giữ bản của tôi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Chưa thực hiện được. Nội dung của bạn vẫn an toàn trên máy. Thử lại nhé.'), findsOneWidget);
      expect(find.text('Đã tạo ghi chú mới'), findsNothing);
      calls.failWith = null;
      await tester.tap(find.text('Giữ bản của tôi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Đã tạo ghi chú mới'), findsOneWidget);
    });

    testWidgets('bấm đúp "Giữ bản của tôi" chỉ tạo một ghi chú', (tester) async {
      final calls = await pump(tester);
      await tester.tap(find.text('Giữ bản của tôi'));
      await tester.tap(find.text('Giữ bản của tôi'), warnIfMissed: false);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(calls.kept, hasLength(1));
    });
  });

  group('trạng thái khác', () {
    testWidgets('đang tải', (tester) async {
      await pump(tester, loading: true);
      expect(find.byKey(const ValueKey('rj-loading')), findsOneWidget);
      expect(find.text('Giữ bản của tôi'), findsNothing);
    });

    testWidgets('đã được xử lý ở nơi khác', (tester) async {
      await pump(tester, change: null);
      expect(find.text('Thay đổi này đã được xử lý'), findsOneWidget);
      expect(find.text('Bỏ'), findsNothing);
    });
  });

  group('trợ năng', () {
    testWidgets('các nút cao tối thiểu 44dp', (tester) async {
      await pump(tester);
      for (final label in ['Giữ bản của tôi', 'Sao chép', 'Bỏ']) {
        expect(tester.getSize(find.ancestor(of: find.text(label), matching: find.byType(Container)).first).height, greaterThanOrEqualTo(44), reason: label);
      }
    });

    testWidgets('200% cỡ chữ không tràn (nội dung dài, màn hoàn tất)', (tester) async {
      await pump(tester, scale: 2, change: RejectedChange(opId: 'op1', title: 'Tiêu đề rất dài ' * 8, reason: 'Lý do rất dài ' * 12, lines: [for (var i = 0; i < 6; i++) 'Dòng nội dung khá dài số $i ' * 4], canKeepAsNote: true));
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Giữ bản của tôi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(tester.takeException(), isNull);
    });
  });

  for (final dark in [false, true]) {
    testWidgets('golden từ chối mặc định ${dark ? 'dark' : 'light'}', (tester) async {
      await pump(tester, dark: dark);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sync_rejected_default_${dark ? 'dark' : 'light'}.png'));
    });
    testWidgets('golden từ chối hoàn tất ${dark ? 'dark' : 'light'}', (tester) async {
      await pump(tester, dark: dark);
      await tester.tap(find.text('Giữ bản của tôi'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sync_rejected_done_${dark ? 'dark' : 'light'}.png'));
    });
  }
}
