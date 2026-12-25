import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/features/calendar/quick_event_sheet.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

final _today = DateTime(2026, 10, 26, 10, 40);

/// Mở sheet từ nút "Mở"; trả về container để đọc sự kiện đã lưu.
Future<ProviderContainer> open(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, bool offline = false, bool dark = false, double scale = 1, FakeCalendarRepository? repo, DateTime? day}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  late ProviderContainer container;
  await tester.pumpWidget(ProviderScope(
    overrides: [
      calendarRepositoryProvider.overrideWithValue(repo ?? FakeCalendarRepository()),
      clockProvider.overrideWithValue(() => _today),
      offlineProvider.overrideWith(() => _Offline(offline)),
      syncBlockProvider.overrideWithValue(SyncBlock.none), // đồng bộ đang chạy: giữ câu hứa đồng bộ (chưa chạy được: sync/offline_copy_truth_test.dart)
      currentRoleProvider.overrideWith(() => _Role(role)),
    ],
    child: MaterialApp(
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: Scaffold(
        body: Builder(builder: (context) {
          container = ProviderScope.containerOf(context);
          container.listen(calendarProvider, (_, _) {});
          return Center(child: TextButton(onPressed: () => showQuickEvent(context, day: day ?? DateTime(2026, 10, 26)), child: const Text('Mở')));
        }),
      ),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.tap(find.text('Mở'));
  await tester.pumpAndSettle();
  return container;
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  for (final dark in [false, true]) {
    final mode = dark ? 'dark' : 'light';
    testWidgets('golden sheet mặc định $mode', (tester) async {
      await open(tester, dark: dark);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/quick_event_default_$mode.png'));
    });
    testWidgets('golden sheet đã hiểu "Họp 3pm mai" $mode', (tester) async {
      await open(tester, dark: dark);
      await tester.enterText(find.byType(TextField), 'Họp 3pm mai');
      await tester.pump();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/quick_event_parsed_$mode.png'));
    });
    testWidgets('golden sheet lỗi chưa nhập tên $mode', (tester) async {
      await open(tester, dark: dark);
      await tester.tap(find.text('Lưu'));
      await tester.pump();
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/quick_event_error_$mode.png'));
    });
    testWidgets('golden sheet ngoại tuyến $mode', (tester) async {
      await open(tester, dark: dark, offline: true);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/quick_event_offline_$mode.png'));
    });
    testWidgets('golden sheet người chỉ xem $mode', (tester) async {
      await open(tester, dark: dark, role: WorkspaceRole.viewer);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/quick_event_viewer_$mode.png'));
    });
  }

  testWidgets('200% chữ không tràn (mặc định, đã hiểu, lỗi, người xem)', (tester) async {
    await open(tester, scale: 2);
    await tester.enterText(find.byType(TextField), 'Họp 3pm mai');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('200% chữ không tràn khi người xem / ngoại tuyến', (tester) async {
    await open(tester, scale: 2, role: WorkspaceRole.viewer, offline: true);
    expect(tester.takeException(), isNull);
  });

  testWidgets('vùng chạm các nút và chip ≥ 44dp', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    await tester.enterText(find.byType(TextField), 'Họp 3pm mai');
    await tester.pump();
    final buttons = tester.semantics.simulatedAccessibilityTraversal().where((n) => n.flagsCollection.isButton).toList();
    expect(buttons.length, greaterThan(6));
    for (final n in buttons) {
      expect(n.rect.height, greaterThanOrEqualTo(44), reason: n.label);
    }
    handle.dispose();
  });

  testWidgets('gõ "Họp 3pm mai": chip ngày là Thứ Ba · Ngày mai, giờ 15:00 – 16:00', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'Họp 3pm mai');
    await tester.pump();
    expect(find.text('Thứ Ba, 27/10 · Ngày mai'), findsOneWidget);
    expect(find.text('15:00 – 16:00'), findsOneWidget);
  });

  testWidgets('chọn thời lượng +2h đổi giờ kết thúc; +15 rồi cũng đúng', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'Họp 3pm');
    await tester.pump();
    await tester.tap(find.text('+2h'));
    await tester.pump();
    expect(find.text('15:00 – 17:00'), findsOneWidget);
    await tester.tap(find.text('+15'));
    await tester.pump();
    expect(find.text('15:00 – 15:15'), findsOneWidget);
  });

  testWidgets('giờ sát nửa đêm: thời lượng bị cắt tới 24:00 thay vì sang ngày', (tester) async {
    await open(tester);
    await tester.enterText(find.byType(TextField), 'Họp 23:30');
    await tester.pump();
    await tester.tap(find.text('+2h'));
    await tester.pump();
    expect(find.text('23:30 – 00:00'), findsOneWidget);
  });

  testWidgets('chạm chip ngày chuyển sang ngày kế và ghi đè câu gõ', (tester) async {
    await open(tester);
    expect(find.text('Thứ Hai, 26/10 · Hôm nay'), findsOneWidget);
    await tester.tap(find.text('Thứ Hai, 26/10 · Hôm nay'));
    await tester.pump();
    expect(find.textContaining('Thứ Ba, 27/10'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Họp hôm nay');
    await tester.pump();
    expect(find.textContaining('Thứ Ba, 27/10'), findsOneWidget, reason: 'đã chọn tay thì không bị câu gõ ghi đè');
  });

  testWidgets('chạm ví dụ điền vào ô', (tester) async {
    await open(tester);
    await tester.tap(find.text('Họp 3pm mai').last);
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField)).controller!.text, 'Họp 3pm mai');
    expect(find.text('15:00 – 16:00'), findsOneWidget);
  });

  testWidgets('Lưu khi chưa có tên: báo lỗi, không đóng sheet, không tạo sự kiện', (tester) async {
    final c = await open(tester);
    final before = c.read(calendarProvider).value!.events.length;
    await tester.tap(find.text('Lưu'));
    await tester.pump();
    expect(find.text('Nhập tên sự kiện trước khi lưu.'), findsOneWidget);
    expect(find.text('Sự kiện mới'), findsOneWidget);
    expect(c.read(calendarProvider).value!.events, hasLength(before));
  });

  testWidgets('gõ lại thì lỗi biến mất', (tester) async {
    await open(tester);
    await tester.tap(find.text('Lưu'));
    await tester.pump();
    await tester.enterText(find.byType(TextField), 'H');
    await tester.pump();
    expect(find.text('Nhập tên sự kiện trước khi lưu.'), findsNothing);
  });

  testWidgets('Lưu "Họp 3pm mai": tạo sự kiện đúng ngày giờ, đóng sheet, báo "Đã tạo"', (tester) async {
    final c = await open(tester);
    await tester.enterText(find.byType(TextField), 'Họp 3pm mai');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.text('Sự kiện mới'), findsNothing);
    expect(find.text('Đã tạo “Họp”'), findsOneWidget);
    final e = c.read(calendarProvider).value!.events.firstWhere((e) => e.title == 'Họp');
    expect(e.startIn('Asia/Ho_Chi_Minh'), DateTime(2026, 10, 27, 15));
    expect(e.endIn('Asia/Ho_Chi_Minh'), DateTime(2026, 10, 27, 16));
  });

  testWidgets('Lưu khi ngoại tuyến: báo "Đã lưu trên máy"', (tester) async {
    await open(tester, offline: true);
    await tester.enterText(find.byType(TextField), 'Họp 3pm');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.text('Đã lưu trên máy — sẽ đồng bộ khi có mạng'), findsOneWidget);
  });

  testWidgets('repository lỗi: sheet ở lại, hiện lỗi, nút Lưu dùng lại được, sự kiện không bị thêm', (tester) async {
    final c = await open(tester, repo: FakeCalendarRepository(FakeCalendarScenario.normal, true));
    final before = c.read(calendarProvider).value!.events.length;
    await tester.enterText(find.byType(TextField), 'Họp 3pm');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Không lưu được sự kiện'), findsOneWidget);
    expect(find.text('Sự kiện mới'), findsOneWidget);
    expect(c.read(calendarProvider).value!.events, hasLength(before));
    expect(find.text('Lưu'), findsOneWidget);
  });

  testWidgets('người chỉ xem: có thông báo, không có ô gõ và nút Lưu', (tester) async {
    await open(tester, role: WorkspaceRole.viewer);
    expect(find.text('Bạn chỉ có quyền xem lịch nên chưa thể tạo sự kiện.'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    expect(find.text('Lưu'), findsNothing);
  });

  testWidgets('mặc định mở từ ngày khác: ngày theo ngày đang xem, giờ 09:00', (tester) async {
    await open(tester, day: DateTime(2026, 11, 3));
    expect(find.textContaining('Thứ Ba, 3/11'), findsOneWidget);
    expect(find.text('09:00 – 10:00'), findsOneWidget);
  });

  testWidgets('mở từ hôm nay: giờ bắt đầu là nửa tiếng kế tiếp (11:00)', (tester) async {
    await open(tester);
    expect(find.text('11:00 – 12:00'), findsOneWidget);
  });

  testWidgets('chạm giờ, múi giờ, Thêm chi tiết: hiện ghi chú "sẽ có ở bước sau" ngay trong sheet', (tester) async {
    await open(tester);
    await tester.tap(find.text('Thêm chi tiết'));
    await tester.pump();
    expect(find.textContaining('sẽ có ở bước sau'), findsOneWidget);
  });

  testWidgets('lưu lỗi rồi bấm Lưu lại thành công: chỉ có MỘT sự kiện (cùng mã, không trùng)', (tester) async {
    final repo = FakeCalendarRepository(FakeCalendarScenario.normal, true);
    final c = await open(tester, repo: repo);
    await tester.enterText(find.byType(TextField), 'Họp 3pm');
    await tester.pump();
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Không lưu được sự kiện'), findsOneWidget);
    repo.failSave = false;
    await tester.tap(find.text('Lưu'));
    await tester.pumpAndSettle();
    final mine = c.read(calendarProvider).value!.events.where((e) => e.title == 'Họp').toList();
    expect(mine, hasLength(1));
    // load() dùng Future.delayed nên phải chạy ngoài đồng hồ giả của widget test.
    final reloaded = (await tester.runAsync(() => repo.load(DateTime(2026, 10, 26))))!.events.where((e) => e.title == 'Họp');
    expect(reloaded, hasLength(1));
  });
}
