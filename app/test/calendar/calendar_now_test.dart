import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/now.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/calendar_day_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Đồng hồ giả tiến được; trang đọc qua nowProvider nên phải tự cập nhật.
class FakeClock {
  FakeClock(this.now);
  DateTime now;
}

Future<void> pump(WidgetTester tester, FakeClock clock, {DateTime? initialDay}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  // ProviderScope sở hữu container: gỡ cây thì hủy hẹn giờ của nowProvider.
  await tester.pumpWidget(ProviderScope(
    overrides: [
      calendarRepositoryProvider.overrideWithValue(const FakeCalendarRepository()),
      clockProvider.overrideWithValue(() => clock.now),
      currentRoleProvider.overrideWith(_Role.new),
    ],
    child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: CalendarDayPage(initialDay: initialDay))),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('đường "bây giờ" di chuyển khi đồng hồ chạy (mỗi giờ thêm đúng một hàng giờ)', (tester) async {
    final clock = FakeClock(DateTime(2026, 10, 26, 9, 0, 0));
    await pump(tester, clock);
    final y0 = tester.getTopLeft(find.byKey(const ValueKey('now-line'))).dy;
    clock.now = DateTime(2026, 10, 26, 9, 30);
    await tester.pump(const Duration(seconds: 61));
    final y1 = tester.getTopLeft(find.byKey(const ValueKey('now-line'))).dy;
    expect(y1 - y0, closeTo(32, 1), reason: 'nửa giờ = nửa hàng giờ (64dp/giờ)');
    clock.now = DateTime(2026, 10, 26, 10, 30);
    await tester.pump(const Duration(seconds: 61));
    expect(tester.getTopLeft(find.byKey(const ValueKey('now-line'))).dy - y1, closeTo(64, 1));
  });

  testWidgets('chip "sau … phút" cập nhật theo đồng hồ', (tester) async {
    final clock = FakeClock(DateTime(2026, 10, 26, 8, 0));
    await pump(tester, clock);
    expect(find.text('sau 1 giờ'), findsOneWidget); // họp 09:00
    clock.now = DateTime(2026, 10, 26, 8, 40);
    await tester.pump(const Duration(seconds: 61));
    expect(find.text('sau 20 phút'), findsOneWidget);
  });

  testWidgets('qua nửa đêm: đang xem hôm nay thì theo sang ngày mới', (tester) async {
    final clock = FakeClock(DateTime(2026, 10, 26, 23, 59, 30));
    await pump(tester, clock);
    expect(find.text('Thứ Hai, 26/10'), findsWidgets);
    clock.now = DateTime(2026, 10, 27, 0, 0, 10);
    await tester.pump(const Duration(seconds: 31));
    expect(find.text('Thứ Ba, 27/10'), findsWidgets);
    expect(find.text('Thứ Hai, 26/10'), findsNothing);
  });

  testWidgets('qua nửa đêm: đang xem ngày khác thì giữ nguyên ngày đó', (tester) async {
    final clock = FakeClock(DateTime(2026, 10, 26, 23, 59, 30));
    await pump(tester, clock, initialDay: DateTime(2026, 10, 29));
    expect(find.text('Thứ Năm, 29/10'), findsWidgets);
    clock.now = DateTime(2026, 10, 27, 0, 0, 10);
    await tester.pump(const Duration(seconds: 31));
    expect(find.text('Thứ Năm, 29/10'), findsWidgets);
  });

  testWidgets('hủy hẹn giờ khi rời màn hình (không còn Timer treo)', (tester) async {
    final clock = FakeClock(DateTime(2026, 10, 26, 9, 0, 0));
    await pump(tester, clock);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(minutes: 5));
  });

  testWidgets('nowProvider: ở nền thì dừng, quay lại thì cập nhật ngay', (tester) async {
    final clock = FakeClock(DateTime(2026, 10, 26, 9, 0, 5));
    final c = ProviderContainer(overrides: [clockProvider.overrideWithValue(() => clock.now)]);
    c.listen(nowProvider, (_, _) {});
    expect(c.read(nowProvider), DateTime(2026, 10, 26, 9, 0, 5));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    clock.now = DateTime(2026, 10, 26, 9, 5);
    await tester.pump(const Duration(minutes: 2));
    expect(c.read(nowProvider), DateTime(2026, 10, 26, 9, 0, 5), reason: 'ở nền không cập nhật');
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    expect(c.read(nowProvider), DateTime(2026, 10, 26, 9, 5));
    c.dispose();
  });
}
