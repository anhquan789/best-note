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

  testWidgets('bảng thao tác có dòng Màu và biểu tượng cho người chỉnh sửa', (tester) async {
    await pump(tester);
    await openSheet(tester, 'Danh sách việc tuần này');
    expect(find.byKey(const Key('act-style')), findsOneWidget);
    expect(find.text('Màu và biểu tượng'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('người xem: không còn dòng Màu và biểu tượng (không phải nút bị tắt), ghim vẫn có', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    await openSheet(tester, 'Danh sách việc tuần này');
    expect(find.byKey(const Key('act-style')), findsNothing);
    expect(find.byKey(const Key('act-pin')), findsOneWidget, reason: 'bảng vẫn mở');
    await unmount(tester);
  });
}
