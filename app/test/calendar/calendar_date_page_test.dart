import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/daily/daily_note.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/daily_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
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
  TasksRepository? tasksOverride,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final tasksRepo = FakeTasksRepository(empty: emptyTasks, failSave: failTasks);
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('Trang trước'))),
    GoRoute(path: '/calendar/date/:d', builder: (_, s) => Scaffold(body: CalendarDatePage(day: day ?? DateTime(2026, 10, 26)))),
    GoRoute(path: '/calendar/daily/:d', builder: (_, s) => Scaffold(body: Text('Ghi chú ngày ${s.pathParameters['d']}'))),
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
      tasksRepositoryProvider.overrideWithValue(tasksOverride ?? tasksRepo),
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
    expect(h.container.read(tasksProvider).value!.tasks.firstWhere((t) => t.id == 't2').done, isTrue);
    expect((await tester.runAsync(() => h.tasks.load(today: DateTime(2026, 10, 26), from: DateTime(2026, 8, 1), to: DateTime(2026, 12, 31))))!.tasks.firstWhere((t) => t.id == 't2').done, isTrue);
    handle.dispose();
  });

  testWidgets('đánh dấu xong lỗi lưu: hoàn lại và báo lỗi', (tester) async {
    final h = await open(tester, failTasks: true);
    final handle = tester.ensureSemantics();
    await tester.tap(find.bySemanticsLabel(RegExp('Chưa xong: Gửi báo giá cho Kuma')));
    await settle(tester);
    expect(find.textContaining('Không lưu được việc'), findsOneWidget);
    expect(h.container.read(tasksProvider).value!.tasks.firstWhere((t) => t.id == 't2').done, isFalse);
    handle.dispose();
  });

  testWidgets('đánh dấu xong khi người khác vừa đổi: báo "đã cập nhật theo bản mới"', (tester) async {
    final h = await open(tester);
    h.tasks.simulateRemoteToggle('t2');
    final handle = tester.ensureSemantics();
    await tester.tap(find.bySemanticsLabel(RegExp('Chưa xong: Gửi báo giá cho Kuma')));
    await settle(tester);
    expect(find.textContaining('Việc đã được sửa ở nơi khác'), findsOneWidget);
    expect(h.container.read(tasksProvider).value!.tasks.firstWhere((t) => t.id == 't2').done, isTrue);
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
    expect(h.container.read(tasksProvider).value!.tasks.firstWhere((t) => t.id == 't5').minutesIn('Asia/Ho_Chi_Minh'), 720);
    expect(find.text('12:00'), findsWidgets);
    // Mở lại để bỏ giờ.
    await tester.tap(find.text('12:00').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Bỏ giờ (chỉ giữ ngày hạn)'));
    await settle(tester);
    expect(h.container.read(tasksProvider).value!.tasks.firstWhere((t) => t.id == 't5').minutesIn('Asia/Ho_Chi_Minh'), isNull);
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
    expect(h.container.read(tasksProvider).value!.tasks.where((t) => t.title == 'Gọi khách hàng'), hasLength(1));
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
    expect(h.container.read(tasksProvider).value!.tasks.where((t) => t.title == 'Việc thử lại'), hasLength(1));
    expect((await tester.runAsync(() => h.tasks.load(today: DateTime(2026, 10, 26), from: DateTime(2026, 8, 1), to: DateTime(2026, 12, 31))))!.tasks.where((t) => t.title == 'Việc thử lại'), hasLength(1));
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

  testWidgets('chạm ô ghi chú hằng ngày mở màn soạn của đúng ngày (Q168)', (tester) async {
    final h = await open(tester);
    await tester.tap(find.text('Chưa có — chạm để viết ghi chú cho 26/10'));
    await tester.pumpAndSettle();
    expect(h.location, '/calendar/daily/2026-10-26');
    expect(find.text('Ghi chú ngày 2026-10-26'), findsOneWidget);
  });

  testWidgets('ô ghi chú hằng ngày hiện dòng đầu của ghi chú thật (Q168)', (tester) async {
    final h = await open(tester);
    final repo = h.container.read(noteDocumentsRepositoryProvider);
    final f = repo.create(dailyDocument(id: 'daily-2026-10-26', title: 'x', text: '\nChốt báo giá cho Kuma\nDòng hai', newBlockId: () => 'b${DateTime.now().microsecondsSinceEpoch}'));
    await tester.pump(const Duration(milliseconds: 200));
    await f;
    h.container.invalidate(dailyNoteProvider('2026-10-26'));
    await settle(tester);
    expect(find.text('Chốt báo giá cho Kuma'), findsOneWidget);
    expect(find.text('Dòng hai'), findsNothing);
    expect(find.text('Chưa có — chạm để viết ghi chú cho 26/10'), findsNothing);
  });

  testWidgets('người chỉ xem: ô trống không mở được, ô có ghi chú vẫn mở để đọc (Q168)', (tester) async {
    final h = await open(tester, role: WorkspaceRole.viewer);
    await tester.tap(find.text('Chưa có — chạm để viết ghi chú cho 26/10'));
    await tester.pumpAndSettle();
    expect(h.location, '/calendar/date/2026-10-26');
    final repo = h.container.read(noteDocumentsRepositoryProvider);
    final f = repo.create(dailyDocument(id: 'daily-2026-10-26', title: 'x', text: 'Chỉ đọc', newBlockId: () => 'b1'));
    await tester.pump(const Duration(milliseconds: 200));
    await f;
    h.container.invalidate(dailyNoteProvider('2026-10-26'));
    await settle(tester);
    await tester.tap(find.text('Chỉ đọc'));
    await tester.pumpAndSettle();
    expect(h.location, '/calendar/daily/2026-10-26');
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
    expect(h.container.read(tasksProvider).value!.tasks.firstWhere((t) => t.id == 't2').done, isFalse);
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

  group('hiệu năng và khoảng tải', () {
    // 5000 việc rải trong khoảng đã tải, rất nhiều việc chưa xong đã quá hạn.
    List<DayTask> many() => [
          for (var i = 0; i < 5000; i++)
            if (i % 5 == 0)
              DayTask.timed(id: 'm$i', title: 'Việc giờ $i', dueUtc: DateTime.utc(2026, 9, 1, 3).add(Duration(days: i % 120, hours: i % 9)), tz: 'Asia/Ho_Chi_Minh')
            else
              DayTask.dated(id: 'm$i', title: 'Việc $i', dueDate: DateTime(2026, 9, 1 + i % 120)),
        ];

    testWidgets('5000 việc: chỉ mục dựng một lần, tick phút không dựng lại, số dòng việc bị giới hạn (quá hạn tối đa 20)', (tester) async {
      final h = await open(tester, tasksOverride: _BigRepo(many()));
      expect(taskIndexBuildCount, greaterThan(0));
      final builds = taskIndexBuildCount;
      final rows = find.byWidgetPredicate((w) => w is Semantics && (w.properties.label ?? '').startsWith('Chưa xong:')).evaluate().length;
      expect(rows, lessThan(80), reason: 'không dựng 5000 dòng (đang dựng $rows)');
      expect(find.textContaining('việc quá hạn khác'), findsOneWidget);
      for (var m = 1; m <= 5; m++) {
        await tester.pump(const Duration(seconds: 60));
      }
      expect(taskIndexBuildCount, builds, reason: 'tick phút không dựng lại chỉ mục việc');
      expect(h.container.read(tasksProvider).value!.tasks, hasLength(5000));
    });

    testWidgets('chỉ mục việc khớp lọc toàn bộ theo ngày của người xem (cả hai múi giờ)', (tester) async {
      final data = TasksData(tasks: many(), from: DateTime(2026, 8, 1), to: DateTime(2026, 12, 31));
      for (final tz in ['Asia/Ho_Chi_Minh', 'Asia/Tokyo', 'America/New_York']) {
        final index = TaskIndex.build(data, tz);
        for (var d = DateTime(2026, 9, 1); d.isBefore(DateTime(2026, 9, 20)); d = d.add(const Duration(days: 1))) {
          final expected = data.tasks.where((t) => DateTime(d.year, d.month, d.day) == t.dayIn(tz)).map((t) => t.id).toSet();
          expect(index.on(d).map((t) => t.id).toSet(), expected, reason: '$tz $d');
        }
      }
    });

    testWidgets('quá hạn: cũ nhất trước, giới hạn, tổng đúng; việc đã xong không tính', (tester) async {
      final tasks = [
        for (var i = 0; i < 30; i++) DayTask.dated(id: 'o$i', title: 'Quá hạn $i', dueDate: DateTime(2026, 10, 1 + (i % 20)), done: i == 3),
        DayTask.dated(id: 'today', title: 'Hôm nay', dueDate: DateTime(2026, 10, 26)),
      ];
      final index = TaskIndex.build(TasksData(tasks: tasks, from: DateTime(2026, 8, 1), to: DateTime(2026, 12, 31)), 'UTC');
      expect(index.overdueCount(DateTime(2026, 10, 26)), 29);
      final first = index.overdueBefore(DateTime(2026, 10, 26), limit: 5);
      expect(first, hasLength(5));
      expect(first.map((t) => t.dueDate!.day).toList(), [1, 1, 2, 2, 3], reason: 'tăng dần theo ngày');
      expect(first.any((t) => t.done), isFalse);
      expect(index.overdueBefore(DateTime(2026, 10, 1)), isEmpty);
    });

    test('tải theo khoảng: việc ngoài khoảng không được trả về, việc trong khoảng thì có', () async {
      final repo = FakeTasksRepository();
      final base = await repo.load(today: DateTime(2026, 10, 26), from: DateTime(2026, 8, 1), to: DateTime(2026, 12, 31));
      expect(base.tasks, hasLength(5));
      await repo.create(DayTask.dated(id: 'far', title: 'Xa', dueDate: DateTime(2027, 6, 1)));
      await repo.create(DayTask.dated(id: 'near', title: 'Gần', dueDate: DateTime(2026, 11, 3)));
      final again = await repo.load(today: DateTime(2026, 10, 26), from: DateTime(2026, 8, 1), to: DateTime(2026, 12, 31));
      expect(again.tasks.map((t) => t.id), contains('near'));
      expect(again.tasks.map((t) => t.id), isNot(contains('far')));
      expect(again.from, DateTime(2026, 8, 1));
    });
  });

  group('người chỉ đọc không thấy lệnh bấm không được (Q223)', () {
    const invite = 'Chưa có — chạm để viết ghi chú cho 26/10';
    const plain = 'Chưa có ghi chú cho 26/10';
    Semantics node(WidgetTester tester, String label) => tester.widget<Semantics>(find.byWidgetPredicate((w) => w is Semantics && w.properties.label == label).first);

    for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
      testWidgets('${role.name}: ô ghi chú trống không mời viết và không phải nút', (tester) async {
        await open(tester, role: role);
        expect(find.text(invite), findsNothing);
        expect(find.text(plain), findsOneWidget);
        expect(node(tester, plain).properties.button, isNot(isTrue));
        await tester.tap(find.text(plain));
        await tester.pump(const Duration(milliseconds: 400));
        expect(find.textContaining('Ghi chú ngày'), findsNothing);
      });

      testWidgets('${role.name}: việc chưa có giờ không hiện "Đặt giờ"; việc có giờ hiện giờ, không phải nút', (tester) async {
        await open(tester, role: role);
        expect(find.text('Đặt giờ'), findsNothing);
        expect(find.text('16:00'), findsWidgets);
        final time = find.byWidgetPredicate((w) => w is Semantics && w.properties.label == '16:00');
        expect(tester.widget<Semantics>(time.first).properties.button, isFalse);
        expect(tester.widget<Text>(find.descendant(of: time.first, matching: find.text('16:00'))).style!.color, isNot(buildTheme(Brightness.light).colorScheme.primary));
      });
    }

    testWidgets('người sửa không đổi', (tester) async {
      await open(tester, role: WorkspaceRole.editor);
      expect(find.text(invite), findsOneWidget);
      expect(node(tester, invite).properties.button, isTrue);
      expect(find.text('Đặt giờ'), findsWidgets);
    });
  });
}

class _BigRepo extends FakeTasksRepository {
  _BigRepo(this.items);
  final List<DayTask> items;

  @override
  Future<TasksData> load({required DateTime today, required DateTime from, required DateTime to}) async => TasksData(tasks: items, from: from, to: to);
}
