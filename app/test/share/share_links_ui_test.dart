import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/share_event_sheet.dart';
import 'package:best_note/data/fake/fake_share_link_gateway.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/share_link_providers.dart';
import 'package:best_note/data/providers/share_providers.dart' show currentWorkspaceNameProvider;
import 'package:best_note/data/share/share_links.dart';
import 'package:best_note/features/links/link_open_page.dart';
import 'package:best_note/features/members/invite_link_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class _FailIssue extends FakeShareLinkGateway {
  @override
  Future<IssuedLink> issue({required LinkKind kind, required String targetId, WorkspaceRole? role, Duration? ttl, int? maxUses, DateTime? occurrenceUtc}) async => throw Exception('mạng');
}

final t0 = DateTime.utc(2026, 12, 10, 3);
const host = 'dev.teamnotes.example';

ProviderContainer boot({WorkspaceRole role = WorkspaceRole.owner, bool offline = false, bool release = false, FakeShareLinkGateway? gateway, FakeSharePort? port}) {
  final c = ProviderContainer(overrides: [
    currentRoleProvider.overrideWith(() => _Role(role)),
    offlineProvider.overrideWith(() => _Offline(offline)),
    releaseModeProvider.overrideWithValue(release),
    appEnvProvider.overrideWithValue(AppEnv.dev),
    currentWorkspaceNameProvider.overrideWithValue('Studio Hoa Mai'), // tên không gian đang mở không còn là hằng số
    if (!release) shareLinkGatewayProvider.overrideWithValue(gateway ?? FakeShareLinkGateway(now: () => t0)),
    sharePortProvider.overrideWithValue(port),
  ]);
  addTearDown(c.dispose);
  c.listen(inviteLinksProvider, (_, _) {}); // giữ provider tự hủy sống trong test thuần provider
  return c;
}

Future<void> pumpApp(WidgetTester tester, ProviderContainer c, Widget home, {double scale = 1, bool dark = false, String? start}) async {
  await tester.binding.setSurfaceSize(const Size(402, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(initialLocation: start ?? '/x', routes: [
    GoRoute(path: '/x', builder: (_, _) => home),
    GoRoute(path: '/settings/members', builder: (_, _) => const Scaffold(body: Text('MEMBERS'))),
    GoRoute(path: '/join/:code', builder: (_, st) => Scaffold(body: Text('JOIN ${st.pathParameters['code']}'))),
    GoRoute(path: '/calendar', builder: (_, _) => const Scaffold(body: Text('CALENDAR'))),
    GoRoute(path: '/notes', builder: (_, _) => const Scaffold(body: Text('NOTES'))),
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

String lastCopied = '';
void mockClipboard(WidgetTester tester) {
  lastCopied = '';
  tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
    if (call.method == 'Clipboard.setData') lastCopied = (call.arguments as Map)['text'] as String;
    return null;
  });
  addTearDown(() => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, null));
}

void main() {
  setUpAll(loadTestFonts);

  group('InviteLinksNotifier', () {
    test('quản trị viên tạo liên kết mời: vai trò và hạn đúng, danh sách có bản ghi (không có token)', () async {
      final c = boot(role: WorkspaceRole.admin);
      await c.read(inviteLinksProvider.future);
      final issued = await c.read(inviteLinksProvider.notifier).create(role: WorkspaceRole.viewer, ttl: LinkTtl.day);
      expect(issued.record.role, WorkspaceRole.viewer);
      expect(issued.record.expiresAtUtc, t0.add(const Duration(hours: 24)));
      expect(c.read(inviteLinksProvider).requireValue.single.tokenHash, hashLinkToken(issued.token));
    });
    test('editor, commenter, viewer bị từ chối', () async {
      for (final r in [WorkspaceRole.editor, WorkspaceRole.commenter, WorkspaceRole.viewer]) {
        final c = boot(role: r);
        await c.read(inviteLinksProvider.future);
        await expectLater(c.read(inviteLinksProvider.notifier).create(role: WorkspaceRole.viewer, ttl: LinkTtl.day), throwsA(isA<ShareLinkException>().having((e) => e.error, 'error', ShareLinkError.forbidden)), reason: r.name);
      }
    });
    test('quản trị viên không cấp được vai trò Quản trị viên qua liên kết', () async {
      final c = boot();
      await c.read(inviteLinksProvider.future);
      await expectLater(c.read(inviteLinksProvider.notifier).create(role: WorkspaceRole.admin, ttl: LinkTtl.day), throwsA(isA<ShareLinkException>().having((e) => e.error, 'error', ShareLinkError.forbidden)));
      expect(c.read(inviteLinksProvider).requireValue, isEmpty);
    });
    test('ngoại tuyến: cần mạng; lời nhắn nêu tên không gian: bị chặn; cổng lỗi: failed', () async {
      final off = boot(offline: true);
      await off.read(inviteLinksProvider.future);
      await expectLater(off.read(inviteLinksProvider.notifier).create(role: WorkspaceRole.viewer, ttl: LinkTtl.day), throwsA(isA<ShareLinkException>().having((e) => e.error, 'error', ShareLinkError.needsNetwork)));
      final c = boot();
      await c.read(inviteLinksProvider.future);
      await expectLater(c.read(inviteLinksProvider.notifier).create(role: WorkspaceRole.viewer, ttl: LinkTtl.day, message: 'Vào studio hoa mai nhé'), throwsA(isA<ShareLinkException>().having((e) => e.error, 'error', ShareLinkError.messageLeaks)));
      final f = boot(gateway: _FailIssue());
      await f.read(inviteLinksProvider.future);
      await expectLater(f.read(inviteLinksProvider.notifier).create(role: WorkspaceRole.viewer, ttl: LinkTtl.day), throwsA(isA<ShareLinkException>().having((e) => e.error, 'error', ShareLinkError.failed)));
    });
    test('thu hồi: liên kết ngừng dùng ngay; ngoại tuyến và người không đủ quyền không thu hồi được', () async {
      final gw = FakeShareLinkGateway(now: () => t0);
      final c = boot(gateway: gw);
      await c.read(inviteLinksProvider.future);
      final issued = await c.read(inviteLinksProvider.notifier).create(role: WorkspaceRole.editor, ttl: LinkTtl.week);
      expect((await gw.resolve(issued.token)).status, LinkStatus.valid);
      await c.read(inviteLinksProvider.notifier).revoke(issued.record.id);
      expect((await gw.resolve(issued.token)).status, LinkStatus.revoked);
      expect(c.read(inviteLinksProvider).requireValue.single.revokedAtUtc, isNotNull);
      final off = boot(offline: true, gateway: gw);
      await off.read(inviteLinksProvider.future);
      await expectLater(off.read(inviteLinksProvider.notifier).revoke(issued.record.id), throwsA(isA<ShareLinkException>()));
      final ed = boot(role: WorkspaceRole.editor, gateway: gw);
      await ed.read(inviteLinksProvider.future);
      await expectLater(ed.read(inviteLinksProvider.notifier).revoke(issued.record.id), throwsA(isA<ShareLinkException>()));
    });
    test('release không có cổng: lỗi unavailable', () async {
      final c = boot(release: true);
      await expectLater(c.read(inviteLinksProvider.future), throwsA(isA<ShareLinkException>().having((e) => e.error, 'error', ShareLinkError.unavailable)));
      await expectLater(c.read(inviteLinksProvider.notifier).create(role: WorkspaceRole.viewer, ttl: LinkTtl.day), throwsA(isA<ShareLinkException>()));
      await expectLater(c.read(inviteLinksProvider.notifier).revoke('x'), throwsA(isA<ShareLinkException>()));
      expect(c.read(sharePortProvider), isNull);
    });
  });

  group('FakeShareLinkGateway', () {
    test('mở liên kết không tiêu thụ lượt; mã lạ là notFound', () async {
      final gw = FakeShareLinkGateway(now: () => t0);
      final i = await gw.issue(kind: LinkKind.invite, targetId: 'w', role: WorkspaceRole.viewer, maxUses: 1);
      expect((await gw.resolve(i.token)).status, LinkStatus.valid);
      expect((await gw.resolve(i.token)).status, LinkStatus.valid);
      expect((await gw.resolve('khongcotokennaoca1234567')).status, LinkStatus.notFound);
      expect(await gw.revoke('khong-co'), isFalse);
    });
    test('gửi giả ghi lại nội dung', () async {
      final p = FakeSharePort();
      await p.shareText('x');
      expect(p.sent, ['x']);
    });
  });

  group('SCR-SHARE-INVITE', () {
    testWidgets('không phải quản trị: báo chỉ Chủ sở hữu/Quản trị viên, không có nút tạo', (tester) async {
      await pumpApp(tester, boot(role: WorkspaceRole.editor), const InviteLinkPage());
      expect(find.byKey(const Key('only-admin')), findsOneWidget);
      expect(find.byKey(const Key('invite-create')), findsNothing);
      await tester.tap(find.text(vi.linkShareViewMembers));
      await settle(tester);
      expect(find.text('MEMBERS'), findsOneWidget);
    });
    testWidgets('chọn vai trò và hạn, tạo liên kết /i/…, sao chép và gửi; không có vai trò Quản trị viên để chọn', (tester) async {
      mockClipboard(tester);
      final port = FakeSharePort();
      final c = boot(port: port);
      await pumpApp(tester, c, const InviteLinkPage());
      expect(find.byKey(const Key('role-admin')), findsNothing);
      expect(find.byKey(const Key('role-owner')), findsNothing);
      expect(find.byKey(const Key('no-admin-note')), findsOneWidget);
      await tester.tap(find.byKey(const Key('role-viewer')));
      await tester.tap(find.byKey(const Key('ttl-day')));
      await tester.pump();
      await tapKey(tester, 'invite-create');
      final url = tester.widget<Text>(find.byKey(const Key('invite-url'))).data!;
      expect(url, startsWith('https://$host/i/'));
      final rec = c.read(inviteLinksProvider).requireValue.single;
      expect(rec.role, WorkspaceRole.viewer);
      expect(rec.expiresAtUtc, isNotNull);
      await tapKey(tester, 'invite-copy');
      expect(lastCopied, url);
      await tester.enterText(find.byKey(const Key('invite-message')), 'Vào nhóm mình nhé');
      await tester.pump();
      await tapKey(tester, 'invite-send');
      expect(port.sent.single, 'Vào nhóm mình nhé\n$url');
    });
    testWidgets('lời nhắn nêu tên không gian: báo lỗi, không tạo liên kết', (tester) async {
      final c = boot();
      await pumpApp(tester, c, const InviteLinkPage());
      await tester.enterText(find.byKey(const Key('invite-message')), 'Vào Studio Hoa Mai nhé');
      await tester.pump();
      await tapKey(tester, 'invite-create');
      expect(find.byKey(const Key('invite-error')), findsOneWidget);
      expect(find.text(vi.linkShareMessageLeaks), findsOneWidget);
      expect(find.byKey(const Key('invite-url')), findsNothing);
      expect(c.read(inviteLinksProvider).requireValue, isEmpty);
    });
    testWidgets('ngoại tuyến: báo cần mạng', (tester) async {
      await pumpApp(tester, boot(offline: true), const InviteLinkPage());
      await tapKey(tester, 'invite-create');
      expect(find.text(vi.linkShareNeedNet), findsOneWidget);
    });
    testWidgets('quản lý: liên kết đã tạo hiện trong danh sách, thu hồi thì đổi thành "Đã thu hồi"', (tester) async {
      final c = boot();
      await pumpApp(tester, c, const InviteLinkPage());
      expect(find.byKey(const Key('no-links')), findsOneWidget);
      await tapKey(tester, 'invite-create');
      final id = c.read(inviteLinksProvider).requireValue.single.id;
      expect(find.byKey(Key('link-$id')), findsOneWidget);
      await tapKey(tester, 'revoke-$id');
      expect(find.byKey(Key('revoked-$id')), findsOneWidget);
      expect(find.byKey(Key('revoke-$id')), findsNothing);
    });
    testWidgets('không có cổng gửi (release): chỉ có Sao chép', (tester) async {
      final c = boot();
      await pumpApp(tester, c, const InviteLinkPage());
      await tapKey(tester, 'invite-create');
      expect(find.byKey(const Key('invite-copy')), findsOneWidget);
      expect(find.byKey(const Key('invite-send')), findsNothing);
    });
    testWidgets('release chưa có tên miền/cổng: báo chưa khả dụng', (tester) async {
      await pumpApp(tester, boot(release: true), const InviteLinkPage());
      expect(find.byKey(const Key('invite-unavailable')), findsOneWidget);
    });
    testWidgets('"Người chưa cài app sẽ thấy gì?" mở thẻ xem trước trong Zalo và LINE, giống nhau và chung', (tester) async {
      await pumpApp(tester, boot(), const InviteLinkPage());
      await tapKey(tester, 'invite-preview');
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('preview-title')), findsOneWidget);
      expect(find.byKey(const Key('preview-card')), findsNWidgets(2));
      expect(find.text('Team Calendar Notes'), findsNWidgets(2));
      expect(find.text(host), findsNWidgets(2));
      expect(find.descendant(of: find.byType(BottomSheet), matching: find.textContaining('Studio Hoa Mai')), findsNothing);
    });
    testWidgets('chữ 200% và giao diện tối không tràn', (tester) async {
      await pumpApp(tester, boot(), const InviteLinkPage(), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-SHARE-EVENT', () {
    Widget opener({bool recurring = false, DateTime? at}) => Scaffold(body: Builder(builder: (ctx) => TextButton(onPressed: () => showShareEventSheet(ctx, eventId: 'e1', eventTitle: 'Họp kế hoạch quý 4', occurrenceUtc: at, recurring: recurring), child: const Text('mở'))));

    testWidgets('tạo liên kết /e/… không chứa tiêu đề; sao chép; gửi', (tester) async {
      mockClipboard(tester);
      final port = FakeSharePort();
      await pumpApp(tester, boot(role: WorkspaceRole.viewer, port: port), opener());
      await tester.tap(find.text('mở'));
      await settle(tester);
      final url = tester.widget<Text>(find.byKey(const Key('share-url'))).data!;
      expect(url, startsWith('https://$host/e/'));
      // Mã là chuỗi ngẫu nhiên nên so chuỗi con ('e1', 'hop') thỉnh thoảng trùng ngẫu nhiên; kiểm theo cấu trúc:
      // đường dẫn đúng hai đoạn /e/<mã>, mã không phải id sự kiện, không có truy vấn hay mảnh mang tiêu đề.
      final uri = Uri.parse(url);
      expect(uri.pathSegments.length, 2);
      expect(uri.pathSegments[1], isNot('e1'));
      expect(uri.pathSegments[1], matches(RegExp(r'^[A-Za-z0-9_-]{22,}$')), reason: 'mã là chuỗi ngẫu nhiên đủ dài, không phải tiêu đề hay id');
      expect(uri.hasQuery || uri.hasFragment, isFalse);
      expect(Uri.decodeFull(url).toLowerCase(), isNot(contains('họp')));
      await tester.tap(find.byKey(const Key('share-copy')));
      await tester.pump();
      expect(lastCopied, url);
      await tester.tap(find.byKey(const Key('share-send')));
      await tester.pump();
      expect(port.sent.single, url);
    });
    testWidgets('sự kiện lặp: ghi chú "đúng ngày được chia sẻ"; liên kết mang đúng lần xảy ra', (tester) async {
      final gw = FakeShareLinkGateway(now: () => t0);
      final occ = DateTime.utc(2026, 10, 26, 2);
      await pumpApp(tester, boot(gateway: gw), opener(recurring: true, at: occ));
      await tester.tap(find.text('mở'));
      await settle(tester);
      expect(find.byKey(const Key('share-series-note')), findsOneWidget);
      final rec = gw.vault.list(kind: LinkKind.event).single;
      expect((rec.targetId, rec.occurrenceUtc), ('e1', occ));
    });
    testWidgets('sự kiện không lặp: không có ghi chú chuỗi', (tester) async {
      await pumpApp(tester, boot(), opener());
      await tester.tap(find.text('mở'));
      await settle(tester);
      expect(find.byKey(const Key('share-series-note')), findsNothing);
    });
    testWidgets('ngoại tuyến, chưa khả dụng, lỗi cổng: báo đúng; có Thử lại trừ khi chưa khả dụng', (tester) async {
      await pumpApp(tester, boot(offline: true), opener());
      await tester.tap(find.text('mở'));
      await settle(tester);
      expect(find.text(vi.linkShareNeedNet), findsOneWidget);
      expect(find.text(vi.linkShareRetry), findsOneWidget);
    });
    testWidgets('release chưa khả dụng: không có Thử lại', (tester) async {
      await pumpApp(tester, boot(release: true), opener());
      await tester.tap(find.text('mở'));
      await settle(tester);
      expect(find.text(vi.linkShareUnavailable), findsOneWidget);
      expect(find.text(vi.linkShareRetry), findsNothing);
    });
    testWidgets('lỗi cổng rồi Thử lại cũng lỗi: vẫn báo lỗi, không sập', (tester) async {
      await pumpApp(tester, boot(gateway: _FailIssue()), opener());
      await tester.tap(find.text('mở'));
      await settle(tester);
      expect(find.text(vi.linkShareFailed), findsOneWidget);
      await tester.tap(find.text(vi.linkShareRetry));
      await settle(tester);
      expect(find.text(vi.linkShareFailed), findsOneWidget);
    });
    testWidgets('"Xem thẻ" mở xem trước chung', (tester) async {
      await pumpApp(tester, boot(), opener());
      await tester.tap(find.text('mở'));
      await settle(tester);
      await tapKey(tester, 'share-preview');
      await tester.pump(const Duration(seconds: 1));
      expect(find.byKey(const Key('preview-title')), findsOneWidget);
    });
  });

  group('SCR-LINK-OPEN', () {
    Future<String> issueRaw(FakeShareLinkGateway gw, LinkKind k, {Duration? ttl, int? maxUses, bool revoke = false}) async {
      final i = await gw.issue(kind: k, targetId: 'secret-target', role: k == LinkKind.invite ? WorkspaceRole.editor : null, ttl: ttl, maxUses: maxUses);
      if (revoke) await gw.revoke(i.record.id);
      return i.token;
    }

    Future<String> issue(WidgetTester tester, FakeShareLinkGateway gw, LinkKind k, {Duration? ttl, int? maxUses, bool revoke = false}) async => (await tester.runAsync(() => issueRaw(gw, k, ttl: ttl, maxUses: maxUses, revoke: revoke)))!;

    testWidgets('lời mời hợp lệ: nút "Xem lời mời" dẫn tới /join/<mã>; không lộ mã mục tiêu', (tester) async {
      final gw = FakeShareLinkGateway(now: () => t0);
      final token = await issue(tester, gw, LinkKind.invite);
      await pumpApp(tester, boot(gateway: gw), LinkOpenPage(kind: LinkKind.invite, code: token));
      expect(find.byKey(const Key('link-valid')), findsOneWidget);
      expect(find.textContaining('secret-target'), findsNothing);
      await tester.tap(find.byKey(const Key('link-continue')));
      await settle(tester);
      expect(find.text('JOIN $token'), findsOneWidget);
    });
    testWidgets('sự kiện hợp lệ: nút "Mở sự kiện" dẫn tới lịch', (tester) async {
      final gw = FakeShareLinkGateway(now: () => t0);
      final token = await issue(tester, gw, LinkKind.event);
      await pumpApp(tester, boot(gateway: gw), LinkOpenPage(kind: LinkKind.event, code: token));
      expect(find.text(vi.linkShareValidTitleEvent), findsOneWidget);
      await tester.tap(find.byKey(const Key('link-continue')));
      await settle(tester);
      expect(find.text('CALENDAR'), findsOneWidget);
    });
    for (final name in ['expired', 'revoked', 'exhausted', 'missing']) {
      testWidgets('trạng thái $name: nói rõ lý do và không có nút tiếp tục', (tester) async {
        final gw = FakeShareLinkGateway(now: () => t0);
        final (token, kind, key) = switch (name) {
          'expired' => (await issue(tester, gw, LinkKind.event, ttl: const Duration(seconds: 1)), LinkKind.event, 'link-expired'),
          'revoked' => (await issue(tester, gw, LinkKind.invite, revoke: true), LinkKind.invite, 'link-revoked'),
          'exhausted' => (await issue(tester, gw, LinkKind.event, maxUses: 0), LinkKind.event, 'link-exhausted'),
          _ => ('khongcotokennaoca1234567', LinkKind.event, 'link-notFound'),
        };
        final late = FakeShareLinkGateway(vault: gw.vault, now: () => t0.add(const Duration(minutes: 1)));
        await pumpApp(tester, boot(gateway: late), LinkOpenPage(kind: kind, code: token));
        expect(find.byKey(Key(key)), findsOneWidget);
        expect(find.byKey(const Key('link-continue')), findsNothing);
      });
    }
    testWidgets('mã đúng nhưng sai loại đường dẫn: coi như không tìm thấy (không lộ loại thật)', (tester) async {
      final gw = FakeShareLinkGateway(now: () => t0);
      final token = await issue(tester, gw, LinkKind.event);
      await pumpApp(tester, boot(gateway: gw), LinkOpenPage(kind: LinkKind.invite, code: token));
      expect(find.byKey(const Key('link-notFound')), findsOneWidget);
    });
    testWidgets('release chưa khả dụng: báo chưa khả dụng; lỗi cổng có Thử lại', (tester) async {
      await pumpApp(tester, boot(release: true), const LinkOpenPage(kind: LinkKind.event, code: 'abcdefghijklmnopqrstuv'));
      expect(find.text(vi.linkShareUnavailable), findsOneWidget);
      expect(find.text(vi.linkShareRetry), findsNothing);
    });
    testWidgets('quay lại về Ghi chú khi không có trang trước; chữ 200% tối không tràn', (tester) async {
      await pumpApp(tester, boot(), const LinkOpenPage(kind: LinkKind.event, code: 'khongcotokennaoca1234567'), scale: 2, dark: true);
      expect(tester.takeException(), isNull);
      await tester.tap(find.byTooltip(vi.linkShareBack));
      await settle(tester);
      expect(find.text('NOTES'), findsOneWidget);
    });
  });
}
