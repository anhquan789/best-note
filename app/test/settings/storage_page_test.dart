import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/providers/storage_providers.dart';
import 'package:best_note/data/storage/local_storage_usage.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:best_note/features/settings/storage_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

const usage = LocalStorageUsage(dbBytes: 5767168, notes: 12, trashedNotes: 3, events: 40, tasks: 7, pendingChanges: 2);

Future<void> open(WidgetTester tester, {Future<LocalStorageUsage> Function()? make, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [localStorageUsageProvider.overrideWith((ref) => make != null ? make() : Future.value(usage))],
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: const Scaffold(body: StoragePage()),
    ),
  ));
  await tester.pump();
  await tester.pump();
}

void main() {
  setUpAll(loadTestFonts);

  test('mục "Dung lượng trên máy" dẫn tới màn thật', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'storage');
    expect(item.route, '/settings/storage');
  });

  testWidgets('hiện tổng dung lượng và từng loại với số đếm', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('storage-total')), findsOneWidget);
    expect(find.text('5,5 MB'), findsOneWidget);
    for (final (k, v) in [('notes', '12'), ('trashed', '3'), ('events', '40'), ('tasks', '7'), ('pending', '2')]) {
      expect(tester.widget<Text>(find.byKey(Key('storage-$k-count'))).data, v, reason: k);
    }
  });

  testWidgets('nói rõ ảnh, tệp đính kèm và bộ nhớ đệm chưa có ở bản này (không có nút xóa giả)', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('storage-note-no-cache')), findsOneWidget);
    expect(find.textContaining('Xóa bộ nhớ đệm'), findsNothing);
  });

  testWidgets('đang tải: hiện trạng thái tải; lỗi: hiện thông báo và nút thử lại', (tester) async {
    await open(tester, make: () => Future<LocalStorageUsage>.delayed(const Duration(seconds: 5), () => usage));
    expect(find.byKey(const Key('storage-loading')), findsOneWidget);
    await tester.pump(const Duration(seconds: 6));

    await open(tester, make: () => Future<LocalStorageUsage>.error('x'));
    expect(find.byKey(const Key('storage-error')), findsOneWidget);
    expect(find.byKey(const Key('storage-retry')), findsOneWidget);
  });

  testWidgets('chữ 200% không tràn', (tester) async {
    await open(tester, scale: 2);
    expect(tester.takeException(), isNull);
  });
}
