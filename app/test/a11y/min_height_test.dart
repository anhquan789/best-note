import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/min_height.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q314: khung cuộn dự phòng cho màn thấp không được đổi cách cuộn khi đủ chỗ.
void main() {
  final rows = [for (var i = 0; i < 60; i++) SizedBox(height: 50, child: Text('dòng $i'))];

  testWidgets('chạm thanh trạng thái (iOS) vẫn cuộn danh sách bên trong về đầu', (tester) async {
    final c = ScrollController();
    addTearDown(c.dispose);
    await tester.pumpWidget(MaterialApp(
      theme: buildTheme(Brightness.light),
      home: Scaffold(body: PrimaryScrollController(controller: c, child: MinHeightPage(child: Column(children: [Expanded(child: ListView(children: rows))])))),
    ));
    await tester.drag(find.byType(ListView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(find.text('dòng 0'), findsNothing);
    c.jumpTo(0);
    await tester.pumpAndSettle();
    expect(find.text('dòng 0'), findsOneWidget);
  }, variant: TargetPlatformVariant.mobile());
}
