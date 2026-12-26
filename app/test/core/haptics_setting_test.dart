import 'package:best_note/core/state/haptics.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/settings/gesture_prefs.dart';
import 'package:best_note/features/notes/widgets/note_row.dart';
import 'package:best_note/features/settings/gestures_page.dart';
import 'package:best_note/features/settings/quick_settings_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q257: công tắc "Rung phản hồi" và "Âm thanh thao tác" phải có tác dụng thật.
final _calls = <String>[];

List<String> _take() {
  final out = [..._calls];
  _calls.clear();
  return out;
}

int get _vibrations => _take().where((m) => m == 'HapticFeedback.vibrate').length;

Future<ProviderContainer> _app() async {
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance())]);
  addTearDown(c.dispose);
  return c;
}

Future<void> _open(WidgetTester tester, ProviderContainer c, Widget page) async {
  await tester.binding.setSurfaceSize(const Size(402, 2600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(UncontrolledProviderScope(key: UniqueKey(), container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: page)));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _tap(WidgetTester tester, String key) async {
  await tester.tap(find.byKey(Key(key)));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _actions(ProviderContainer c) async {
  final h = c.read(hapticsProvider);
  await h.tap();
  await h.select();
  await h.success();
  await h.warning();
}

void main() {
  setUpAll(loadTestFonts);
  setUp(() {
    SharedPreferences.setMockInitialValues({});
    _calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'HapticFeedback.vibrate' || call.method == 'SystemSound.play') _calls.add(call.method);
      return null;
    });
  });

  testWidgets('tắt ở màn Cử chỉ: mọi thao tác thôi rung, mở lại app vẫn tắt, bật lại thì rung', (tester) async {
    final c = await _app();
    await _open(tester, c, const GesturesPage());
    _calls.clear();
    await _actions(c);
    expect(_vibrations, 4);
    await _tap(tester, 'gest-haptics-switch');
    _calls.clear();
    await _actions(c);
    expect(_vibrations, 0);
    final again = await _app();
    await _actions(again);
    expect(_vibrations, 0, reason: 'mở lại app vẫn tắt');
    await _tap(tester, 'gest-haptics-switch');
    _calls.clear();
    await _actions(c);
    expect(_vibrations, 4);
  });

  testWidgets('Cài đặt nhanh: chạm ô rung để tắt thì không rung kể cả cho chính cú chạm; bật lại thì rung', (tester) async {
    final c = await _app();
    await _open(tester, c, const QuickSettingsPage());
    _calls.clear();
    await _tap(tester, 'quick-haptics');
    expect(_vibrations, 0);
    await _tap(tester, 'quick-lowdata');
    expect(_vibrations, 0, reason: 'ô khác trong Cài đặt nhanh cũng theo cài đặt');
    await _actions(c);
    expect(_vibrations, 0);
    await _tap(tester, 'quick-haptics');
    expect(_vibrations, greaterThan(0));
  });

  testWidgets('"Thử rung" vẫn rung', (tester) async {
    final c = await _app();
    await _open(tester, c, const GesturesPage());
    _calls.clear();
    await _tap(tester, 'gest-haptics-try');
    expect(_vibrations, greaterThan(0));
  });

  testWidgets('âm thanh thao tác: mặc định tắt; bật thì có tiếng khi xong việc và xóa, tắt rung vẫn còn tiếng', (tester) async {
    final c = await _app();
    await _actions(c);
    expect(_take(), isNot(contains('SystemSound.play')));
    c.read(scopedSettingsProvider.notifier).set(defSounds, true);
    c.read(hapticsEnabledProvider.notifier).set(false);
    _calls.clear();
    final h = c.read(hapticsProvider);
    await h.success();
    expect(_take(), ['SystemSound.play']);
    await h.warning();
    await h.select();
    expect(_take(), ['SystemSound.play', 'SystemSound.play']);
    await h.tap();
    expect(_take(), isEmpty, reason: 'chạm thường không phát tiếng');
  });

  testWidgets('vuốt một dòng ghi chú: rung đúng một lần khi chạm ngưỡng; tắt rung thì không', (tester) async {
    final c = await _app();
    const note = NoteItem(id: 'n1', title: 'Biên bản', preview: 'x', time: NoteTime(NoteTimeKind.clock, text: '09:00'), pinned: false, folderId: '', tagIds: [], by: NoteUser('A', 'A', 0), collab: 0, colorIndex: 0);
    await _open(tester, c, Scaffold(body: CustomScrollView(slivers: [NoteListSliver(notes: const [note], swipeRight: SwipeAction.pin, onSwipe: (_, _) async {})])));
    Future<int> swipe() async {
      _calls.clear();
      final g = await tester.startGesture(tester.getCenter(find.text('Biên bản')));
      for (var i = 0; i < 12; i++) {
        await g.moveBy(const Offset(25, 0));
        await tester.pump();
      }
      final n = _vibrations;
      await g.up();
      await tester.pumpAndSettle();
      return n;
    }

    expect(await swipe(), 1);
    c.read(hapticsEnabledProvider.notifier).set(false);
    expect(await swipe(), 0);
  });
}
