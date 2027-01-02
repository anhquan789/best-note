import 'dart:async';
import 'dart:convert';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/features/calendar/calendar_offline_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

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

OutboxOp op(String id, OutboxKind kind, String title, {int seq = 1, OutboxStatus status = OutboxStatus.pending, String? error, String entity = 'event', int color = 0}) => OutboxOp(
      opId: id,
      entity: entity,
      entityId: 'e-$id',
      kind: kind,
      payload: jsonEncode({'title': title, 'colorIndex': color}),
      baseRevision: 0,
      createdAt: DateTime.utc(2026, 12, 4, 6, 45),
      seq: seq,
      status: status,
      lastError: error,
    );

final threePending = [
  op('a', OutboxKind.create, 'Gửi báo giá cho Kuma', seq: 1, color: 5),
  op('b', OutboxKind.update, 'Retro sprint 13', seq: 2, color: 4),
  op('c', OutboxKind.update, 'Review thiết kế màn hình', seq: 3, color: 2),
];

var syncCalls = 0;
late GoRouter router;

/// SCR-CAL-OFFLINE: pill trạng thái, phạm vi dữ liệu đã tải, hàng đợi thay đổi lịch, tạo sự kiện ngoại tuyến, đồng bộ.
Future<void> open(
  WidgetTester tester, {
  List<OutboxOp>? queue,
  SyncMode mode = SyncMode.offline,
  bool offline = true,
  WorkspaceRole role = WorkspaceRole.owner,
  double scale = 1,
}) async {
  syncCalls = 0;
  final ops = queue ?? threePending;
  final pending = ops.where((o) => o.status == OutboxStatus.pending).length;
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('Trang gốc'))),
    GoRoute(path: '/calendar/offline', builder: (_, _) => const CalendarOfflinePage()),
    GoRoute(path: '/notes/sync/pending', builder: (_, _) => const Scaffold(body: Text('Hàng đợi đồng bộ'))),
  ], initialLocation: '/calendar/offline');
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      offlineProvider.overrideWith(() => _Offline(offline)),
      currentRoleProvider.overrideWith(() => _Role(role)),
      calendarRepositoryProvider.overrideWithValue(FakeCalendarRepository()),
      clockProvider.overrideWithValue(() => DateTime(2026, 12, 4, 10)),
      // Đồng bộ đang chạy được và đã từng thành công; trường hợp chưa bật nằm ở notes/sync_truth_test.dart.
      syncBlockProvider.overrideWithValue(SyncBlock.none),
      syncStatusProvider.overrideWith((ref) => Stream.value(SyncStatus(mode: mode, pending: pending, lastSyncedAt: DateTime.utc(2026, 12, 5), rejected: ops.where((o) => o.status == OutboxStatus.rejected).length))),
      syncQueueProvider.overrideWith((ref) async => ops),
      syncNowActionProvider.overrideWithValue(() async => syncCalls++),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      routerConfig: router,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('ngoại tuyến: tiêu đề, pill đếm thay đổi chờ, từng thay đổi kèm loại và trạng thái', (tester) async {
    await open(tester);
    expect(find.text('Lịch khi ngoại tuyến'), findsOneWidget);
    expect(find.text('Ngoại tuyến · 3 thay đổi chờ đồng bộ'), findsOneWidget);
    for (final t in ['Gửi báo giá cho Kuma', 'Retro sprint 13', 'Review thiết kế màn hình']) {
      expect(find.text(t), findsOneWidget, reason: t);
    }
    expect(find.textContaining('Tạo mới'), findsOneWidget);
    expect(find.textContaining('Đã sửa'), findsNWidgets(2));
    expect(find.text('Chờ đồng bộ'), findsNWidgets(3));
    await unmount(tester);
  });

  testWidgets('hiện phạm vi dữ liệu đã tải trên máy và nói rõ ngoài đó báo "chưa có dữ liệu"', (tester) async {
    await open(tester);
    expect(find.textContaining('Dữ liệu đã tải trên máy'), findsOneWidget);
    expect(find.textContaining('chưa có dữ liệu'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('thay đổi bị từ chối: hiện nhãn, lý do và giữ nội dung người dùng', (tester) async {
    await open(tester, queue: [
      op('a', OutboxKind.update, 'Retro sprint 13', seq: 1),
      op('c', OutboxKind.update, 'Review thiết kế màn hình', seq: 2, status: OutboxStatus.rejected, error: 'Linh Trần đã xóa sự kiện này'),
    ]);
    expect(find.text('Bị từ chối'), findsOneWidget);
    expect(find.textContaining('Không áp dụng được: Linh Trần đã xóa sự kiện này'), findsOneWidget);
    expect(find.textContaining('Nội dung bạn nhập vẫn được giữ'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('đang đồng bộ: pill "Đang đồng bộ…"', (tester) async {
    await open(tester, mode: SyncMode.syncing, offline: false);
    expect(find.text('Đang đồng bộ…'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('đã đồng bộ hết: pill xanh và danh sách trống có lời giải thích', (tester) async {
    await open(tester, queue: const [], mode: SyncMode.synced, offline: false);
    expect(find.text('Đã đồng bộ xong'), findsOneWidget);
    expect(find.text('Không có thay đổi lịch nào đang chờ.'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('chỉ hiện thay đổi của sự kiện, không hiện ghi chú', (tester) async {
    await open(tester, queue: [op('a', OutboxKind.create, 'Họp nhóm'), op('n', OutboxKind.update, 'Ghi chú riêng', entity: 'note', seq: 2)]);
    expect(find.text('Họp nhóm'), findsOneWidget);
    expect(find.text('Ghi chú riêng'), findsNothing);
    await unmount(tester);
  });

  testWidgets('người sửa được thấy nút Tạo sự kiện (ngoại tuyến) và nút mở bảng tạo nhanh', (tester) async {
    await open(tester);
    expect(find.text('Tạo sự kiện (ngoại tuyến)'), findsOneWidget);
    await tester.tap(find.text('Tạo sự kiện (ngoại tuyến)'));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Sự kiện mới'), findsOneWidget);
    await unmount(tester);
  });

  for (final r in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
    testWidgets('${r.name}: không có nút tạo, có giải thích chỉ xem', (tester) async {
      await open(tester, role: r);
      expect(find.text('Tạo sự kiện (ngoại tuyến)'), findsNothing);
      expect(find.text('Bạn chỉ có quyền xem nên không tạo được sự kiện khi ngoại tuyến.'), findsOneWidget);
      await unmount(tester);
    });
  }

  testWidgets('đang ngoại tuyến thật: nút đồng bộ chờ mạng và không gọi đồng bộ', (tester) async {
    await open(tester);
    expect(find.text('Chờ có mạng'), findsOneWidget);
    await tester.tap(find.text('Chờ có mạng'));
    await tester.pump();
    expect(syncCalls, 0);
    await unmount(tester);
  });

  testWidgets('có mạng trở lại: nút "Đồng bộ ngay" gọi đồng bộ', (tester) async {
    await open(tester, mode: SyncMode.pending, offline: false);
    await tester.tap(find.text('Đồng bộ ngay'));
    await tester.pump();
    expect(syncCalls, 1);
    await unmount(tester);
  });

  testWidgets('nút hàng đợi đồng bộ mở màn chi tiết hàng đợi', (tester) async {
    final h = tester.ensureSemantics();
    await open(tester);
    await tester.tap(find.bySemanticsLabel('Hàng đợi đồng bộ'));
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.last.matchedLocation, '/notes/sync/pending');
    h.dispose();
    await unmount(tester);
  });

  testWidgets('ở 200% không tràn (ngoại tuyến, bị từ chối, trống)', (tester) async {
    await open(tester, scale: 2);
    expect(tester.takeException(), isNull);
    await open(tester, scale: 2, queue: [op('c', OutboxKind.update, 'Review', status: OutboxStatus.rejected, error: 'Đã bị xóa')]);
    expect(tester.takeException(), isNull);
    await open(tester, scale: 2, queue: const [], mode: SyncMode.synced, offline: false);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
