import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_open_skeleton.dart';
import 'package:best_note/core/widgets/connectivity_banner.dart';
import 'package:best_note/core/widgets/need_network_sheet.dart';
import 'package:best_note/core/widgets/offline_no_data.dart';
import 'package:best_note/data/sync/connectivity_states.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

Future<void> host(WidgetTester tester, Widget child) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  // Biểu ngữ đọc trạng thái đồng bộ: ở đây là đang chạy (giữ câu hứa đồng bộ).
  await tester.pumpWidget(ProviderScope(
    overrides: [syncBlockProvider.overrideWithValue(SyncBlock.none)],
    child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: SingleChildScrollView(child: child))),
  ));
}

/// SCR-SYNC-OFFLINE / SCR-SYNC-NEEDNET / SCR-SYNC-LOADING: các thành phần dùng chung.
void main() {
  setUpAll(loadTestFonts);
  group('ConnectivityBanner', () {
    testWidgets('none: không hiện gì', (tester) async {
      await host(tester, const ConnectivityBanner(kind: BannerKind.none));
      expect(find.byKey(const Key('connectivity-offline')), findsNothing);
      expect(find.byKey(const Key('connectivity-updating')), findsNothing);
    });
    testWidgets('offline: chữ ngoại tuyến, không có nút Chi tiết khi không có onDetails', (tester) async {
      await host(tester, const ConnectivityBanner(kind: BannerKind.offline));
      expect(find.byKey(const Key('connectivity-offline')), findsOneWidget);
      expect(find.text(vi.connectivityOfflineBanner), findsOneWidget);
      expect(find.byKey(const Key('connectivity-details')), findsNothing);
    });
    testWidgets('updating: chữ đang cập nhật; Chi tiết bấm được và đủ 44 cao', (tester) async {
      var taps = 0;
      await host(tester, ConnectivityBanner(kind: BannerKind.updating, onDetails: () => taps++));
      expect(find.text(vi.connectivityUpdatingBanner), findsOneWidget);
      expect(tester.getSize(find.byKey(const Key('connectivity-details'))).height, greaterThanOrEqualTo(44));
      await tester.tap(find.byKey(const Key('connectivity-details')));
      expect(taps, 1);
    });
    testWidgets('message thay chữ mặc định', (tester) async {
      await host(tester, const ConnectivityBanner(kind: BannerKind.offline, message: 'Riêng màn này'));
      expect(find.text('Riêng màn này'), findsOneWidget);
      expect(find.text(vi.connectivityOfflineBanner), findsNothing);
    });
  });

  group('showNeedNetworkSheet', () {
    Future<void> open(WidgetTester tester, {VoidCallback? onRetry, required List<bool> result}) async {
      await host(tester, Builder(builder: (c) => TextButton(onPressed: () async => result.add(await showNeedNetworkSheet(c, verb: 'tạo không gian', onRetry: onRetry)), child: const Text('mở'))));
      await tester.tap(find.text('mở'));
      await tester.pumpAndSettle();
    }

    testWidgets('nêu việc cần mạng; "Đã hiểu" đóng và không chạy lại', (tester) async {
      var retried = 0;
      final r = <bool>[];
      await open(tester, onRetry: () => retried++, result: r);
      expect(find.text(vi.connectivityNeedTitle('tạo không gian')), findsOneWidget);
      await tester.tap(find.byKey(const Key('neednet-ok')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('neednet-title')), findsNothing);
      expect(r, [false]);
      expect(retried, 0);
    });
    testWidgets('"Thử lại" đóng rồi chạy lại thao tác', (tester) async {
      var retried = 0;
      final r = <bool>[];
      await open(tester, onRetry: () => retried++, result: r);
      await tester.tap(find.byKey(const Key('neednet-retry')));
      await tester.pumpAndSettle();
      expect(r, [true]);
      expect(retried, 1);
    });
    testWidgets('không có onRetry thì không có nút Thử lại', (tester) async {
      await open(tester, result: <bool>[]);
      expect(find.byKey(const Key('neednet-retry')), findsNothing);
    });
  });

  group('OfflineNoData', () {
    testWidgets('nói rõ chưa có dữ liệu; nút thử lại gọi onRetry', (tester) async {
      var n = 0;
      await host(tester, OfflineNoData(onRetry: () => n++));
      expect(find.text(vi.connectivityNoDataTitle), findsOneWidget);
      await tester.tap(find.byKey(const Key('offline-no-data-retry')));
      expect(n, 1);
    });
    testWidgets('không có onRetry thì không có nút', (tester) async {
      await host(tester, const OfflineNoData());
      expect(find.byKey(const Key('offline-no-data-retry')), findsNothing);
    });
  });

  group('AppOpenSkeleton', () {
    testWidgets('lúc đầu chỉ khung xương; chờ lâu mới thêm lời giải thích lần đầu mở', (tester) async {
      await host(tester, const AppOpenSkeleton(explainAfter: Duration(milliseconds: 500)));
      expect(find.byKey(const Key('first-launch-note')), findsNothing);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.byKey(const Key('first-launch-note')), findsOneWidget);
    });
    testWidgets('bỏ đi trước hạn thì không lỗi', (tester) async {
      await host(tester, const AppOpenSkeleton(explainAfter: Duration(seconds: 5)));
      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 6));
    });
  });
}
