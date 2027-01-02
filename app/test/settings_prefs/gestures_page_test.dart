import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/settings/gesture_prefs.dart';
import 'package:best_note/features/settings/gestures_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

/// SCR-SET-GESTURES
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: vuốt trái Xóa, phải Ghim, nhấn giữ Chọn, nút + Ghi chú; rung bật, âm thanh tắt', (tester) async {
    final c = await openPage(tester, const GesturesPage());
    final g = c.read(gesturePrefsProvider);
    expect((g.swipeLeft, g.swipeRight, g.longPress, g.fab, g.haptics, g.sounds), (SwipeAction.trash, SwipeAction.pin, LongPressAction.select, FabAction.note, true, false));
    expect(find.byKey(const Key('gest-undo')), findsOneWidget, reason: 'nhắc Xóa luôn có Hoàn tác');
    expect(find.byKey(const Key('gest-viewer-note')), findsNothing);
  });

  testWidgets('chọn nhấn giữ, nút + và công tắc được lưu', (tester) async {
    final c = await openPage(tester, const GesturesPage());
    await tapKey(tester, 'gest-long-menu');
    await tapKey(tester, 'gest-fab-quick');
    await tapKey(tester, 'gest-sounds-switch');
    await tapKey(tester, 'gest-haptics-switch');
    final g = c.read(gesturePrefsProvider);
    expect((g.longPress, g.fab, g.sounds, g.haptics), (LongPressAction.menu, FabAction.quick, true, false));
    expect(find.byKey(const Key('gest-haptics-try')), findsNothing, reason: 'tắt rung thì không có nút thử rung');
  });

  testWidgets('chọn bên trái trùng bên phải thì hoán đổi, không bao giờ trùng', (tester) async {
    final c = await openPage(tester, const GesturesPage());
    await tapKey(tester, 'gest-l-pin');
    final g = c.read(gesturePrefsProvider);
    expect((g.swipeLeft, g.swipeRight), (SwipeAction.pin, SwipeAction.trash));
  });

  testWidgets('Người xem: Xóa và Chuyển thư mục bị khóa, Ghim vẫn chọn được, có ghi chú giải thích', (tester) async {
    final c = await openPage(tester, const GesturesPage(), role: WorkspaceRole.viewer);
    expect(find.byKey(const Key('gest-viewer-note')), findsOneWidget);
    await tapKey(tester, 'gest-r-move');
    expect(c.read(gesturePrefsProvider).swipeRight, SwipeAction.pin, reason: 'bị khóa nên chạm không đổi');
    await tapKey(tester, 'gest-r-none');
    expect(c.read(gesturePrefsProvider).swipeRight, SwipeAction.none);
  });

  testWidgets('đặt lại về mặc định (đọc lại bằng giá trị mặc định)', (tester) async {
    final c = await openPage(tester, const GesturesPage());
    await tapKey(tester, 'gest-fab-event');
    expect(c.read(gesturePrefsProvider).fab, FabAction.event);
    await tapKey(tester, 'gest-reset');
    expect(c.read(gesturePrefsProvider).fab, FabAction.note);
  });

  testWidgets('không tràn ở 200% và chế độ tối; vùng chạm ≥ 44', (tester) async {
    await openPage(tester, const GesturesPage(), scale: 2, b: Brightness.dark);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byKey(const Key('gest-l-trash'))).height, greaterThanOrEqualTo(44));
  });
}
