import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/notes/notes_page.dart';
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

/// SCR-NOTE-ACTIONS: bảng thao tác mở bằng giữ lâu một dòng hoặc nút ⋯.
Future<void> pump(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [currentRoleProvider.overrideWith(() => _Role(role))],
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: const Scaffold(body: NotesPage()),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> openSheet(WidgetTester tester, String title) async {
  // Danh sách dựng lười: dòng ngoài màn hình chỉ có trong cây sau khi cuộn tới.
  await tester.scrollUntilVisible(find.text(title), 200, scrollable: find.byType(Scrollable).first);
  await tester.pump();
  await tester.longPress(find.text(title));
  await settle(tester);
}

Future<void> tapAct(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await settle(tester);
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('giữ lâu một dòng mở bảng thao tác với đủ năm hành động', (tester) async {
    await pump(tester);
    await openSheet(tester, 'Danh sách việc tuần này');
    for (final k in ['act-pin', 'act-folder', 'act-tag', 'act-dup', 'act-del']) {
      expect(find.byKey(Key(k)), findsOneWidget, reason: k);
    }
    expect(find.text('Ghim'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('nút ⋯ cũng mở bảng thao tác', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    final more = find.bySemanticsLabel('Thao tác ghi chú: Danh sách việc tuần này');
    await tester.scrollUntilVisible(more, 200, scrollable: find.byType(Scrollable).first);
    await tester.pump();
    await tester.tap(more);
    await settle(tester);
    expect(find.byKey(const Key('act-pin')), findsOneWidget);
    h.dispose();
    await unmount(tester);
  });

  testWidgets('ghi chú đã ghim hiện "Bỏ ghim"; bỏ ghim báo toast', (tester) async {
    await pump(tester);
    await openSheet(tester, 'Họp kế hoạch quý 4');
    expect(find.text('Bỏ ghim'), findsOneWidget);
    await tapAct(tester, 'act-pin');
    expect(find.text('Đã bỏ ghim'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ghim ghi chú: toast nói chỉ bạn thấy và dòng chuyển lên mục Đã ghim', (tester) async {
    await pump(tester);
    await openSheet(tester, 'Danh sách việc tuần này');
    await tapAct(tester, 'act-pin');
    expect(find.text('Đã ghim — chỉ bạn thấy'), findsOneWidget);
    // Ghi chú đầu tiên sau tiêu đề "Đã ghim" giờ gồm 3 dòng.
    await openSheet(tester, 'Danh sách việc tuần này');
    expect(find.text('Bỏ ghim'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('đủ 5 ghim thì ghim thêm bị từ chối kèm hướng dẫn', (tester) async {
    await pump(tester);
    for (final t in ['Danh sách việc tuần này', 'Ý tưởng: ghi chú theo giọng nói', 'Menu tiệc cuối năm']) {
      await openSheet(tester, t);
      await tapAct(tester, 'act-pin');
      ScaffoldMessenger.of(tester.element(find.byType(NotesPage))).hideCurrentSnackBar();
      await settle(tester);
    }
    await openSheet(tester, 'Quy trình onboarding nhân sự mới');
    await tapAct(tester, 'act-pin');
    expect(find.text('Đã ghim đủ 5 ghi chú. Bỏ ghim một ghi chú để ghim thêm.'), findsOneWidget);
    await openSheet(tester, 'Quy trình onboarding nhân sự mới');
    expect(find.text('Ghim'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('nhân đôi thêm dòng "(bản sao)"', (tester) async {
    await pump(tester);
    await openSheet(tester, 'Danh sách việc tuần này');
    await tapAct(tester, 'act-dup');
    expect(find.text('Danh sách việc tuần này (bản sao)'), findsOneWidget);
    expect(find.text('Đã nhân đôi ghi chú'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('xóa đưa ghi chú vào thùng rác và có nút Hoàn tác', (tester) async {
    await pump(tester);
    await openSheet(tester, 'Danh sách việc tuần này');
    await tapAct(tester, 'act-del');
    expect(find.text('Danh sách việc tuần này'), findsNothing);
    expect(find.text('Đã chuyển vào thùng rác'), findsOneWidget);
    expect(find.text('Hoàn tác'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('chuyển ra ngoài thư mục: chọn "Không thư mục" báo toast', (tester) async {
    await pump(tester);
    await openSheet(tester, 'Họp kế hoạch quý 4'); // đang ở thư mục f1
    await tapAct(tester, 'act-folder');
    await tester.tap(find.byKey(const Key('folder-none')));
    await settle(tester);
    expect(find.text('Đã chuyển ra ngoài thư mục'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('chuyển vào một thư mục báo tên thư mục', (tester) async {
    await pump(tester);
    await openSheet(tester, 'Danh sách việc tuần này');
    await tapAct(tester, 'act-folder');
    await tester.tap(find.byKey(const Key('folder-f2')));
    await settle(tester);
    expect(find.text('Đã chuyển vào “Ý tưởng sản phẩm”'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('gắn thẻ: chọn thẻ rồi Xong', (tester) async {
    await pump(tester);
    await openSheet(tester, 'Danh sách việc tuần này');
    await tapAct(tester, 'act-tag');
    await tester.tap(find.byKey(const Key('tag-t1')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('tags-done')));
    await settle(tester);
    expect(find.text('Đã cập nhật thẻ'), findsOneWidget);
    await unmount(tester);
  });

  // Q86: bảng chỉ liệt kê hành động được phép theo availableNoteActions (không còn nút bị tắt không lý do).
  for (final r in [WorkspaceRole.owner, WorkspaceRole.admin, WorkspaceRole.editor]) {
    testWidgets('${r.name}: thấy đủ ghim, chuyển thư mục, gắn thẻ, kiểu dáng, nhân đôi, xóa; không có ghi chú "chỉ xem"', (tester) async {
      await pump(tester, role: r);
      await openSheet(tester, 'Danh sách việc tuần này');
      for (final k in ['act-pin', 'act-folder', 'act-tag', 'act-style', 'act-dup', 'act-del']) {
        expect(find.byKey(Key(k)), findsOneWidget, reason: '${r.name} $k');
      }
      expect(find.byKey(const Key('act-view-only')), findsNothing);
      await unmount(tester);
    });
  }

  for (final r in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
    testWidgets('${r.name}: chỉ còn Ghim (riêng của mình), hành động sửa biến mất và có một dòng giải thích; Ghim dùng được', (tester) async {
      await pump(tester, role: r);
      await openSheet(tester, 'Danh sách việc tuần này');
      for (final k in ['act-folder', 'act-tag', 'act-style', 'act-dup', 'act-del']) {
        expect(find.byKey(Key(k)), findsNothing, reason: '${r.name} $k');
      }
      expect(find.byKey(const Key('act-view-only')), findsOneWidget);
      expect(find.text('Bạn chỉ có quyền xem nên chỉ Ghim được. Di chuyển, Gắn thẻ, Nhân đôi và Xóa dành cho Người chỉnh sửa trở lên.'), findsOneWidget);
      expect(find.byKey(const Key('act-pin')), findsOneWidget);
      await tapAct(tester, 'act-pin');
      expect(find.text('Đã ghim — chỉ bạn thấy'), findsOneWidget);
      await unmount(tester);
    });
  }

  testWidgets('Semantics của người xem: không còn nhãn "bị khóa vì chỉ có quyền xem"; chỉ có nút Ghim', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester, role: WorkspaceRole.viewer);
    await openSheet(tester, 'Danh sách việc tuần này');
    expect(find.bySemanticsLabel(RegExp('bị khóa')), findsNothing);
    expect(find.bySemanticsLabel('Ghim'), findsWidgets);
    h.dispose();
    await unmount(tester);
  });

  testWidgets('bảng thao tác ở 200% không tràn', (tester) async {
    await pump(tester, scale: 2);
    expect(tester.takeException(), isNull, reason: 'danh sách có nút ⋯');
    await openSheet(tester, 'Danh sách việc tuần này');
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
