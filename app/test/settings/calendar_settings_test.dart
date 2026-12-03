import 'dart:ui' show Tristate;

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/quick_event_sheet.dart';
import 'package:best_note/features/settings/calendar_settings_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

Future<ProviderContainer> make({Map<String, Object> saved = const {}}) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
  addTearDown(c.dispose);
  return c;
}

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

void main() {
  setUpAll(loadTestFonts);

  test('mục "Cài đặt lịch" dẫn tới màn thật và không cần đăng nhập', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'cal');
    expect(item.route, '/settings/calendar');
    expect(item.needsAuth, isFalse);
  });

  group('thời lượng mặc định', () {
    test('mặc định 60 phút; các lựa chọn theo prototype', () async {
      expect(calendarDurationChoices, [15, 30, 45, 60, 90, 120]);
      expect((await make()).read(defaultEventDurationProvider), 60);
    });

    test('đặt giá trị hợp lệ thì đổi và lưu bền; giá trị ngoài danh sách bị bỏ qua', () async {
      final c = await make();
      c.read(defaultEventDurationProvider.notifier).set(30);
      expect(c.read(defaultEventDurationProvider), 30);
      c.read(defaultEventDurationProvider.notifier).set(37);
      expect(c.read(defaultEventDurationProvider), 30);
      await Future<void>.delayed(Duration.zero);
      final prefs = await SharedPreferences.getInstance();
      final c2 = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs)]);
      addTearDown(c2.dispose);
      expect(c2.read(defaultEventDurationProvider), 30);
    });

    test('giá trị lưu hỏng/lạ thì về 60', () async {
      for (final bad in <Object>[37, 'lạ', 0, -15]) {
        expect((await make(saved: {'pref.cal.duration': bad})).read(defaultEventDurationProvider), 60, reason: '$bad');
      }
    });
  });

  group('CalendarSettingsPage', () {
    Future<ProviderContainer> open(WidgetTester tester, {double scale = 1}) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final c = await make();
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
          home: const Scaffold(body: CalendarSettingsPage()),
        ),
      ));
      await tester.pump();
      return c;
    }

    testWidgets('hiện đủ sáu lựa chọn, 60 phút đang chọn', (tester) async {
      await open(tester);
      for (final m in calendarDurationChoices) {
        expect(find.byKey(Key('cal-duration-$m')), findsOneWidget, reason: '$m');
      }
      expect(tester.getSemantics(find.byKey(const Key('cal-duration-60'))).flagsCollection.isSelected, Tristate.isTrue);
      expect(tester.getSemantics(find.byKey(const Key('cal-duration-30'))).flagsCollection.isSelected, Tristate.isFalse);
    });

    testWidgets('chạm một lựa chọn thì đổi ngay', (tester) async {
      final c = await open(tester);
      await tester.tap(find.byKey(const Key('cal-duration-45')));
      await tester.pump();
      expect(c.read(defaultEventDurationProvider), 45);
      expect(tester.getSemantics(find.byKey(const Key('cal-duration-45'))).flagsCollection.isSelected, Tristate.isTrue);
    });

    testWidgets('chữ 200% không tràn, vùng chạm ≥ 44', (tester) async {
      await open(tester, scale: 2);
      expect(tester.takeException(), isNull);
      for (final m in calendarDurationChoices) {
        final s = tester.getSize(find.byKey(Key('cal-duration-$m')));
        expect(s.height, greaterThanOrEqualTo(44), reason: '$m');
      }
    });
  });

  testWidgets('tạo nhanh dùng thời lượng mặc định đã chọn', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = await make();
    c.read(defaultEventDurationProvider.notifier).set(90);
    final repo = FakeCalendarRepository();
    late ProviderContainer inner;
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: ProviderScope(
        overrides: [
          calendarRepositoryProvider.overrideWithValue(repo),
          clockProvider.overrideWithValue(() => DateTime(2026, 10, 26, 10, 40)),
          currentRoleProvider.overrideWith(_Role.new),
        ],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(
            body: Builder(builder: (context) {
              inner = ProviderScope.containerOf(context);
              inner.listen(calendarProvider, (_, _) {});
              return TextButton(onPressed: () => showQuickEvent(context, day: DateTime(2026, 10, 26)), child: const Text('Mở'));
            }),
          ),
        ),
      ),
    ));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.text('Mở'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'Họp 3pm mai');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    final cal = inner.read(calendarProvider).value!;
    final e = cal.events.firstWhere((e) => e.title == 'Họp');
    expect(e.endIn('Asia/Ho_Chi_Minh').difference(e.startIn('Asia/Ho_Chi_Minh')), const Duration(minutes: 90));
  });
}
