import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_privacy_gateways.dart';
import 'package:best_note/data/privacy/remote_flags.dart';
import 'package:best_note/data/providers/privacy_center_providers.dart';
import 'package:best_note/data/providers/privacy_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/core/widgets/feature_off_notice.dart';
import 'package:best_note/features/privacy/feature_off_page.dart';
import 'package:best_note/features/privacy/privacy_crash_page.dart';
import 'package:best_note/features/privacy/privacy_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
  void setOffline(bool x) => state = x;
}

final t0 = DateTime.utc(2026, 12, 5, 9);

class Ctx {
  Ctx(this.c, this.flags, this.sink);
  final ProviderContainer c;
  final FakeRemoteFlagsGateway flags;
  final FakeCrashSink sink;
}

Future<Ctx> boot({bool offline = false, bool consent = false, bool crash = false, Set<String> off = const {}, bool release = false}) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final gw = FakeRemoteFlagsGateway(RemoteFlags(disabledFeatures: off));
  final sink = FakeCrashSink();
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    offlineProvider.overrideWith(() => _Offline(false)),
    releaseModeProvider.overrideWithValue(release),
    clockProvider.overrideWithValue(() => t0),
    if (!release) ...[remoteFlagsGatewayProvider.overrideWithValue(gw), crashSinkProvider.overrideWithValue(sink)],
  ]);
  addTearDown(c.dispose);
  c.listen(remoteFlagsProvider, (_, _) {});
  c.listen(crashReportsProvider, (_, _) {});
  if (consent) c.read(privacyProvider.notifier).choose(shareUsage: true, crashReports: crash);
  if (off.isNotEmpty) await c.read(remoteFlagsProvider.notifier).refresh();
  if (offline) (c.read(offlineProvider.notifier) as _Offline).setOffline(true);
  return Ctx(c, gw, sink);
}

Future<void> pumpApp(WidgetTester tester, ProviderContainer c, Widget home, {double scale = 1, bool dark = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  Widget stub(String s) => Scaffold(body: Text(s));
  final router = GoRouter(initialLocation: '/x', routes: [
    GoRoute(path: '/x', builder: (_, _) => home),
    GoRoute(path: '/settings', builder: (_, _) => stub('SETTINGS')),
    GoRoute(path: '/settings/usage', builder: (_, _) => stub('USAGE')),
    GoRoute(path: '/settings/privacy', builder: (_, _) => const PrivacyPage()),
    GoRoute(path: '/settings/privacy/crash', builder: (_, _) => const PrivacyCrashPage()),
    GoRoute(path: '/settings/privacy/features', builder: (_, _) => const FeatureOffPage()),
    GoRoute(path: '/settings/gcal/disconnect', builder: (_, _) => stub('DISCONNECT')),
    GoRoute(path: '/legal', builder: (_, st) => stub('LEGAL ${st.uri.queryParameters['tab']}')),
    GoRoute(path: '/intro', builder: (_, _) => stub('INTRO')),
    GoRoute(path: '/calendar', builder: (_, _) => stub('CALENDAR')),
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

void main() {
  setUpAll(loadTestFonts);

  group('SCR-SET-PRIVACY', () {
    testWidgets('chưa chọn: nói chưa đồng ý, có các lối vào: chia sẻ dữ liệu, báo lỗi, chính sách, giới thiệu', (tester) async {
      final x = await boot();
      await pumpApp(tester, x.c, const PrivacyPage());
      expect(find.byKey(const Key('privacy-status')), findsOneWidget);
      expect(find.textContaining('Bạn chưa chọn'), findsOneWidget);
      for (final k in ['usage', 'crash', 'legal', 'intro']) {
        expect(find.byKey(Key('privacy-row-$k')), findsOneWidget, reason: k);
      }
      expect(find.byKey(const Key('privacy-row-features')), findsNothing, reason: 'không tính năng nào tắt thì không có hàng này');
    });
    testWidgets('đã đồng ý: trạng thái nói đang chia sẻ; đã từ chối: nói không chia sẻ', (tester) async {
      final x = await boot(consent: true, crash: true);
      await pumpApp(tester, x.c, const PrivacyPage());
      expect(find.textContaining('Đang chia sẻ'), findsOneWidget);
      final y = await boot();
      y.c.read(privacyProvider.notifier).choose(shareUsage: false, crashReports: false);
      await pumpApp(tester, y.c, const PrivacyPage());
      expect(find.textContaining('Không chia sẻ'), findsOneWidget);
    });
    for (final (key, expected) in [('usage', 'USAGE'), ('legal', 'LEGAL privacy'), ('intro', 'INTRO')]) {
      testWidgets('hàng "$key" dẫn tới $expected', (tester) async {
        final x = await boot();
        await pumpApp(tester, x.c, const PrivacyPage());
        await tapKey(tester, 'privacy-row-$key');
        expect(find.text(expected), findsOneWidget);
      });
    }
    testWidgets('hàng báo lỗi mở màn báo lỗi', (tester) async {
      final x = await boot();
      await pumpApp(tester, x.c, const PrivacyPage());
      await tapKey(tester, 'privacy-row-crash');
      expect(find.byKey(const Key('crash-page')), findsOneWidget);
    });
    testWidgets('có tính năng bị tắt từ xa: hiện hàng "tính năng tạm tắt" dẫn tới màn giải thích', (tester) async {
      final x = await boot(off: {'gcal'});
      await pumpApp(tester, x.c, const PrivacyPage());
      await tapKey(tester, 'privacy-row-features');
      expect(find.byKey(const Key('features-page')), findsOneWidget);
    });
    testWidgets('ngoại tuyến vẫn đọc và vào được mọi hàng; chữ 200% tối không tràn', (tester) async {
      final x = await boot(offline: true);
      await pumpApp(tester, x.c, const PrivacyPage(), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'privacy-row-crash');
      expect(find.byKey(const Key('crash-page')), findsOneWidget);
    });
  });

  group('SCR-PRIV-CRASH', () {
    testWidgets('liệt kê "Có gửi" và "Không bao giờ gửi"; nội dung ghi chú nằm ở "không bao giờ"', (tester) async {
      final x = await boot();
      await pumpApp(tester, x.c, const PrivacyCrashPage());
      expect(find.text('Có gửi'), findsOneWidget);
      expect(find.text('Không bao giờ gửi'), findsOneWidget);
      expect(find.textContaining('Nội dung ghi chú, tiêu đề, bình luận'), findsOneWidget);
      expect(find.textContaining('Email, tên, mã đăng nhập'), findsOneWidget);
    });
    testWidgets('chưa đồng ý: nói báo lỗi chỉ lưu trên máy, chưa gửi', (tester) async {
      final x = await boot();
      await pumpApp(tester, x.c, const PrivacyCrashPage());
      expect(find.byKey(const Key('crash-status')), findsOneWidget);
      expect(find.textContaining('chỉ lưu trên máy, chưa gửi'), findsOneWidget);
    });
    testWidgets('đã đồng ý và bật báo lỗi: nói sẽ gửi khi có mạng', (tester) async {
      final x = await boot(consent: true, crash: true);
      await pumpApp(tester, x.c, const PrivacyCrashPage());
      expect(find.textContaining('sẽ được gửi'), findsOneWidget);
    });
    testWidgets('người vận hành tạm dừng nhận báo lỗi: nói rõ, không hứa gửi', (tester) async {
      final x = await boot(consent: true, crash: true);
      x.flags.flags = const RemoteFlags(crashReportsKilled: true);
      await x.c.read(remoteFlagsProvider.notifier).refresh();
      await pumpApp(tester, x.c, const PrivacyCrashPage());
      expect(find.textContaining('tạm dừng nhận báo lỗi'), findsOneWidget);
    });
    testWidgets('"Chạy bộ lọc": trước lọc có nội dung/email/token, sau lọc không còn; Đặt lại', (tester) async {
      final x = await boot();
      await pumpApp(tester, x.c, const PrivacyCrashPage());
      await tapKey(tester, 'crash-run-filter');
      final before = tester.widget<Text>(find.byKey(const Key('crash-filter-before'))).data!;
      final after = tester.widget<Text>(find.byKey(const Key('crash-filter-after'))).data!;
      expect(before, contains('@'));
      for (final leak in ['@', 'Họp', 'eyJ', 'token']) {
        expect(after.contains(leak), isFalse, reason: leak);
      }
      expect(after, contains('.dart:'));
      await tapKey(tester, 'crash-filter-reset');
      expect(find.byKey(const Key('crash-filter-after')), findsNothing);
    });
    testWidgets('báo lỗi trên máy: hiện số lượng, xem một báo lỗi KHÔNG lộ thông điệp, xóa được', (tester) async {
      final x = await boot();
      x.c.read(crashReportsProvider.notifier).record(StateError('Tiêu đề: Họp ngân sách của quan@example.com'), StackTrace.fromString('#0      NoteRepo.save (package:best_note/a.dart:4:1)'));
      await pumpApp(tester, x.c, const PrivacyCrashPage());
      expect(find.byKey(const Key('crash-count')), findsOneWidget);
      expect(find.textContaining('1 báo lỗi'), findsOneWidget);
      await tapKey(tester, 'crash-view-sample');
      expect(find.byKey(const Key('crash-sample')), findsOneWidget);
      expect(find.textContaining('NoteRepo.save a.dart:4'), findsOneWidget);
      expect(find.textContaining('Họp ngân sách'), findsNothing);
      expect(find.textContaining('quan@example.com'), findsNothing);
      await tapKey(tester, 'crash-sample-close');
      await tapKey(tester, 'crash-clear');
      expect(x.c.read(crashReportsProvider), isEmpty);
      expect(find.textContaining('Chưa có báo lỗi nào'), findsOneWidget);
    });
    testWidgets('chưa có báo lỗi: nói chưa có, không có nút xem/xóa', (tester) async {
      final x = await boot();
      await pumpApp(tester, x.c, const PrivacyCrashPage());
      expect(find.textContaining('Chưa có báo lỗi nào'), findsOneWidget);
      expect(find.byKey(const Key('crash-view-sample')), findsNothing);
      expect(find.byKey(const Key('crash-clear')), findsNothing);
    });
    testWidgets('lối vào "Chia sẻ dữ liệu sử dụng" mở màn đồng ý', (tester) async {
      final x = await boot();
      await pumpApp(tester, x.c, const PrivacyCrashPage());
      await tapKey(tester, 'crash-open-usage');
      expect(find.text('USAGE'), findsOneWidget);
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      final x = await boot();
      x.c.read(crashReportsProvider.notifier).record(StateError('x'), StackTrace.fromString('#0      A.b (package:best_note/a.dart:4:1)'));
      await pumpApp(tester, x.c, const PrivacyCrashPage(), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'crash-run-filter');
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-PRIV-KILLSWITCH', () {
    testWidgets('không tính năng nào tắt: nói mọi tính năng đang bật', (tester) async {
      final x = await boot();
      await pumpApp(tester, x.c, const FeatureOffPage());
      expect(find.text('Mọi tính năng đang bật'), findsOneWidget);
      expect(find.byKey(const Key('features-off-list')), findsNothing);
    });
    testWidgets('tắt Lịch Google: liệt kê đã tắt; ghi chú và lịch vẫn dùng bình thường', (tester) async {
      final x = await boot(off: {'gcal'});
      await pumpApp(tester, x.c, const FeatureOffPage());
      expect(find.text('Tính năng tạm thời tắt'), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('features-off-list')), matching: find.text('Lịch Google')), findsOneWidget);
      final working = find.byKey(const Key('features-working-list'));
      for (final n in ['Ghi chú', 'Lịch của không gian làm việc', 'Đồng bộ']) {
        expect(find.descendant(of: working, matching: find.text(n)), findsOneWidget, reason: n);
      }
      expect(find.descendant(of: working, matching: find.text('Lịch Google')), findsNothing);
    });
    testWidgets('tắt Đồng bộ: báo dữ liệu và thay đổi đang chờ vẫn an toàn trên máy', (tester) async {
      final x = await boot(off: {'sync'});
      await pumpApp(tester, x.c, const FeatureOffPage());
      expect(find.textContaining('vẫn an toàn trên máy'), findsOneWidget);
    });
    testWidgets('Kiểm tra lại: cờ bật lại thì tính năng ra khỏi danh sách tắt', (tester) async {
      final x = await boot(off: {'gcal'});
      await pumpApp(tester, x.c, const FeatureOffPage());
      x.flags.flags = RemoteFlags.none;
      await tapKey(tester, 'features-recheck');
      expect(find.text('Mọi tính năng đang bật'), findsOneWidget);
      expect(x.c.read(featureAvailableProvider('gcal')), isTrue);
    });
    testWidgets('Kiểm tra lại lỗi mạng: giữ nguyên danh sách tắt và báo chưa kiểm tra được', (tester) async {
      final x = await boot(off: {'gcal'});
      await pumpApp(tester, x.c, const FeatureOffPage());
      x.flags.fail = true;
      await tapKey(tester, 'features-recheck');
      expect(find.byKey(const Key('features-off-list')), findsOneWidget);
      expect(find.textContaining('Chưa kiểm tra được'), findsOneWidget);
    });
    testWidgets('ngoại tuyến: Kiểm tra lại không bấm được, có ghi chú cần mạng', (tester) async {
      final x = await boot(off: {'gcal'}, offline: true);
      await pumpApp(tester, x.c, const FeatureOffPage());
      expect(find.text('Cần mạng để kiểm tra lại.'), findsOneWidget);
      final calls = x.flags.fetchCalls;
      await tester.tap(find.byKey(const Key('features-recheck')), warnIfMissed: false);
      await settle(tester);
      expect(x.flags.fetchCalls, calls);
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      final x = await boot(off: {'gcal', 'sync'});
      await pumpApp(tester, x.c, const FeatureOffPage(), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });

  group('FeatureOffNotice (dùng cho màn của tính năng bị tắt từ xa)', () {
    // Màn giả: tính năng "Lịch Google" (mã gcal) bật thì hiện nội dung, tắt thì hiện thông báo.
    Widget host() => Consumer(builder: (context, ref, _) => Scaffold(body: ref.watch(featureAvailableProvider('gcal')) ? const Text('NOIDUNG') : const FeatureOffNotice(featureName: 'Lịch Google')));

    testWidgets('bị tắt: hiện "tạm thời tắt", ghi chú và lịch vẫn dùng được, không sập', (tester) async {
      final x = await boot(off: {'gcal'});
      await pumpApp(tester, x.c, host());
      expect(find.byKey(const Key('feature-off')), findsOneWidget);
      expect(find.text('Lịch Google tạm thời tắt'), findsOneWidget);
      expect(find.textContaining('Lịch và ghi chú của không gian làm việc vẫn dùng bình thường'), findsOneWidget);
      expect(find.text('NOIDUNG'), findsNothing);
      expect(tester.takeException(), isNull);
    });
    testWidgets('đang bật: không hiện thông báo', (tester) async {
      final x = await boot();
      await pumpApp(tester, x.c, host());
      expect(find.byKey(const Key('feature-off')), findsNothing);
      expect(find.text('NOIDUNG'), findsOneWidget);
    });
    testWidgets('Kiểm tra lại: bật lại thì dùng được bình thường', (tester) async {
      final x = await boot(off: {'gcal'});
      await pumpApp(tester, x.c, host());
      x.flags.flags = RemoteFlags.none;
      await tapKey(tester, 'feature-off-recheck');
      expect(find.byKey(const Key('feature-off')), findsNothing);
      expect(find.text('NOIDUNG'), findsOneWidget);
    });
    testWidgets('Kiểm tra lại lỗi mạng: vẫn tắt, báo chưa kiểm tra được', (tester) async {
      final x = await boot(off: {'gcal'});
      await pumpApp(tester, x.c, host());
      x.flags.fail = true;
      await tapKey(tester, 'feature-off-recheck');
      expect(find.byKey(const Key('feature-off')), findsOneWidget);
      expect(find.textContaining('Chưa kiểm tra được'), findsOneWidget);
    });
    testWidgets('ngoại tuyến: Kiểm tra lại không bấm được, có ghi chú cần mạng', (tester) async {
      final x = await boot(off: {'gcal'}, offline: true);
      await pumpApp(tester, x.c, host());
      expect(find.text('Cần mạng để kiểm tra lại.'), findsOneWidget);
      final calls = x.flags.fetchCalls;
      await tester.tap(find.byKey(const Key('feature-off-recheck')), warnIfMissed: false);
      await settle(tester);
      expect(x.flags.fetchCalls, calls);
    });
    testWidgets('"Xem tính năng đang tắt" mở màn giải thích', (tester) async {
      final x = await boot(off: {'gcal'});
      await pumpApp(tester, x.c, host());
      await tapKey(tester, 'feature-off-details');
      expect(find.byKey(const Key('features-page')), findsOneWidget);
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      final x = await boot(off: {'gcal'});
      await pumpApp(tester, x.c, host(), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });
}
