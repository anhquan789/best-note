import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/settings/shortcuts.dart';
import 'package:best_note/features/settings/shortcuts_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

String result(WidgetTester tester) => tester.widget<Text>(find.descendant(of: find.byKey(const Key('keys-result')), matching: find.byType(Text))).data ?? '';

/// SCR-SET-SHORTCUTS
void main() {
  setUpAll(loadTestFonts);

  testWidgets('liệt kê đủ mọi phím tắt theo nhóm', (tester) async {
    await openPage(tester, const ShortcutsPage());
    for (final d in shortcutDefs) {
      await tester.ensureVisible(find.byKey(Key('shortcut-${d.id}')));
      expect(find.byKey(Key('shortcut-${d.id}')), findsOneWidget, reason: d.id);
    }
    expect(find.text('⌘⇧N'), findsOneWidget);
    expect(find.text('Khi soạn ghi chú'), findsOneWidget);
  });

  testWidgets('phím ảo: ⌘ + N chạy "Tạo ghi chú"; thêm ⇧ thì "Ghi chú nhanh"', (tester) async {
    await openPage(tester, const ShortcutsPage());
    await tapKey(tester, 'keys-k-n');
    expect(result(tester), contains('Tạo ghi chú'));
    await tapKey(tester, 'keys-shift');
    await tapKey(tester, 'keys-k-n');
    expect(result(tester), contains('Ghi chú nhanh'));
  });

  testWidgets('tắt ⌘ thì báo cần giữ ⌘; phím chưa có thì báo chưa có', (tester) async {
    await openPage(tester, const ShortcutsPage());
    await tapKey(tester, 'keys-meta');
    await tapKey(tester, 'keys-k-n');
    expect(result(tester), 'Cần giữ ⌘ cùng phím này');
    await tapKey(tester, 'keys-meta');
    await tapKey(tester, 'keys-shift');
    await tapKey(tester, 'keys-k-f');
    expect(result(tester), 'Chưa có phím tắt này');
  });

  testWidgets('Người xem: phím tắt sửa không chạy, phím tắt xem vẫn chạy', (tester) async {
    await openPage(tester, const ShortcutsPage(), role: WorkspaceRole.viewer);
    await tapKey(tester, 'keys-k-n');
    expect(result(tester), contains('Không có gì chạy'));
    await tapKey(tester, 'keys-k-f');
    expect(result(tester), contains('Tìm kiếm'));
  });

  testWidgets('bàn phím thật: ⌘N', (tester) async {
    await openPage(tester, const ShortcutsPage());
    await tester.sendKeyDownEvent(LogicalKeyboardKey.metaLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.keyF, character: 'f');
    await tester.sendKeyUpEvent(LogicalKeyboardKey.metaLeft);
    await tester.pump();
    expect(result(tester), contains('Tìm kiếm'));
  });

  testWidgets('ngoại tuyến vẫn dùng được, có ghi chú; không tràn ở 200% tối', (tester) async {
    await openPage(tester, const ShortcutsPage(), offline: true, scale: 2, b: Brightness.dark);
    expect(find.byKey(const Key('keys-offline')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
