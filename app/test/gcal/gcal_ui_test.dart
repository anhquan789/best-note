import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_gcal_gateway.dart';
import 'package:best_note/data/gcal/gcal.dart';
import 'package:best_note/data/providers/gcal_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/repositories/gcal_gateway.dart';
import 'package:best_note/features/gcal/gcal_disconnect_page.dart';
import 'package:best_note/features/gcal/gcal_overlay_page.dart';
import 'package:best_note/features/gcal/gcal_page.dart';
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

final t0 = DateTime.utc(2026, 12, 10, 3);

(ProviderContainer, FakeGcalGateway) boot({bool offline = false, bool release = false}) {
  final gw = FakeGcalGateway(now: () => t0);
  final c = ProviderContainer(overrides: [
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (!release) gcalGatewayProvider.overrideWithValue(gw),
    clockProvider.overrideWithValue(() => t0),
  ]);
  addTearDown(c.dispose);
  c.listen(gcalProvider, (_, _) {});
  return (c, gw);
}

Future<void> pumpApp(WidgetTester tester, ProviderContainer c, Widget home, {double scale = 1, bool dark = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  Widget stub(String s) => Scaffold(body: Text(s));
  final router = GoRouter(initialLocation: '/x', routes: [
    GoRoute(path: '/x', builder: (_, _) => home),
    GoRoute(path: '/settings', builder: (_, _) => stub('SETTINGS')),
    GoRoute(path: '/settings/gcal', builder: (_, _) => const GcalPage()),
    GoRoute(path: '/settings/gcal/disconnect', builder: (_, _) => const GcalDisconnectPage()),
    GoRoute(path: '/calendar', builder: (_, _) => stub('CALENDAR')),
    GoRoute(path: '/calendar/google', builder: (_, _) => const GcalOverlayPage()),
  ]);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      routerConfig: router,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settle(tester);
}

Future<void> connectFirst(ProviderContainer c) => c.read(gcalProvider.notifier).connect();

void main() {
  setUpAll(loadTestFonts);

  group('SCR-GCAL-CONNECT', () {
    testWidgets('chưa kết nối: giới thiệu, quyền chỉ đọc, "App sẽ không"; Tiếp tục kết nối thì hiện tài khoản và các lịch', (tester) async {
      final (c, _) = boot();
      await pumpApp(tester, c, const GcalPage());
      expect(find.byKey(const Key('gcal-intro')), findsOneWidget);
      expect(find.text('Xem Lịch Google ngay trong app'), findsOneWidget);
      expect(find.textContaining('calendar.readonly'), findsOneWidget);
      expect(find.textContaining('Sửa, xóa hay tạo sự kiện Google'), findsOneWidget);
      expect(find.textContaining('Cho đồng đội thấy lịch của bạn'), findsOneWidget);
      await tapKey(tester, 'gcal-connect');
      expect(find.byKey(const Key('gcal-connected')), findsOneWidget);
      expect(find.text('quan@example.com'), findsOneWidget);
      for (final n in ['Cá nhân', 'Công việc', 'Gia đình']) {
        expect(find.text(n), findsOneWidget);
      }
      expect(find.textContaining('Chỉ mình bạn thấy'), findsWidgets);
      expect(c.read(gcalProvider).status, GcalStatus.connected);
    });
    testWidgets('ngoại tuyến: báo cần mạng, nút kết nối không bấm được, không gọi cổng', (tester) async {
      final (c, gw) = boot(offline: true);
      await pumpApp(tester, c, const GcalPage());
      expect(find.text('Cần mạng để kết nối.'), findsOneWidget);
      await tester.ensureVisible(find.byKey(const Key('gcal-connect')));
      await tester.tap(find.byKey(const Key('gcal-connect')), warnIfMissed: false);
      await settle(tester);
      expect(c.read(gcalProvider).status, GcalStatus.disconnected);
      expect(gw.fetchCalls, 0);
    });
    testWidgets('hủy ở màn Google: báo "Chưa kết nối", Thử lại kết nối được; Để sau về Cài đặt', (tester) async {
      final (c, gw) = boot();
      await pumpApp(tester, c, const GcalPage());
      gw.connectFailure = GcalFailure.cancelled;
      await tapKey(tester, 'gcal-connect');
      expect(find.text('Chưa kết nối Lịch Google'), findsOneWidget);
      gw.connectFailure = null;
      await tapKey(tester, 'gcal-retry');
      expect(find.byKey(const Key('gcal-connected')), findsOneWidget);
    });
    testWidgets('hủy rồi "Để sau": về Cài đặt', (tester) async {
      final (c, gw) = boot();
      await pumpApp(tester, c, const GcalPage());
      gw.connectFailure = GcalFailure.cancelled;
      await tapKey(tester, 'gcal-connect');
      await tapKey(tester, 'gcal-later');
      expect(find.text('SETTINGS'), findsOneWidget);
    });
    testWidgets('quản trị viên Google chặn: nói rõ không phải lỗi của người dùng', (tester) async {
      final (c, gw) = boot();
      await pumpApp(tester, c, const GcalPage());
      gw.connectFailure = GcalFailure.blockedByAdmin;
      await tapKey(tester, 'gcal-connect');
      expect(find.text('Tài khoản này không được phép kết nối'), findsOneWidget);
      expect(find.textContaining('Đây không phải lỗi của app hay của bạn'), findsOneWidget);
      expect(c.read(gcalProvider).status, GcalStatus.disconnected);
    });
    testWidgets('mất mạng giữa chừng và lỗi máy chủ: báo lỗi, vẫn chưa kết nối', (tester) async {
      final (c, gw) = boot();
      await pumpApp(tester, c, const GcalPage());
      gw.connectFailure = GcalFailure.server;
      await tapKey(tester, 'gcal-connect');
      expect(find.byKey(const Key('gcal-connect-failed')), findsOneWidget);
      expect(c.read(gcalProvider).status, GcalStatus.disconnected);
    });
    testWidgets('release chưa khả dụng: không có nút kết nối', (tester) async {
      final (c, _) = boot(release: true);
      await pumpApp(tester, c, const GcalPage());
      expect(find.byKey(const Key('gcal-unavailable')), findsOneWidget);
      expect(find.textContaining('chưa khả dụng'), findsWidgets);
      expect(find.byKey(const Key('gcal-connect')), findsNothing);
    });
    testWidgets('đã kết nối: bật/tắt lịch, Xem trên Lịch, Ngắt kết nối', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      await pumpApp(tester, c, const GcalPage());
      await tapKey(tester, 'gcal-cal-g-work-switch');
      expect(c.read(gcalProvider).calendars.firstWhere((x) => x.id == 'g-work').selected, isFalse);
      await tapKey(tester, 'gcal-open-calendar');
      expect(find.byKey(const Key('gcal-overlay')), findsOneWidget);
    });
    testWidgets('đã kết nối: Ngắt kết nối dẫn tới màn ngắt kết nối', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      await pumpApp(tester, c, const GcalPage());
      await tapKey(tester, 'gcal-manage-disconnect');
      expect(find.byKey(const Key('gcal-disconnect-page')), findsOneWidget);
    });
    testWidgets('chữ 200% và giao diện tối không tràn (giới thiệu, đã kết nối)', (tester) async {
      final (c, _) = boot();
      await pumpApp(tester, c, const GcalPage(), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'gcal-connect');
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-GCAL-ERROR', () {
    for (final (st, title, mark) in [
      (GcalStatus.expired, 'Phiên kết nối đã hết hạn', 'expired'),
      (GcalStatus.revoked, 'Quyền truy cập đã bị thu hồi', 'revoked'),
      (GcalStatus.error, 'Google đang gặp sự cố', 'error'),
    ]) {
      testWidgets('trạng thái $mark: nêu đúng sự cố, lịch của không gian vẫn dùng được, dữ liệu cũ còn', (tester) async {
        final (c, _) = boot();
        await connectFirst(c);
        final n = c.read(gcalProvider.notifier);
        n.debugSet(switch (st) {
          GcalStatus.expired => markExpired(c.read(gcalProvider)),
          GcalStatus.revoked => markRevoked(c.read(gcalProvider)),
          _ => markError(c.read(gcalProvider)),
        });
        await pumpApp(tester, c, const GcalPage());
        expect(find.byKey(const Key('gcal-error')), findsOneWidget);
        expect(find.text(title), findsOneWidget);
        expect(find.textContaining('Lịch và ghi chú của không gian làm việc vẫn dùng bình thường'), findsOneWidget);
        expect(c.read(gcalProvider).events, isNotEmpty);
      });
    }
    testWidgets('"Ẩn sự kiện Google có thể đã cũ" lưu vào trạng thái', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      c.read(gcalProvider.notifier).debugSet(markExpired(c.read(gcalProvider)));
      await pumpApp(tester, c, const GcalPage());
      await tapKey(tester, 'gcal-hide-stale-switch');
      expect(c.read(gcalProvider).hideStale, isTrue);
    });
    testWidgets('Kết nối lại: về connected, giữ lịch đã chọn', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      c.read(gcalProvider.notifier).toggleCalendar('g-work');
      c.read(gcalProvider.notifier).debugSet(markExpired(c.read(gcalProvider)));
      await pumpApp(tester, c, const GcalPage());
      await tapKey(tester, 'gcal-reconnect');
      expect(c.read(gcalProvider).status, GcalStatus.connected);
      expect(c.read(gcalProvider).calendars.firstWhere((x) => x.id == 'g-work').selected, isFalse);
      expect(find.byKey(const Key('gcal-connected')), findsOneWidget);
    });
    testWidgets('Kết nối lại bị hủy: vẫn ở màn lỗi, dữ liệu còn', (tester) async {
      final (c, gw) = boot();
      await connectFirst(c);
      c.read(gcalProvider.notifier).debugSet(markExpired(c.read(gcalProvider)));
      await pumpApp(tester, c, const GcalPage());
      gw.connectFailure = GcalFailure.cancelled;
      await tapKey(tester, 'gcal-reconnect');
      expect(find.byKey(const Key('gcal-error')), findsOneWidget);
      expect(c.read(gcalProvider).events, isNotEmpty);
    });
    testWidgets('ngoại tuyến: Kết nối lại không bấm được, có ghi chú cần mạng', (tester) async {
      final (c, gw) = boot(offline: true);
      c.read(gcalProvider.notifier).debugSet(markExpired(connected(account: GcalAccount(email: 'a@b.c', connectedAtUtc: t0), calendars: FakeGcalGateway.calendars, events: const [], nowUtc: t0)));
      await pumpApp(tester, c, const GcalPage());
      expect(find.text('Cần mạng để kết nối lại.'), findsOneWidget);
      await tester.tap(find.byKey(const Key('gcal-reconnect')), warnIfMissed: false);
      await settle(tester);
      expect(c.read(gcalProvider).status, GcalStatus.expired);
      expect(gw.fetchCalls, 0);
    });
    testWidgets('Về Lịch và "Không dùng nữa — ngắt kết nối" điều hướng đúng', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      c.read(gcalProvider.notifier).debugSet(markExpired(c.read(gcalProvider)));
      await pumpApp(tester, c, const GcalPage());
      await tapKey(tester, 'gcal-disconnect-link');
      expect(find.byKey(const Key('gcal-disconnect-page')), findsOneWidget);
    });
    testWidgets('Về Lịch', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      c.read(gcalProvider.notifier).debugSet(markExpired(c.read(gcalProvider)));
      await pumpApp(tester, c, const GcalPage());
      await tapKey(tester, 'gcal-to-calendar');
      expect(find.text('CALENDAR'), findsOneWidget);
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      c.read(gcalProvider.notifier).debugSet(markRevoked(c.read(gcalProvider)));
      await pumpApp(tester, c, const GcalPage(), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-GCAL-DISCONNECT', () {
    testWidgets('nêu rõ điều sẽ xảy ra và điều không đổi', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      await pumpApp(tester, c, const GcalDisconnectPage());
      expect(find.text('quan@example.com'), findsOneWidget);
      expect(find.text('App thu hồi quyền đã nhận từ Google'), findsOneWidget);
      expect(find.text('Xóa dữ liệu lịch Google đã lưu'), findsOneWidget);
      expect(find.text('Lớp Lịch Google biến khỏi Lịch'), findsOneWidget);
      expect(find.text('Không đổi: lịch trên Google và lịch của team'), findsOneWidget);
    });
    testWidgets('xác nhận: Hủy giữ nguyên; Ngắt kết nối xóa dữ liệu, thu hồi, về màn kết nối', (tester) async {
      final (c, gw) = boot();
      await connectFirst(c);
      await pumpApp(tester, c, const GcalDisconnectPage());
      await tapKey(tester, 'gcal-disconnect');
      expect(find.text('Ngắt kết nối Lịch Google?'), findsOneWidget);
      await tapKey(tester, 'gcal-cancel');
      expect(c.read(gcalProvider).status, GcalStatus.connected);
      await tapKey(tester, 'gcal-disconnect');
      await tapKey(tester, 'gcal-confirm-disconnect');
      expect(c.read(gcalProvider).status, GcalStatus.disconnected);
      expect(c.read(gcalProvider).events, isEmpty);
      expect(gw.revokeCalls, 1);
      expect(find.byKey(const Key('gcal-intro')), findsOneWidget);
    });
    testWidgets('ngoại tuyến: báo dữ liệu xóa ngay, thu hồi khi có mạng; đánh dấu chờ thu hồi', (tester) async {
      final (c, gw) = boot(offline: true);
      c.read(gcalProvider.notifier).debugSet(connected(account: GcalAccount(email: 'a@b.c', connectedAtUtc: t0), calendars: FakeGcalGateway.calendars, events: const [], nowUtc: t0));
      await pumpApp(tester, c, const GcalDisconnectPage());
      expect(find.textContaining('thu hồi ở Google khi có mạng'), findsOneWidget);
      await tapKey(tester, 'gcal-disconnect');
      await tapKey(tester, 'gcal-confirm-disconnect');
      expect(c.read(gcalProvider).revokePending, isTrue);
      expect(gw.revokeCalls, 0);
    });
    testWidgets('chưa kết nối: báo chưa kết nối, không có nút ngắt', (tester) async {
      final (c, _) = boot();
      await pumpApp(tester, c, const GcalDisconnectPage());
      expect(find.text('Chưa kết nối Lịch Google'), findsOneWidget);
      expect(find.byKey(const Key('gcal-disconnect')), findsNothing);
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      await pumpApp(tester, c, const GcalDisconnectPage(), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'gcal-disconnect');
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-GCAL-OVERLAY', () {
    testWidgets('liệt kê sự kiện Google (huy hiệu Google, chỉ đọc); chạm mở chi tiết KHÔNG có sửa/xóa', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      await pumpApp(tester, c, const GcalOverlayPage());
      final id = c.read(gcalProvider).events.first.id;
      expect(find.byKey(Key('gcal-ev-$id')), findsOneWidget);
      expect(find.text('Ai thấy lịch Google của bạn?'), findsOneWidget);
      await tapKey(tester, 'gcal-ev-$id');
      expect(find.byKey(const Key('gcal-ev-detail')), findsOneWidget);
      expect(find.textContaining('Chỉ đọc'), findsWidgets);
      for (final w in ['Sửa', 'Xóa', 'Chỉnh sửa']) {
        expect(find.text(w), findsNothing);
      }
    });
    testWidgets('tắt lớp Google: ẩn sự kiện, nói lớp đang tắt; bật lại thì hiện', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      await pumpApp(tester, c, const GcalOverlayPage());
      final id = c.read(gcalProvider).events.first.id;
      await tapKey(tester, 'gcal-layer-switch');
      expect(find.byKey(Key('gcal-ev-$id')), findsNothing);
      expect(find.textContaining('Lớp Google đang tắt'), findsOneWidget);
      await tapKey(tester, 'gcal-layer-switch');
      expect(find.byKey(Key('gcal-ev-$id')), findsOneWidget);
    });
    testWidgets('lịch bị bỏ chọn: sự kiện của lịch đó không hiện', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      final s = c.read(gcalProvider);
      final hidden = s.events.firstWhere((e) => e.calendarId == 'g-work');
      c.read(gcalProvider.notifier).toggleCalendar('g-work');
      await pumpApp(tester, c, const GcalOverlayPage());
      expect(find.byKey(Key('gcal-ev-${hidden.id}')), findsNothing);
    });
    testWidgets('kết nối hỏng: banner "có thể đã cũ" dẫn tới màn sự cố; "ẩn sự kiện cũ" thì danh sách ẩn', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      c.read(gcalProvider.notifier).debugSet(markExpired(c.read(gcalProvider)));
      await pumpApp(tester, c, const GcalOverlayPage());
      expect(find.byKey(const Key('gcal-stale-banner')), findsOneWidget);
      final id = c.read(gcalProvider).events.first.id;
      expect(find.byKey(Key('gcal-ev-$id')), findsOneWidget);
      c.read(gcalProvider.notifier).setHideStale(true);
      await settle(tester);
      expect(find.byKey(Key('gcal-ev-$id')), findsNothing);
      await tapKey(tester, 'gcal-stale-banner');
      expect(find.byKey(const Key('gcal-error')), findsOneWidget);
    });
    testWidgets('Làm mới nạp lại; ngoại tuyến thì báo cần mạng', (tester) async {
      final (c, gw) = boot();
      await connectFirst(c);
      final before = gw.fetchCalls;
      await pumpApp(tester, c, const GcalOverlayPage());
      await tapKey(tester, 'gcal-refresh');
      expect(gw.fetchCalls, before + 1);
    });
    testWidgets('Làm mới khi ngoại tuyến: sheet cần mạng, không gọi cổng', (tester) async {
      final (c, gw) = boot(offline: true);
      c.read(gcalProvider.notifier).debugSet(connected(account: GcalAccount(email: 'a@b.c', connectedAtUtc: t0), calendars: FakeGcalGateway.calendars, events: const [], nowUtc: t0));
      await pumpApp(tester, c, const GcalOverlayPage());
      await tapKey(tester, 'gcal-refresh');
      expect(find.byKey(const Key('neednet-title')), findsOneWidget);
      expect(gw.fetchCalls, 0);
    });
    testWidgets('Quản lý kết nối mở màn quản lý', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      await pumpApp(tester, c, const GcalOverlayPage());
      await tapKey(tester, 'gcal-manage');
      expect(find.byKey(const Key('gcal-connected')), findsOneWidget);
    });
    testWidgets('chưa kết nối: mời kết nối; release: chưa khả dụng', (tester) async {
      final (c, _) = boot();
      await pumpApp(tester, c, const GcalOverlayPage());
      await tapKey(tester, 'gcal-overlay-connect');
      expect(find.byKey(const Key('gcal-intro')), findsOneWidget);
    });
    testWidgets('release chưa khả dụng', (tester) async {
      final (c, _) = boot(release: true);
      await pumpApp(tester, c, const GcalOverlayPage());
      expect(find.byKey(const Key('gcal-unavailable')), findsOneWidget);
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      final (c, _) = boot();
      await connectFirst(c);
      await pumpApp(tester, c, const GcalOverlayPage(), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });
}
