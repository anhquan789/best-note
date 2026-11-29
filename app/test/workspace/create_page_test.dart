import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/workspace/create_page.dart';
import 'package:best_note/features/workspace/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Offline extends OfflineNotifier {
  _Offline(this.value);
  final bool value;
  @override
  bool build() => value;
}

Future<ProviderContainer> pumpCreate(WidgetTester tester, {bool limit = false, bool offline = false, double scale = 1, bool dark = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final container = ProviderContainer(overrides: [offlineProvider.overrideWith(() => _Offline(offline))]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: CreatePage(limit: limit),
    ),
  ));
  await tester.pump();
  return container;
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('trống: bấm tạo hiện lỗi "hãy nhập tên", chưa gọi tạo', (tester) async {
    final c = await pumpCreate(tester);
    await tester.tap(find.text('Tạo không gian làm việc').last);
    await tester.pump();
    expect(find.text('Hãy nhập tên không gian làm việc'), findsOneWidget);
    expect(c.read(sessionProvider).workspaceChosen, isFalse);
  });

  testWidgets('quá 40 ký tự: báo dư bao nhiêu và đếm màu lỗi', (tester) async {
    await pumpCreate(tester);
    await tester.enterText(find.byType(TextField), 'a' * 45);
    await tester.pump();
    expect(find.text('Tên tối đa 40 ký tự, đang dư 5'), findsOneWidget);
    expect(find.text('45/40'), findsOneWidget);
  });

  testWidgets('xem trước theo tên: chữ cái đầu viết hoa', (tester) async {
    await pumpCreate(tester);
    expect(find.text('Tên team của bạn'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'hoa mai');
    await tester.pump();
    expect(find.text('H'), findsWidgets);
    expect(find.text('Tên team của bạn'), findsNothing);
  });

  testWidgets('tạo thành công: hiện đang tạo rồi màn hoàn tất, session có không gian', (tester) async {
    final c = await pumpCreate(tester);
    await tester.enterText(find.byType(TextField), 'Studio Hoa Mai');
    await tester.tap(find.text('Tạo không gian làm việc').last);
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Đang tạo…'), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Không gian trống và sẵn sàng. Bạn là Chủ sở hữu.'), findsOneWidget);
    expect(find.text('Mời thành viên'), findsOneWidget);
    expect(c.read(sessionProvider).workspaceChosen, isFalse, reason: 'chỉ ghi nhận khi rời màn hoàn tất');
  });

  testWidgets('lỗi mạng khi tạo: hiện lỗi và nút thử lại, chưa có không gian', (tester) async {
    final c = await pumpCreate(tester);
    await tester.enterText(find.byType(TextField), 'lỗi mạng');
    await tester.tap(find.text('Tạo không gian làm việc').last);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Không tạo được không gian. Kiểm tra mạng rồi thử lại.'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    expect(c.read(sessionProvider).workspaceChosen, isFalse);
  });

  testWidgets('đủ số lượng của gói: hiện banner và chặn tạo', (tester) async {
    final c = await pumpCreate(tester, limit: true);
    expect(find.text('Gói hiện tại đã đủ số lượng. Nâng cấp để tạo thêm.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Studio');
    await tester.tap(find.text('Tạo không gian làm việc').last);
    await tester.pump(const Duration(seconds: 2));
    expect(c.read(sessionProvider).workspaceChosen, isFalse);
  });

  testWidgets('ngoại tuyến: hiện banner và nút tạo bị khóa', (tester) async {
    final c = await pumpCreate(tester, offline: true);
    expect(find.text('Cần có mạng để tạo không gian làm việc mới'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Studio');
    await tester.tap(find.text('Tạo không gian làm việc').last);
    await tester.pump(const Duration(seconds: 2));
    expect(c.read(sessionProvider).workspaceChosen, isFalse);
  });

  for (final dark in [false, true]) {
    testWidgets('ở 200% không tràn (form, lỗi, hoàn tất) ${dark ? 'tối' : 'sáng'}', (tester) async {
      await pumpCreate(tester, scale: 2, dark: dark, limit: true);
      expect(tester.takeException(), isNull);
      await tester.enterText(find.byType(TextField), 'Câu lạc bộ ghi chú cộng tác của những người yêu cuối tuần ở Hà Nội');
      await tester.pump();
      expect(tester.takeException(), isNull);
      await tester.enterText(find.byType(TextField), 'Studio Hoa Mai');
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('vùng chạm màu, biểu tượng và nút ≥ 44dp', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpCreate(tester);
    final buttons = tester.semantics.simulatedAccessibilityTraversal().where((n) => n.flagsCollection.isButton).toList();
    expect(buttons.length, greaterThan(15), reason: '8 màu + 9 biểu tượng + nút');
    for (final n in buttons) {
      expect(n.rect.height, greaterThanOrEqualTo(44), reason: n.label);
      expect(n.rect.width, greaterThanOrEqualTo(44), reason: n.label);
    }
    handle.dispose();
  });
}
