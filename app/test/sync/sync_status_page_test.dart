import 'dart:async';

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/features/sync/sync_status_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

OutboxOp op(String id, String entity, OutboxKind kind, String payload) => OutboxOp(opId: id, entity: entity, entityId: id, kind: kind, payload: payload, baseRevision: 1, createdAt: DateTime.utc(2026, 11, 20));

final items = [
  op('1', 'note', OutboxKind.update, '{"title":"Họp kế hoạch quý 4"}'),
  op('2', 'event', OutboxKind.update, '{"title":"Retro sprint 13"}'),
  op('3', 'task', OutboxKind.create, '{"title":"Gửi báo giá cho Kuma"}'),
  op('4', 'note', OutboxKind.update, '{"title":"顧客インタビューまとめ"}'),
  op('5', 'note', OutboxKind.update, '{"deletedAt":"2026-11-20T08:00:00.000Z","deletedBy":"u1"}'),
];

class Probe {
  int syncNowCalls = 0;
}

Future<Probe> pump(
  WidgetTester tester, {
  SyncStatus status = const SyncStatus(mode: SyncMode.pending, pending: 5, conflicts: 1, rejected: 1),
  List<OutboxOp>? queue,
  bool loading = false,
  Object? error,
  bool dark = false,
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final probe = Probe();
  final c = ProviderContainer(overrides: [
    syncStatusProvider.overrideWith((ref) => loading ? StreamController<SyncStatus>().stream : (error != null ? Stream<SyncStatus>.error(error) : Stream.value(status))),
    syncQueueProvider.overrideWith((ref) async => queue ?? items),
    syncNowActionProvider.overrideWithValue(() async => probe.syncNowCalls++),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    key: UniqueKey(),
    container: c,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: const Scaffold(body: SyncStatusPage()),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return probe;
}

void main() {
  conflictNavigationTests();
  rejectedNavigationTests();
  pendingNavigationTests();
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  group('tiêu đề, nút và danh sách theo trạng thái', () {
    testWidgets('chờ gửi: tiêu đề, nút "Đồng bộ ngay", các thay đổi đang chờ có nhãn "Chờ gửi"', (tester) async {
      await pump(tester);
      expect(find.text('5 thay đổi chờ gửi'), findsOneWidget);
      expect(find.text('Đồng bộ ngay'), findsOneWidget);
      expect(find.text('Họp kế hoạch quý 4'), findsOneWidget);
      expect(find.text('Sửa ghi chú'), findsWidgets);
      expect(find.text('Tạo việc'), findsOneWidget);
      expect(find.text('Chờ gửi'), findsWidgets);
    });

    testWidgets('bấm "Đồng bộ ngay" gọi hành động đồng bộ đúng một lần', (tester) async {
      final p = await pump(tester);
      await tester.tap(find.text('Đồng bộ ngay'));
      await tester.pump();
      expect(p.syncNowCalls, 1);
    });

    testWidgets('đang đồng bộ: nút bị khóa ("Đang đồng bộ…"), nhãn mục là "Đang gửi"', (tester) async {
      final p = await pump(tester, status: const SyncStatus(mode: SyncMode.syncing, pending: 5));
      expect(find.text('Đang đồng bộ…'), findsWidgets);
      await tester.tap(find.text('Đang đồng bộ…').last, warnIfMissed: false);
      await tester.pump();
      expect(p.syncNowCalls, 0);
      expect(find.text('Đang gửi'), findsWidgets);
    });

    testWidgets('đã đồng bộ: nút "Kiểm tra lại" gọi đồng bộ; không còn mục chờ, hiện thông báo trống', (tester) async {
      final p = await pump(tester, status: SyncStatus(mode: SyncMode.synced, lastSyncedAt: DateTime.now()), queue: const []);
      expect(find.text('Đã đồng bộ'), findsOneWidget);
      expect(find.text('Không có thay đổi nào đang chờ'), findsOneWidget);
      await tester.tap(find.text('Kiểm tra lại'));
      await tester.pump();
      expect(p.syncNowCalls, 1);
    });

    testWidgets('ngoại tuyến: nút khóa "Chờ có mạng", lời giải thích nêu số thay đổi đang chờ', (tester) async {
      final p = await pump(tester, status: const SyncStatus(mode: SyncMode.offline, pending: 5));
      expect(find.text('Bạn đang ngoại tuyến'), findsOneWidget);
      expect(find.textContaining('Đang chờ 5 thay đổi'), findsOneWidget);
      await tester.tap(find.text('Chờ có mạng'), warnIfMissed: false);
      await tester.pump();
      expect(p.syncNowCalls, 0);
    });

    testWidgets('lỗi: nút "Thử lại" gọi đồng bộ; nhãn mục "Lỗi · sẽ thử lại"', (tester) async {
      final p = await pump(tester, status: const SyncStatus(mode: SyncMode.error, pending: 5));
      expect(find.text('Chưa đồng bộ được'), findsOneWidget);
      expect(find.text('Lỗi · sẽ thử lại'), findsWidgets);
      await tester.tap(find.text('Thử lại'));
      await tester.pump();
      expect(p.syncNowCalls, 1);
    });

    testWidgets('mục "Cần xem" hiện số thao tác chờ, xung đột và bị từ chối', (tester) async {
      await pump(tester, status: const SyncStatus(mode: SyncMode.pending, pending: 5, conflicts: 2, rejected: 3));
      await tester.scrollUntilVisible(find.text('Thay đổi bị từ chối'), 300, scrollable: find.byType(Scrollable).first);
      expect(find.text('Hàng đợi chưa đồng bộ'), findsOneWidget);
      expect(find.text('Xung đột cần gộp'), findsOneWidget);
      expect(find.text('Thay đổi bị từ chối'), findsOneWidget);
      expect(find.descendant(of: find.byKey(const ValueKey('sync-row-conflict')), matching: find.text('2')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const ValueKey('sync-row-rejected')), matching: find.text('3')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const ValueKey('sync-row-queue')), matching: find.text('5')), findsOneWidget);
    });

    testWidgets('dòng "Đồng bộ lần cuối" theo thời điểm đồng bộ gần nhất', (tester) async {
      await pump(tester, status: SyncStatus(mode: SyncMode.synced, lastSyncedAt: DateTime.now()), queue: const []);
      await tester.scrollUntilVisible(find.textContaining('Đồng bộ lần cuối'), 300, scrollable: find.byType(Scrollable).first);
      expect(find.text('Đồng bộ lần cuối: vừa xong'), findsOneWidget);
    });

    testWidgets('chưa từng đồng bộ: "Chưa đồng bộ lần nào"', (tester) async {
      await pump(tester);
      await tester.scrollUntilVisible(find.textContaining('Chưa đồng bộ lần nào'), 300, scrollable: find.byType(Scrollable).first);
      expect(find.text('Chưa đồng bộ lần nào'), findsOneWidget);
    });
  });

  group('trạng thái tải', () {
    testWidgets('đang tải trạng thái: hiện khung chờ, không có nút đồng bộ', (tester) async {
      await pump(tester, loading: true);
      expect(find.byKey(const ValueKey('sync-loading')), findsOneWidget);
      expect(find.text('Đồng bộ ngay'), findsNothing);
    });

    testWidgets('không đọc được trạng thái: thông báo lỗi và nút "Thử lại"', (tester) async {
      await pump(tester, error: StateError('x'));
      expect(find.text('Chưa đọc được trạng thái đồng bộ'), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });
  });

  group('trợ năng', () {
    testWidgets('vùng chạm của nút và các dòng điều hướng tối thiểu 44dp', (tester) async {
      await pump(tester);
      final btn = tester.getSize(find.ancestor(of: find.text('Đồng bộ ngay'), matching: find.byType(Container)).first);
      expect(btn.height, greaterThanOrEqualTo(44));
      await tester.scrollUntilVisible(find.text('Hàng đợi chưa đồng bộ'), 300, scrollable: find.byType(Scrollable).first);
      final row = tester.getSize(find.ancestor(of: find.text('Hàng đợi chưa đồng bộ'), matching: find.byKey(const ValueKey('sync-row-queue'))));
      expect(row.height, greaterThanOrEqualTo(44));
    });

    for (final m in SyncMode.values) {
      testWidgets('${m.name} ở 200% cỡ chữ không tràn', (tester) async {
        await pump(tester, status: SyncStatus(mode: m, pending: 5, conflicts: 1, rejected: 1), scale: 2);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('tiêu đề dài (tên ghi chú rất dài) bị cắt, không tràn', (tester) async {
      await pump(tester, queue: [op('1', 'note', OutboxKind.update, '{"title":"${'Rất dài ' * 30}"}')], scale: 2);
      expect(tester.takeException(), isNull);
    });
  });

  for (final dark in [false, true]) {
    for (final m in [SyncMode.pending, SyncMode.synced, SyncMode.offline, SyncMode.error]) {
      testWidgets('golden sync ${m.name} ${dark ? 'dark' : 'light'}', (tester) async {
        await pump(tester, status: SyncStatus(mode: m, pending: m == SyncMode.synced ? 0 : 5, conflicts: m == SyncMode.pending ? 1 : 0, rejected: m == SyncMode.pending ? 1 : 0), queue: m == SyncMode.synced ? const [] : null, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sync_${m.name}_${dark ? 'dark' : 'light'}.png'));
      });
    }
  }
}

// (điều hướng sang màn gộp)
void conflictNavigationTests() {
  testWidgets('bấm "Xung đột cần gộp" mở màn gộp của xung đột đầu tiên; không có xung đột thì không mở', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final ids in [<String>['opA', 'opB'], <String>[]]) {
      final c = ProviderContainer(overrides: [
        syncStatusProvider.overrideWith((ref) => Stream.value(SyncStatus(mode: SyncMode.pending, pending: 1, conflicts: ids.length))),
        syncQueueProvider.overrideWith((ref) async => <OutboxOp>[]),
        conflictOpIdsProvider.overrideWith((ref) async => ids),
      ]);
      addTearDown(c.dispose);
      final router = GoRouter(routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SyncStatusPage())),
        GoRoute(path: '/notes/sync/conflict/:id', builder: (_, s) => Scaffold(body: Text('GỘP ${s.pathParameters['id']}'))),
      ]);
      await tester.pumpWidget(UncontrolledProviderScope(key: UniqueKey(), container: c, child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.scrollUntilVisible(find.text('Xung đột cần gộp'), 300, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Xung đột cần gộp'));
      await tester.pumpAndSettle();
      expect(find.text('GỘP opA'), ids.isEmpty ? findsNothing : findsOneWidget, reason: '$ids');
    }
  });
}

// (điều hướng sang màn bị từ chối)
void rejectedNavigationTests() {
  testWidgets('bấm "Thay đổi bị từ chối" mở màn xử lý của thay đổi đầu tiên; không có thì không mở', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    for (final ids in [<String>['rjA', 'rjB'], <String>[]]) {
      final c = ProviderContainer(overrides: [
        syncStatusProvider.overrideWith((ref) => Stream.value(SyncStatus(mode: SyncMode.pending, pending: 1, rejected: ids.length))),
        syncQueueProvider.overrideWith((ref) async => <OutboxOp>[]),
        rejectedOpIdsProvider.overrideWith((ref) async => ids),
      ]);
      addTearDown(c.dispose);
      final router = GoRouter(routes: [
        GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SyncStatusPage())),
        GoRoute(path: '/notes/sync/rejected/:id', builder: (_, s) => Scaffold(body: Text('TỪ CHỐI ${s.pathParameters['id']}'))),
      ]);
      await tester.pumpWidget(UncontrolledProviderScope(key: UniqueKey(), container: c, child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router)));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      await tester.scrollUntilVisible(find.text('Thay đổi bị từ chối'), 300, scrollable: find.byType(Scrollable).first);
      await tester.tap(find.text('Thay đổi bị từ chối'));
      await tester.pumpAndSettle();
      expect(find.text('TỪ CHỐI rjA'), ids.isEmpty ? findsNothing : findsOneWidget, reason: '$ids');
    }
  });
}

// (điều hướng sang màn hàng đợi)
void pendingNavigationTests() {
  testWidgets('bấm "Hàng đợi chưa đồng bộ" mở màn chi tiết hàng đợi', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer(overrides: [
      syncStatusProvider.overrideWith((ref) => Stream.value(const SyncStatus(mode: SyncMode.pending, pending: 2))),
      syncQueueProvider.overrideWith((ref) async => <OutboxOp>[]),
    ]);
    addTearDown(c.dispose);
    final router = GoRouter(routes: [
      GoRoute(path: '/', builder: (_, _) => const Scaffold(body: SyncStatusPage())),
      GoRoute(path: '/notes/sync/pending', builder: (_, _) => const Scaffold(body: Text('HÀNG ĐỢI'))),
    ]);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router)));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.scrollUntilVisible(find.text('Hàng đợi chưa đồng bộ'), 300, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Hàng đợi chưa đồng bộ'));
    await tester.pumpAndSettle();
    expect(find.text('HÀNG ĐỢI'), findsOneWidget);
  });
}
