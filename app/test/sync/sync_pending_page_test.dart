import 'dart:async';

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/features/sync/sync_pending_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

OutboxOp op(String id, String entity, OutboxKind kind, String payload, {int attempts = 0}) =>
    OutboxOp(opId: id, entity: entity, entityId: id, kind: kind, payload: payload, baseRevision: 1, createdAt: DateTime.utc(2026, 11, 20), attempts: attempts);

final items = [
  op('1', 'note', OutboxKind.update, '{"title":"Họp kế hoạch quý 4"}', attempts: 2),
  op('2', 'event', OutboxKind.update, '{"title":"Retro sprint 13"}'),
  op('3', 'task', OutboxKind.create, '{"title":"Gửi báo giá cho Kuma"}'),
];

Future<int> pump(
  WidgetTester tester, {
  SyncStatus status = const SyncStatus(mode: SyncMode.pending, pending: 3),
  List<OutboxOp>? queue,
  bool loading = false,
  Object? error,
  bool dark = false,
  double scale = 1,
}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  var syncs = 0;
  final c = ProviderContainer(overrides: [
    syncBlockProvider.overrideWithValue(SyncBlock.none),
    syncStatusProvider.overrideWith((ref) => loading ? StreamController<SyncStatus>().stream : (error != null ? Stream<SyncStatus>.error(error) : Stream.value(status))),
    syncQueueProvider.overrideWith((ref) async => queue ?? items),
    syncNowActionProvider.overrideWithValue(() async => syncs++),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    key: UniqueKey(),
    container: c,
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: const Scaffold(body: SyncPendingPage()),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  // đọc số lần đồng bộ qua closure
  return syncs;
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  testWidgets('chờ gửi: tiêu đề, số lớn, từng thay đổi kèm mô tả và số lần đã thử, dòng mạng "Có mạng"', (tester) async {
    await pump(tester);
    expect(find.text('Thay đổi chưa đồng bộ'), findsOneWidget);
    expect(find.text('3 thay đổi chờ gửi'), findsOneWidget);
    expect(find.text('Họp kế hoạch quý 4'), findsOneWidget);
    expect(find.text('Sửa ghi chú · đã thử 2 lần'), findsOneWidget);
    expect(find.text('Sửa sự kiện'), findsOneWidget);
    expect(find.text('Tạo việc'), findsOneWidget);
    expect(find.text('Có mạng — tự đồng bộ'), findsOneWidget);
    expect(find.byKey(const ValueKey('sp-count')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const ValueKey('sp-count')), matching: find.text('3')), findsOneWidget);
  });

  testWidgets('ngoại tuyến: tiêu đề chờ mạng, dòng mạng nói thao tác nằm trong hàng đợi, nút đồng bộ bị khóa', (tester) async {
    await pump(tester, status: const SyncStatus(mode: SyncMode.offline, pending: 3));
    expect(find.text('3 thay đổi đang chờ mạng'), findsOneWidget);
    expect(find.text('Ngoại tuyến — thay đổi nằm trong hàng đợi'), findsOneWidget);
    expect(find.text('Chờ có mạng'), findsOneWidget);
  });

  testWidgets('bấm "Đồng bộ ngay" gọi hành động đồng bộ', (tester) async {
    final calls = <int>[];
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer(overrides: [
    syncBlockProvider.overrideWithValue(SyncBlock.none),
      syncStatusProvider.overrideWith((ref) => Stream.value(const SyncStatus(mode: SyncMode.pending, pending: 3))),
      syncQueueProvider.overrideWith((ref) async => items),
      syncNowActionProvider.overrideWithValue(() async => calls.add(1)),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: SyncPendingPage()))));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Đồng bộ ngay'));
    await tester.pump();
    expect(calls, hasLength(1));
  });

  testWidgets('ngoại tuyến: bấm nút "Chờ có mạng" không gọi đồng bộ', (tester) async {
    final calls = <int>[];
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer(overrides: [
    syncBlockProvider.overrideWithValue(SyncBlock.none),
      syncStatusProvider.overrideWith((ref) => Stream.value(const SyncStatus(mode: SyncMode.offline, pending: 3))),
      syncQueueProvider.overrideWith((ref) async => items),
      syncNowActionProvider.overrideWithValue(() async => calls.add(1)),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: SyncPendingPage()))));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.tap(find.text('Chờ có mạng'));
    await tester.pump();
    expect(calls, isEmpty);
  });

  testWidgets('đang gửi: tiêu đề "Đang gửi…", thanh tiến trình không xác định, nhãn mục "Đang gửi"', (tester) async {
    await pump(tester, status: const SyncStatus(mode: SyncMode.syncing, pending: 3));
    expect(find.text('Đang gửi…'), findsWidgets);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);
    expect(find.text('Đang gửi'), findsWidgets);
  });

  testWidgets('lỗi: "Chưa gửi được", nhãn "Lỗi · sẽ thử lại", nút "Thử lại"', (tester) async {
    await pump(tester, status: const SyncStatus(mode: SyncMode.error, pending: 3));
    expect(find.text('Chưa gửi được'), findsOneWidget);
    expect(find.text('Lỗi · sẽ thử lại'), findsWidgets);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('trống: "Mọi thay đổi đã được gửi", không có danh sách và không có nút đồng bộ', (tester) async {
    await pump(tester, status: const SyncStatus(mode: SyncMode.synced), queue: const []);
    expect(find.text('Mọi thay đổi đã được gửi'), findsOneWidget);
    expect(find.text('Đồng bộ ngay'), findsNothing);
    expect(find.textContaining('hết pin'), findsOneWidget, reason: 'vẫn có chú thích thay đổi được giữ trên máy');
  });

  testWidgets('đang tải / không đọc được trạng thái', (tester) async {
    await pump(tester, loading: true);
    expect(find.byKey(const ValueKey('sp-loading')), findsOneWidget);
    await pump(tester, error: StateError('x'));
    expect(find.text('Chưa đọc được hàng đợi'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });

  testWidgets('vùng chạm nút ≥ 44dp', (tester) async {
    await pump(tester);
    expect(tester.getSize(find.ancestor(of: find.text('Đồng bộ ngay'), matching: find.byType(Container)).first).height, greaterThanOrEqualTo(44));
  });

  for (final m in SyncMode.values) {
    testWidgets('${m.name} ở 200% cỡ chữ không tràn (cả tên dài)', (tester) async {
      await pump(tester, status: SyncStatus(mode: m, pending: 3), scale: 2, queue: [op('1', 'note', OutboxKind.update, '{"title":"${'Rất dài ' * 25}"}', attempts: 12), ...items]);
      expect(tester.takeException(), isNull);
    });
  }

  for (final dark in [false, true]) {
    for (final m in [SyncMode.pending, SyncMode.offline, SyncMode.synced]) {
      testWidgets('golden pending ${m.name} ${dark ? 'dark' : 'light'}', (tester) async {
        await pump(tester, status: SyncStatus(mode: m, pending: m == SyncMode.synced ? 0 : 3), queue: m == SyncMode.synced ? const [] : null, dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/sync_pending_${m.name}_${dark ? 'dark' : 'light'}.png'));
      });
    }
  }
}
