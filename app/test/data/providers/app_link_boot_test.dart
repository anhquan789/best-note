import 'dart:async';

import 'package:best_note/core/env/app_env.dart';
import 'package:best_note/core/env/app_link.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/data/providers/app_link_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:flutter/widgets.dart' show SizedBox;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

class _Gateway implements AppLinkGateway {
  _Gateway([this.initial]);
  final Uri? initial;
  final controller = StreamController<Uri>.broadcast(sync: true);
  @override
  Future<Uri?> initialLink() async => initial;
  @override
  Stream<Uri> get links => controller.stream;
}

/// Q194: mở liên kết mời khi app đang chạy và khi app đóng. Chỉ hiện màn xem trước (`/join/<mã>`), không tự tham gia.
void main() {
  const code = 'a.Abc_def-ghiJKLmnopQRStuvwxyz0123456789ABCDE';
  late GoRouter router;
  var signedIn = false;

  ProviderContainer make(_Gateway gw, {AppEnv env = AppEnv.prod, bool release = true}) {
    signedIn = true;
    router = GoRouter(
      initialLocation: '/notes',
      redirect: (_, state) => guardRedirect(SessionState(signedIn: signedIn, consented: true, workspaceChosen: true), state.uri),
      routes: [
        GoRoute(path: '/welcome', builder: (_, _) => const SizedBox()),
        GoRoute(path: '/notes', builder: (_, _) => const SizedBox()),
        GoRoute(path: '/join/:token', builder: (_, _) => const SizedBox()),
      ],
    );
    addTearDown(router.dispose);
    final c = ProviderContainer(overrides: [
      appLinkGatewayProvider.overrideWithValue(gw),
      appEnvProvider.overrideWithValue(env),
      releaseModeProvider.overrideWithValue(release),
      routerProvider.overrideWithValue(router),
    ]);
    addTearDown(c.dispose);
    c.listen(appLinkBootProvider, (_, _) {});
    return c;
  }

  String loc() => router.routeInformationProvider.value.uri.toString();
  Future<void> settle() => Future<void>.delayed(const Duration(milliseconds: 20));

  test('app đang chạy: liên kết mời mở thẳng /join/<mã> (xem trước, chưa tham gia)', () async {
    final gw = _Gateway();
    make(gw);
    await settle();
    expect(loc(), '/notes');
    gw.controller.add(Uri.parse(inviteLink(AppEnv.prod, code)));
    await settle();
    expect(loc(), '/join/$code');
  });

  test('app đang đóng: liên kết đã mở app được xử lý đúng một lần lúc khởi động', () async {
    final gw = _Gateway(Uri.parse(inviteLink(AppEnv.prod, code)));
    make(gw);
    await settle();
    expect(loc(), '/join/$code');
  });

  test('chưa đăng nhập: vẫn tới /join/<mã> (màn này tự hiện "cần đăng nhập" và nhớ đích để quay lại sau đăng nhập), không bị đá về /welcome', () async {
    final gw = _Gateway();
    make(gw);
    signedIn = false;
    gw.controller.add(Uri.parse(inviteLink(AppEnv.prod, code)));
    await settle();
    expect(loc(), '/join/$code');
  });

  test('liên kết lạ, sai scheme (của flavor khác), sai mã: bị bỏ qua, không đổi màn', () async {
    final gw = _Gateway();
    make(gw, env: AppEnv.dev);
    await settle();
    for (final u in [inviteLink(AppEnv.prod, code), 'https://example.com/join/$code', '${appLinkScheme(AppEnv.dev)}://notes/x', '${appLinkScheme(AppEnv.dev)}://join/a/b']) {
      gw.controller.add(Uri.parse(u));
      await settle();
      expect(loc(), '/notes', reason: u);
    }
    gw.controller.add(Uri.parse(inviteLink(AppEnv.dev, code)));
    await settle();
    expect(loc(), '/join/$code');
  });

  test('không phải release (debug/test): không nghe liên kết', () async {
    final gw = _Gateway(Uri.parse(inviteLink(AppEnv.prod, code)));
    make(gw, release: false);
    gw.controller.add(Uri.parse(inviteLink(AppEnv.prod, code)));
    await settle();
    expect(loc(), '/notes');
  });

  test('cổng thật hỏng (không có plugin): không sập, không mở gì', () async {
    final gw = _ThrowingGateway();
    make(gw);
    await settle();
    expect(loc(), '/notes');
  });

  test('cổng thật: chuyển tiếp liên kết, nuốt lỗi của luồng, hủy nghe khi đóng; initialLink lỗi thì null', () async {
    final src = StreamController<Uri>(sync: true);
    final gw = AppLinksGateway(source: () => src.stream, initial: () async => Uri.parse('x://y'));
    expect(await gw.initialLink(), Uri.parse('x://y'));
    final got = <Uri>[];
    final sub = gw.links.listen(got.add);
    src.add(Uri.parse('a://b'));
    src.addError(StateError('plugin'));
    src.add(Uri.parse('c://d'));
    await Future<void>.delayed(Duration.zero);
    expect(got, [Uri.parse('a://b'), Uri.parse('c://d')]);
    await sub.cancel();
    expect(src.hasListener, isFalse);
    expect(await AppLinksGateway(initial: () => Future.error(StateError('x'))).initialLink(), isNull);
    final bad = AppLinksGateway(source: () => throw StateError('no plugin'));
    await bad.links.listen((_) {}).cancel();
  });

  test('cổng rỗng (máy tính/web/test): không có liên kết; cổng thật không có plugin: initialLink là null, không ném', () async {
    const none = NoAppLinkGateway();
    expect(await none.initialLink(), isNull);
    expect(await none.links.isEmpty, isTrue);
    TestWidgetsFlutterBinding.ensureInitialized();
    expect(await AppLinksGateway().initialLink(), isNull);
    expect(ProviderContainer().read(appLinkGatewayProvider), isA<NoAppLinkGateway>(), reason: 'flutter test chạy trên máy dev, không phải Android/iOS');
  });
}

class _ThrowingGateway extends _Gateway {
  @override
  Future<Uri?> initialLink() => Future.error(StateError('no plugin'));
  @override
  Stream<Uri> get links => Stream.error(StateError('no plugin'));
}
