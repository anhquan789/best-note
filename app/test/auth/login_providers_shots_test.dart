import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:best_note/data/auth/provider_sign_in.dart';
import 'package:best_note/data/fake/fake_firebase_auth_gateway.dart';
import 'package:best_note/data/fake/fake_provider_sign_in.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart' show RepaintBoundary;
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'login_providers_test.dart' as h;

/// Sinh ảnh cho docs/features/auth-providers/screenshots (chỉ chạy khi có biến SHOTS_DIR): `SHOTS_DIR=../docs/features/auth-providers/screenshots flutter test test/auth/login_providers_shots_test.dart`.
void main() {
  final dir = Platform.environment['SHOTS_DIR'];
  setUpAll(loadTestFonts);

  Future<void> shot(WidgetTester tester, String name) async {
    final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
    await tester.runAsync(() async {
      final image = await boundary.toImage(pixelRatio: 2);
      final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!;
      File('$dir/$name.png')
        ..createSync(recursive: true)
        ..writeAsBytesSync(bytes.buffer.asUint8List());
    });
  }

  for (final dark in [false, true]) {
    final m = dark ? 'dark' : 'light';
    testWidgets('ảnh $m', (tester) async {
      // 1) Hai nhà cung cấp sẵn sàng
      await h.pump(tester, dark: dark);
      await tester.ensureVisible(h.k('login-apple'));
      await tester.pump();
      await shot(tester, 'login-providers-ready-$m');
      // 2) Chưa khả dụng, nêu lý do
      await h.pump(tester,
          dark: dark,
          google: const UnavailableProviderSignIn(AuthProviderKind.google, ProviderUnavailableReason.notBuilt),
          apple: const UnavailableProviderSignIn(AuthProviderKind.apple, ProviderUnavailableReason.platformUnsupported));
      await tester.ensureVisible(h.k('login-apple'));
      await tester.pump();
      await shot(tester, 'login-providers-unavailable-$m');
      // 2b) Thiếu cấu hình (Android chưa có serverClientId)
      await h.pump(tester,
          dark: dark,
          google: const UnavailableProviderSignIn(AuthProviderKind.google, ProviderUnavailableReason.notConfigured),
          apple: const UnavailableProviderSignIn(AuthProviderKind.apple, ProviderUnavailableReason.notBuilt));
      await tester.ensureVisible(h.k('login-apple'));
      await tester.pump();
      await shot(tester, 'login-google-notconfigured-$m');
      // 2c) Apple chỉ có trên iOS (Android/web để sau)
      await h.pump(tester, dark: dark, apple: const UnavailableProviderSignIn(AuthProviderKind.apple, ProviderUnavailableReason.platformUnsupported));
      await tester.ensureVisible(h.k('login-apple'));
      await tester.pump();
      await shot(tester, 'login-apple-platform-$m');
      // 3) Email đã có tài khoản khác phương thức
      final gw = FakeFirebaseAuthGateway()..addAccount('an@gmail.example', 'matkhau1');
      await h.pump(tester, dark: dark, gw: gw);
      await h.tapKey(tester, 'login-google');
      await tester.ensureVisible(h.k('login-provider-error'));
      await tester.pump();
      await shot(tester, 'login-providers-link-hint-$m');
      // 4) Đang tải
      final gw2 = FakeFirebaseAuthGateway()..gate = Completer<void>();
      await h.pump(tester, dark: dark, gw: gw2, google: FakeProviderSignIn.google(email: 'b@gmail.example'));
      await h.tapKey(tester, 'login-google');
      await tester.ensureVisible(h.k('login-providers-busy'));
      await tester.pump();
      await shot(tester, 'login-providers-busy-$m');
    }, skip: dir == null);
  }
}
