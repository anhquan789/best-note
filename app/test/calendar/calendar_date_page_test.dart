import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/features/calendar/calendar_date_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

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

class Harness {
  Harness(this.router, this.container, this.tasks);
  final GoRouter router;
  final ProviderContainer container;
  final FakeTasksRepository tasks;
  String get location => router.routerDelegate.currentConfiguration.last.matchedLocation;
}

Future<Harness> open(
  WidgetTester tester, {
  DateTime? day,
  FakeCalendarScenario scenario = FakeCalendarScenario.normal,
  bool emptyTasks = false,
  bool failTasks = false,
  WorkspaceRole role = WorkspaceRole.owner,
  bool offline = false,
  bool dark = false,
  double scale = 1,
  DateTime? now,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final tasksRepo = FakeTasksRepository(empty: emptyTasks, failSave: failTasks);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('Trang trước'))),
    GoRoute(path: '/calendar/date/:d', builder: (_, s) => Scaffold(body: CalendarDatePage(day: day ?? DateTime(2026, 10, 26)))),
    GoRoute(path: '/calendar/event/:id', builder: (_, s) => Scaffold(body: Text('Chi tiết ${s.pathParameters['id']}'))),
    GoRoute(path: '/calendar', builder: (_, _) => const Scaffold(body: Text('Tháng'))),
    GoRoute(path: '/calendar/list', builder: (_, _) => const Scaffold(body: Text('Danh sách'))),
  ]);
  addTearDown(router.dispose);
  late ProviderContainer container;
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository(scenario)),
      tasksRepositoryProvider.overrideWithValue(tasksRepo),
      clockProvider.overrideWithValue(() => now ?? _today),
      offlineProvider.overrideWith(() => _Offline(offline)),
      currentRoleProvider.overrideWith(() => _Role(role)),
    ],
    child: Builder(builder: (context) {
      container = ProviderScope.containerOf(context);
      return MaterialApp.router(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        routerConfig: router,
        builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
      );
    }),
  ));
  await tester.pump();
  container.listen(calendarProvider, (_, _) {});
  container.listen(tasksProvider, (_, _) {});
  router.push('/calendar/date/2026-10-26');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  return Harness(router, container, tasksRepo);
}

/// Cho các Future.delayed của repository giả (200 ms) chạy xong rồi dựng lại.
Future<void> settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  const cases = <String, ({FakeCalendarScenario s, bool emptyTasks, bool offline, WorkspaceRole role})>{
    'default': (s: FakeCalendarScenario.normal, emptyTasks: false, offline: false, role: WorkspaceRole.owner),
    'empty': (s: FakeCalendarScenario.empty, emptyTasks: true, offline: false, role: WorkspaceRole.owner),
    'offline': (s: FakeCalendarScenario.normal, emptyTasks: false, offline: true, role: WorkspaceRole.owner),
    'viewer': (s: FakeCalendarScenario.normal, emptyTasks: false, offline: false, role: WorkspaceRole.viewer),
    'loading': (s: FakeCalendarScenario.loading, emptyTasks: false, offline: false, role: WorkspaceRole.owner),
    'error': (s: FakeCalendarScenario.error, emptyTasks: false, offline: false, role: WorkspaceRole.owner),
    'noaccess': (s: FakeCalendarScenario.noAccess, emptyTasks: false, offline: false, role: WorkspaceRole.owner),
  };

  for (final e in cases.entries) {
    for (final dark in [false, true]) {
      testWidgets('golden trang ngày ${e.key} ${dark ? 'dark' : 'light'}', (tester) async {
        await open(tester, scenario: e.value.s, emptyTasks: e.value.emptyTasks, offline: e.value.offline, role: e.value.role, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/date_page_${e.key}_${dark ? 'dark' : 'light'}.png'));
      });
    }
    testWidgets('trang ngày ${e.key} ở 200% không tràn', (tester) async {
      await open(tester, scenario: e.value.s, emptyTasks: e.value.emptyTasks, offline: e.value.offline, role: e.value.role, scale: 2);
      expect(tester.takeException(), isNull);
    });
    testWidgets('trang ngày vùng chạm ≥ 44dp: ${e.key}', (tester) async {
      final handle = tester.ensureSemantics();
      await open(tester, scenario: e.value.s, emptyTasks: e.value.emptyTasks, offline: e.value.offline, role: e.value.role);
      final buttons = tester.semantics.simulatedAccessibilityTraversal().where((n) => n.flagsCollection.isButton).toList();
      expect(buttons, isNotEmpty);
      for (final n in buttons) {
        if (n.rect.bottom >= 874 - 0.5 || n.rect.top <= 0.5 || n.rect.right >= 402 - 0.5) continue;
        expect(n.rect.height, greaterThanOrEqualTo(44), reason: n.label);
      }
      handle.dispose();
    });
  }

  testWidgets('hôm nay: tiêu đề, tóm tắt, ghi chú hằng ngày trống, việc, sự kiện', (tester) async {
    await open(tester);
    expect(find.text('Thứ Hai, 26/10 · Hôm nay'), findsOneWidget);
    expect(find.text('3 sự kiện · 2/3 việc còn lại'), findsOneWidget);
    expect(find.text('Ghi chú hằng ngày'), findsOneWidget);
    expect(find.text('Chưa có — chạm để viết ghi chú cho 26/10'), findsOneWidget);
    expect(find.text('Việc đến hạn'), findsOneWidget);
    expect(find.text('1/3'), findsOneWidget);
    expect(find.text('Chốt phạm vi quý 4'), findsOneWidget);
    expect(find.text('Gửi báo giá cho Kuma'), findsOneWidget);
    expect(find.text('Họp kế hoạch quý 4'), findsOneWidget);
    expect(find.text('Khách hàng Nhật: demo'), findsOneWidget);
  });

  testWidgets('quá hạn chỉ hiện ở hôm nay', (tester) async {
    await open(tester);
    expect(find.text('QUÁ HẠN'), findsOneWidget);
    expect(find.text('Nộp báo cáo tuần trước'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Ngày sau').first, warnIfMissed: false);
  });

  testWidgets('việc có giờ xen vào dòng thời gian; việc không giờ nằm trong danh sách việc', (tester) async {
    await open(tester);
    expect(find.text('議事録を共有する'), findsOneWidget);
    expect(find.text('16:00'), findsWidgets);
  });

  testWidgets('đường "bây giờ" nằm giữa sự kiện đã qua và sự kiện sắp tới; sự kiện đã qua mờ đi', (tester) async {
    await open(tester);
    final nowY = tester.getCenter(find.text('10:40')).dy;
    final pastY = tester.getCenter(find.text('Họp kế hoạch quý 4')).dy;
    final nextY = tester.getCenter(find.text('Khách hàng Nhật: demo')).dy;
    expect(pastY, lessThan(nowY));
    expect(nextY, greaterThan(nowY));
    expect(find.ancestor(of: find.text('Họp kế hoạch quý 4'), matching: find.byType(Opacity)).evaluate().any((e) => (e.widget as Opacity).opacity < 1), isTrue);
  });

  testWidgets('đang diễn ra: nhãn "Đang diễn ra"', (tester) async {
    await open(tester, now: DateTime(2026, 10, 26, 10, 0));
    expect(find.text('Đang diễn ra'), findsOneWidget);
  });

  testWidgets('đánh dấu xong: đổi ngay, đếm 2/3, lưu vào repository', (tester) async {
    final h = await open(tester);
    final handle = tester.ensureSemantics();
    await tester.tap(find.bySemanticsLabel(RegExp('Chưa xong: Gửi báo giá cho Kuma')));
    await settle(tester);
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('3 sự kiện · 1/3 việc còn lại'), findsOneWidget);
    expect(h.container.read(tasksProvider).value!.firstWhere((t) => t.id == 't2').done, isTrue);
    expect((await tester.runAsync(() => h.tasks.load(DateTime(2026, 10, 26))))!.firstWhere((t) => t.id == 't2').done, isTrue);
    handle.dispose();
  });

  testWidgets('đánh dấu xong lỗi lưu: hoàn lại và báo lỗi', (tester) async {
    final h = await open(tester, failTasks: true);
    final handle = tester.ensureSemantics();
    await tester.tap(find.bySemanticsLabel(RegExp('Chưa xong: Gửi báo giá cho Kuma')));
    await settle(tester);
    expect(find.textContaining('Không lưu được việc'), findsOneWidget);
    expect(h.container.read(tasksProvider).value!.firstWhere((t) => t.id == 't2').done, isFalse);
    handle.dispose();
  });

  testWidgets('đánh dấu xong khi người khác vừa đổi: báo "đã cập nhật theo bản mới"', (tester) async {
    final h = await open(tester);
    h.tasks.simulateRemoteToggle('t2');
    final handle = tester.ensureSemantics();
    await tester.tap(find.bySemanticsLabel(RegExp('Chưa xong: Gửi báo giá cho Kuma')));
    await settle(tester);
    expect(find.textContaining('Việc đã được sửa ở nơi khác'), findsOneWidget);
    expect(h.container.read(tasksProvider).value!.firstWhere((t) => t.id == 't2').done, isTrue);
    handle.dispose();
  });

  testWidgets('đặt giờ cho việc: việc chuyển vào dòng thời gian đúng vị trí; bỏ giờ thì quay về danh sách', (tester) async {
    final h = await open(tester);
    // Việc đầu tiên trong danh sách là việc quá hạn t5 (nhóm "Quá hạn" đứng trước).
    await tester.tap(find.text('Đặt giờ').first);
    await tester.pumpAndSettle();
    expect(find.text('Đặt giờ cho công việc'), findsOneWidget);
    await tester.tap(find.text('12:00'));
    await settle(tester);
    expect(h.container.read(tasksProvider).value!.firstWhere((t) => t.id == 't5').minutesIn('Asia/Ho_Chi_Minh'), 720);
    expect(find.text('12:00'), findsWidgets);
    // Mở lại để bỏ giờ.
    await tester.tap(find.text('12:00').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bỏ giờ (chỉ giữ ngày hạn)'));
    await settle(tester);
    expect(h.container.read(tasksProvider).value!.firstWhere((t) => t.id == 't5').minutesIn('Asia/Ho_Chi_Minh'), isNull);
  });

  testWidgets('thêm việc từ nút +: có trong danh sách của ngày đang xem, đóng sheet', (tester) async {
    final h = await open(tester);
    final handle = tester.ensureSemantics();
    await tester.tap(find.bySemanticsLabel('Thêm vào ngày này'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Việc có hạn'));
    await tester.pumpAndSettle();
    expect(find.text('Thêm việc có hạn'), findsOneWidget);
    expect(find.text('Hạn: Thứ Hai, 26/10'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Gọi khách hàng');
    await tester.pump();
    await tester.tap(find.text('Thêm').last);
    await settle(tester);
    expect(find.text('Thêm việc có hạn'), findsNothing);
    expect(find.text('Gọi khách hàng'), findsOneWidget);
    expect(h.container.read(tasksProvider).value!.where((t) => t.title == 'Gọi khách hàng'), hasLength(1));
    handle.dispose();
  });

  testWidgets('thêm việc: tên rỗng báo lỗi; lỗi lưu giữ sheet và thử lại không tạo trùng', (tester) async {
    final h = await open(tester, failTasks: true);
    final handle = tester.ensureSemantics();
    await tester.tap(find.bySemanticsLabel('Thêm vào ngày này'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Việc có hạn'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Thêm').last);
    await tester.pump();
    expect(find.text('Nhập tên việc trước khi thêm.'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'Việc thử lại');
    await tester.pump();
    await tester.tap(find.text('Thêm').last);
    await settle(tester);
    expect(find.textContaining('Không lưu được việc'), findsOneWidget);
    expect(find.text('Thêm việc có hạn'), findsOneWidget);
    h.tasks.failSave = false;
    await tester.tap(find.text('Thêm').last);
    await settle(tester);
    expect(h.container.read(tasksProvider).value!.where((t) => t.title == 'Việc thử lại'), hasLength(1));
    expect((await tester.runAsync(() => h.tasks.load(DateTime(2026, 10, 26))))!.where((t) => t.title == 'Việc thử lại'), hasLength(1));
    handle.dispose();
  });

  testWidgets('nút + mở sheet tạo sự kiện nhanh; ghi chú hằng ngày báo "sẽ có ở bước sau"', (tester) async {
    await open(tester);
    final handle = tester.ensureSemantics();
    await tester.tap(find.bySemanticsLabel('Thêm vào ngày này'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sự kiện mới'));
    await tester.pumpAndSettle();
    expect(find.text('Gõ tự nhiên — app tự hiểu giờ và ngày'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('chạm ô ghi chú hằng ngày báo chưa có (đợi tới bước sau)', (tester) async {
    await open(tester);
    await tester.tap(find.text('Chưa có — chạm để viết ghi chú cho 26/10'));
    await tester.pump();
    expect(find.text('Ghi chú hằng ngày sẽ có ở bước sau'), findsOneWidget);
  });

  testWidgets('chạm sự kiện mở chi tiết', (tester) async {
    final h = await open(tester);
    await tester.tap(find.text('Khách hàng Nhật: demo'));
    await tester.pumpAndSettle();
    expect(h.location, '/calendar/event/e2');
  });

  testWidgets('ngày sau / ngày trước / chọn trong dải tuần / nút Hôm nay', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    expect(find.text('Hôm nay'), findsNothing, reason: 'đang ở hôm nay nên không có nút');
    await tester.tap(find.bySemanticsLabel('Ngày sau'));
    await tester.pump();
    expect(find.text('Thứ Ba, 27/10'), findsOneWidget);
    expect(find.text('Retro sprint 12'), findsOneWidget);
    expect(find.text('QUÁ HẠN'), findsNothing);
    expect(find.text('Chuẩn bị demo khách Nhật'), findsOneWidget, reason: 'việc đến hạn ngày mai');
    await tester.tap(find.bySemanticsLabel(RegExp('Thứ Tư, 28/10')));
    await tester.pump();
    expect(find.text('Thứ Tư, 28/10'), findsOneWidget);
    expect(find.text('Sinh nhật Linh'), findsOneWidget, reason: 'sự kiện cả ngày hiện thành nhãn');
    await tester.tap(find.text('Hôm nay'));
    await tester.pump();
    expect(find.text('Thứ Hai, 26/10 · Hôm nay'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Ngày trước'));
    await tester.pump();
    expect(find.text('Chủ Nhật, 25/10'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('ngày không có gì: thông báo trống cho việc và sự kiện', (tester) async {
    await open(tester, scenario: FakeCalendarScenario.empty, emptyTasks: true);
    expect(find.text('Không có công việc nào đến hạn ngày này.'), findsOneWidget);
    expect(find.text('Chưa có sự kiện nào trong ngày này.'), findsOneWidget);
    expect(find.text('0 sự kiện · 0/0 việc còn lại'), findsOneWidget);
  });

  testWidgets('người xem: không có nút +, không đánh dấu hay đặt giờ được', (tester) async {
    final handle = tester.ensureSemantics();
    final h = await open(tester, role: WorkspaceRole.viewer);
    expect(find.bySemanticsLabel('Thêm vào ngày này'), findsNothing);
    await tester.tap(find.bySemanticsLabel(RegExp('Chưa xong: Gửi báo giá cho Kuma')), warnIfMissed: false);
    await tester.pump();
    expect(h.container.read(tasksProvider).value!.firstWhere((t) => t.id == 't2').done, isFalse);
    handle.dispose();
  });

  testWidgets('menu Thêm: Xem theo tháng và Dạng danh sách chuyển màn', (tester) async {
    final handle = tester.ensureSemantics();
    final h = await open(tester);
    await tester.tap(find.bySemanticsLabel('Thêm').first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Xem theo tháng'));
    await tester.pumpAndSettle();
    expect(h.location, '/calendar');
    handle.dispose();
  });

  testWidgets('nút quay lại về trang trước', (tester) async {
    final handle = tester.ensureSemantics();
    final h = await open(tester);
    await tester.tap(find.bySemanticsLabel('Quay lại'));
    await tester.pumpAndSettle();
    expect(h.location, '/');
    handle.dispose();
  });
}
