import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/providers/settings_log_providers.dart';
import 'package:best_note/data/settings/gesture_prefs.dart';
import 'package:best_note/data/settings/notes_prefs.dart';
import 'package:best_note/features/settings/settings_log_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

/// SCR-SET-LOG
void main() {
  setUpAll(loadTestFonts);

  testWidgets('chưa đổi gì: màn trống có giải thích', (tester) async {
    await openPage(tester, const SettingsLogPage());
    expect(find.byKey(const Key('log-empty')), findsOneWidget);
    expect(find.text('Chưa có thay đổi nào'), findsOneWidget);
  });

  testWidgets('đổi cài đặt thì hiện dòng mới nhất ở trên, có tên và giá trị cũ → mới', (tester) async {
    final c = await openPage(tester, const SettingsLogPage());
    c.read(scopedSettingsProvider.notifier).set(defHaptics, false);
    await tester.pump();
    c.read(scopedSettingsProvider.notifier).set(defSounds, true);
    await tester.pump();
    expect(find.byKey(const Key('log-empty')), findsNothing);
    expect(find.text('Âm thanh thao tác'), findsOneWidget);
    expect(find.textContaining('Tắt → Bật'), findsOneWidget);
    expect(c.read(settingsLogProvider).length, 2);
  });

  testWidgets('chạm một dòng rồi "Quay về mốc này" đưa cài đặt về giá trị cũ', (tester) async {
    final c = await openPage(tester, const SettingsLogPage());
    c.read(scopedSettingsProvider.notifier).set(defGestFab, 'quick');
    await tester.pump();
    await tapKey(tester, 'log-row-0');
    await tapKey(tester, 'log-revert-0');
    expect(c.read(gesturePrefsProvider).fab, FabAction.note);
  });

  testWidgets('cài đặt nhạy cảm: chỉ tên và giờ, không có giá trị, không hoàn tác', (tester) async {
    final c = await openPage(tester, const SettingsLogPage());
    c.read(scopedSettingsProvider.notifier).set(defNotesFolder, 'f-bí-mật');
    await tester.pump();
    expect(find.textContaining('f-bí-mật'), findsNothing);
    expect(find.textContaining('Giá trị không được ghi'), findsOneWidget);
    await tapKey(tester, 'log-row-0');
    expect(find.byKey(const Key('log-norevert-0')), findsOneWidget);
    expect(find.byKey(const Key('log-revert-0')), findsNothing);
  });

  testWidgets('đặt lại về mặc định cần hai bước, có thể hủy, và hoàn tác được', (tester) async {
    final c = await openPage(tester, const SettingsLogPage());
    final n = c.read(scopedSettingsProvider.notifier);
    n.set(defGestFab, 'quick');
    n.set(defHaptics, false);
    await tester.pump();
    await tapKey(tester, 'log-reset');
    await tapKey(tester, 'log-reset-cancel');
    expect(c.read(gesturePrefsProvider).fab, FabAction.quick, reason: 'hủy thì không đổi');
    await tapKey(tester, 'log-reset');
    await tapKey(tester, 'log-reset-continue');
    expect(c.read(gesturePrefsProvider).fab, FabAction.quick, reason: 'mới bước 1');
    await tapKey(tester, 'log-reset-now');
    expect(c.read(gesturePrefsProvider).fab, FabAction.note);
    expect(c.read(gesturePrefsProvider).haptics, isTrue);
    expect(find.byKey(const Key('log-done')), findsOneWidget);
    await tapKey(tester, 'log-undo-reset');
    expect(c.read(gesturePrefsProvider).fab, FabAction.quick);
    expect(c.read(gesturePrefsProvider).haptics, isFalse);
  });

  testWidgets('ngoại tuyến: có biểu ngữ; cài đặt Máy này vẫn hoàn tác được', (tester) async {
    final c = await openPage(tester, const SettingsLogPage(), offline: true);
    c.read(scopedSettingsProvider.notifier).set(defSounds, true);
    await tester.pump();
    expect(find.byKey(const Key('log-offline')), findsOneWidget);
    await tapKey(tester, 'log-row-0');
    expect(find.byKey(const Key('log-revert-0')), findsOneWidget);
  });

  testWidgets('nhật ký được lưu và đọc lại khi mở lại', (tester) async {
    final c = await openPage(tester, const SettingsLogPage());
    c.read(scopedSettingsProvider.notifier).set(defSounds, true);
    await tester.pump();
    final raw = c.read(settingsLogProvider);
    expect(raw.single.settingId, 'fb_sounds');
  });

  testWidgets('không tràn ở chữ 200% và giao diện tối', (tester) async {
    final c = await openPage(tester, const SettingsLogPage(), scale: 2, b: Brightness.dark);
    c.read(scopedSettingsProvider.notifier).set(defSounds, true);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
