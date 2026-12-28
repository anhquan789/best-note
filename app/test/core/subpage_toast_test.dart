import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/subpage_scaffold.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q382 tìm ra: màn con dựng bằng [SubpageScaffold] (Chi tiết thành viên, Cài đặt không gian, Mời, Quyền riêng tư...) chạy KHÔNG có `Scaffold`
/// nào phía trên, nên `ScaffoldMessenger.showSnackBar` không có nơi hiện: thông báo kết quả, nút "Hoàn tác" và cả thông báo lỗi biến mất
/// (bản debug còn ném lỗi, bản phát hành lặng lẽ không hiện gì).
void main() {
  setUpAll(loadTestFonts);

  testWidgets('thông báo gọi từ màn con hiện ra', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Builder(
        builder: (context) => SubpageScaffold(
          title: 'Màn con',
          backLabel: 'Quay lại',
          children: [TextButton(onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Đã đổi vai trò'))), child: const Text('Đổi'))],
        ),
      ),
    ));
    await tester.tap(find.text('Đổi'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(tester.takeException(), isNull);
    expect(find.text('Đã đổi vai trò'), findsOneWidget);
  });

  testWidgets('bàn phím mở không làm màn con co lại như trước (giữ cách hiển thị cũ)', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(theme: buildTheme(Brightness.light), home: const SubpageScaffold(title: 'Màn con', backLabel: 'Quay lại', children: [Text('nội dung')])));
    final before = tester.getSize(find.byType(ListView));
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.resetViewInsets);
    await tester.pump();
    expect(tester.getSize(find.byType(ListView)), before);
  });
}
