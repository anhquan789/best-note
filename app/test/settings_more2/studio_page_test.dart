import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/settings/personalize_prefs.dart';
import 'package:best_note/features/settings/studio_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

/// SCR-SET-PERSONALIZE
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: bộ "Mặc định" được chọn, không có nút Hoàn tác', (tester) async {
    final c = await openPage(tester, const StudioPage());
    expect(c.read(personalizeProvider).accent, isNull);
    expect(find.byKey(const Key('studio-undo')), findsNothing);
  });

  testWidgets('chọn màu nhấn trong bảng màu: lưu và xem trước đổi màu', (tester) async {
    final c = await openPage(tester, const StudioPage());
    await tapKey(tester, 'studio-accent-3');
    expect(c.read(personalizeProvider).accent, 3);
    final fab = tester.widget<Container>(find.byKey(const Key('studio-fab')));
    expect((fab.decoration as BoxDecoration).color, AppTokens.light.eventColors[3]);
  });

  testWidgets('chỉ có 8 màu + mặc định để chọn, không có ô nhập màu tùy ý', (tester) async {
    await openPage(tester, const StudioPage());
    for (var i = 0; i < 8; i++) {
      expect(find.byKey(Key('studio-accent-$i')), findsOneWidget);
    }
    expect(find.byKey(const Key('studio-accent-8')), findsNothing);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets('mật độ, bo góc, vùng chạm: đổi được và vùng chạm ≥ 48', (tester) async {
    final c = await openPage(tester, const StudioPage());
    await tapKey(tester, 'studio-density-compact');
    await tapKey(tester, 'studio-radius-round');
    await tapKey(tester, 'studio-touch-64');
    final p = c.read(personalizeProvider);
    expect((p.density, p.radius, p.touch), (Density.compact, Corners.round, 64));
    expect(tester.getSize(find.byKey(const Key('studio-fab'))).height, greaterThanOrEqualTo(64));
  });

  testWidgets('bộ chủ đề đổi cả bộ; hoàn tác quay lại; chỉnh lẻ thì bỏ chọn bộ', (tester) async {
    final c = await openPage(tester, const StudioPage());
    await tapKey(tester, 'studio-preset-airy');
    var p = c.read(personalizeProvider);
    expect((p.accent, p.density, p.radius), (2, Density.spacious, Corners.round));
    await tapKey(tester, 'studio-undo');
    p = c.read(personalizeProvider);
    expect((p.accent, p.density, p.radius), (null, Density.comfortable, Corners.soft));
    await tapKey(tester, 'studio-preset-focus');
    await tapKey(tester, 'studio-radius-round');
    expect(currentPreset(c.read(scopedSettingsProvider)), isNull);
  });

  testWidgets('tay thuận: nút + chuyển sang trái', (tester) async {
    final c = await openPage(tester, const StudioPage());
    final before = tester.getTopLeft(find.byKey(const Key('studio-fab'))).dx;
    await tapKey(tester, 'studio-hand-switch');
    expect(c.read(personalizeProvider).leftHand, isTrue);
    expect(tester.getTopLeft(find.byKey(const Key('studio-fab'))).dx, lessThan(before));
  });

  testWidgets('đặt lại Studio về mặc định và hoàn tác được', (tester) async {
    final c = await openPage(tester, const StudioPage());
    await tapKey(tester, 'studio-accent-5');
    await tapKey(tester, 'studio-reset');
    expect(c.read(personalizeProvider).accent, isNull);
    await tapKey(tester, 'studio-undo');
    expect(c.read(personalizeProvider).accent, 5);
  });

  testWidgets('ngoại tuyến vẫn đổi được, có ghi chú; không tràn ở 200% tối', (tester) async {
    final c = await openPage(tester, const StudioPage(), offline: true, scale: 2, b: Brightness.dark);
    expect(find.byKey(const Key('studio-offline')), findsOneWidget);
    await tapKey(tester, 'studio-accent-1');
    expect(c.read(personalizeProvider).accent, 1);
    expect(tester.takeException(), isNull);
  });
}
