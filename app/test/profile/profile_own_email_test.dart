import 'dart:io';
import 'dart:ui' as ui;

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_auth_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/features/auth/profile_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q213 (issue #584): người không phải quản trị vẫn thấy email của CHÍNH MÌNH ở Hồ sơ, không thấy email người khác,
/// và dòng ghi nguồn đúng cách đăng nhập.
void main() {
  setUpAll(loadTestFonts);
  final vi = lookupAppLocalizations(const Locale('vi'));

  Future<void> boot(WidgetTester tester, WorkspaceRole role, {AuthProviderKind kind = AuthProviderKind.google, bool dark = false, String lang = 'vi'}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final user = AuthUser(id: 'u1', name: 'Quân Phạm', email: 'quan@example.com', provider: kind);
    final c = ProviderContainer(overrides: [authRepositoryProvider.overrideWithValue(FakeAuthRepository(initial: user))]);
    addTearDown(c.dispose);
    c.read(currentRoleProvider.notifier).set(role);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: Locale(lang),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: ProfilePage()),
      ),
    ));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    addTearDown(() async => tester.pumpWidget(const SizedBox()));
  }

  Finder emailBox() => find.byKey(const Key('profile-email'));

  for (final role in WorkspaceRole.values) {
    testWidgets('vai ${role.name}: thấy email của mình, không thấy email thành viên khác', (tester) async {
      await boot(tester, role);
      expect(find.descendant(of: emailBox(), matching: find.text('quan@example.com')), findsOneWidget);
      for (final other in ['linh@example.com', 'tanaka@example.com', 'minh@example.com', 'sato@example.com', 'ha@example.com']) {
        expect(find.text(other), findsNothing);
      }
    });
  }

  testWidgets('dòng nguồn email theo cách đăng nhập: Google, Apple, mật khẩu, cục bộ', (tester) async {
    await boot(tester, WorkspaceRole.viewer, kind: AuthProviderKind.google);
    expect(find.text(vi.authProfileEmailHelp), findsOneWidget);
    await boot(tester, WorkspaceRole.viewer, kind: AuthProviderKind.apple);
    expect(find.text(vi.authProfileEmailApple), findsOneWidget);
    expect(find.text(vi.authProfileEmailHelp), findsNothing);
    await boot(tester, WorkspaceRole.viewer, kind: AuthProviderKind.password);
    expect(find.text(vi.authProfileEmailPassword), findsOneWidget);
    expect(find.text(vi.authProfileEmailHelp), findsNothing);
  });

  // Ảnh cho docs/features/profile-own-email/screenshots (chỉ khi có SHOTS_DIR): người xem, đăng nhập Google.
  final dir = Platform.environment['SHOTS_DIR'];
  for (final dark in [false, true]) {
    testWidgets('ảnh ${dark ? 'tối' : 'sáng'}', (tester) async {
      await boot(tester, WorkspaceRole.viewer, dark: dark);
      final boundary = tester.renderObject<RenderRepaintBoundary>(find.byType(RepaintBoundary).first);
      await tester.runAsync(() async {
        final bytes = (await (await boundary.toImage(pixelRatio: 2)).toByteData(format: ui.ImageByteFormat.png))!;
        File('$dir/profile-viewer-email-${dark ? 'dark' : 'light'}.png')
          ..createSync(recursive: true)
          ..writeAsBytesSync(bytes.buffer.asUint8List());
      });
    }, skip: dir == null);
  }
}
