import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/share_note_sheet.dart';
import 'package:best_note/data/fake/fake_auth_repository.dart';
import 'package:best_note/data/fake/fake_share_repository.dart';
import 'package:best_note/data/fake/fake_workspace_repository.dart';
import 'package:best_note/data/providers/auth_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/providers/share_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/unconfigured_gateway.dart';
import 'package:best_note/data/repositories/auth_repository.dart';
import 'package:best_note/data/repositories/share_repository.dart';
import 'package:best_note/features/workspace/providers.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

ProviderContainer release({bool on = true}) {
  final c = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(on)]);
  addTearDown(c.dispose);
  return c;
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Q145 (R0): bản release phải mở được và dùng được ngoại tuyến: ba provider không còn ném `UnimplementedError`.
void main() {
  setUpAll(loadTestFonts);

  group('ở release (releaseModeProvider = true) đọc ba provider không ném và không phải bản giả', () {
    test('authRepositoryProvider: phiên cục bộ, không phải FakeAuthRepository', () {
      final r = release().read(authRepositoryProvider);
      expect(r, isNot(isA<FakeAuthRepository>()));
    });
    test('workspaceRepositoryProvider: không phải FakeWorkspaceRepository', () {
      expect(release().read(workspaceRepositoryProvider), isNot(isA<FakeWorkspaceRepository>()));
    });
    test('shareRepositoryProvider: không phải FakeShareRepository', () {
      expect(release().read(shareRepositoryProvider), isNot(isA<FakeShareRepository>()));
    });
    test('ngoài release (debug/test) vẫn là bản giả như trước', () {
      final c = release(on: false);
      expect(c.read(authRepositoryProvider), isA<FakeAuthRepository>());
      expect(c.read(workspaceRepositoryProvider), isA<FakeWorkspaceRepository>());
      expect(c.read(shareRepositoryProvider), isA<FakeShareRepository>());
    });
  });

  group('phiên cục bộ một người dùng (không đăng nhập đám mây)', () {
    test('lúc đầu chưa có phiên; đăng nhập (cả hai nút) tạo đúng một người dùng cục bộ, không giả làm Google/Apple', () async {
      final r = release().read(authRepositoryProvider);
      expect(r.currentUser, isNull);
      final u = await r.signIn(AuthProviderKind.google);
      expect(u.provider, AuthProviderKind.local);
      expect(r.currentUser?.id, u.id);
      final again = await r.signIn(AuthProviderKind.apple);
      expect(again.id, u.id, reason: 'luôn cùng một người dùng cục bộ');
    });
    test('đăng xuất xóa phiên và phát null; đăng nhập lại khôi phục; reauthenticate trả người dùng cục bộ', () async {
      final r = release().read(authRepositoryProvider);
      final events = <AuthUser?>[];
      final sub = r.authStateChanges.listen(events.add);
      await r.signIn(AuthProviderKind.google);
      await r.signOut();
      expect(r.currentUser, isNull);
      expect((await r.reauthenticate()).provider, AuthProviderKind.local);
      await Future<void>.delayed(Duration.zero);
      expect(events.map((e) => e == null), [false, true, false]);
      await sub.cancel();
    });
    test('không có email hay tên giả của người khác', () async {
      final u = await release().read(authRepositoryProvider).signIn(AuthProviderKind.google);
      expect(u.email, isEmpty);
      expect(u.name, isNot('Quân Phạm'));
    });
  });

  group('không gian cục bộ: lời mời cần máy chủ nên báo chưa khả dụng, không tạo giả', () {
    test('loadInvite và acceptInvite ném WorkspaceException có lý do', () async {
      final r = release().read(workspaceRepositoryProvider);
      await expectLater(r.loadInvite('abc', signedIn: true), throwsA(isA<WorkspaceException>()));
      await expectLater(r.acceptInvite('abc'), throwsA(isA<WorkspaceException>()));
    });
    test('createWorkspace thành công cục bộ (không gọi mạng), tên hợp lệ', () async {
      await release().read(workspaceRepositoryProvider).createWorkspace(name: 'Của tôi', colorIndex: 0, icon: 'folder');
    });
  });

  group('chia sẻ: trả chưa khả dụng (unavailable) thay vì ngoại lệ lạ', () {
    test('mọi thao tác ném ShareException; mã liên kết luôn "không tìm thấy"', () async {
      final r = release().read(shareRepositoryProvider);
      await expectLater(r.load('n1'), throwsA(isA<ShareException>()));
      await expectLater(r.createMemberLink('n1'), throwsA(isA<ShareException>()));
      await expectLater(r.enablePublic('n1'), throwsA(isA<ShareException>()));
      await expectLater(r.disablePublic('n1'), throwsA(isA<ShareException>()));
      expect(await r.resolve('bat-ky'), ShareResolve.notFound);
    });

    testWidgets('bảng Chia sẻ ở release hiện thông báo "chưa khả dụng" có lý do (không lộ ngoại lệ thô)', (tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(
        overrides: [releaseModeProvider.overrideWithValue(true), currentRoleProvider.overrideWith(_Owner.new), shareAvailableProvider.overrideWithValue(true)],
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: ShareNoteSheet(noteId: 'n1', title: 'Họp')),
        ),
      ));
      for (var i = 0; i < 4; i++) {
        await tester.pump(const Duration(milliseconds: 300));
      }
      expect(find.text('Tính năng này chưa khả dụng ở bản này.'), findsOneWidget);
      expect(find.textContaining('Exception'), findsNothing);
      expect(tester.takeException(), isNull);
    });
  });

  test('đồng bộ ở release tắt rõ ràng: cổng máy chủ là "chưa kết nối", không có cổng giả báo thành công', () {
    expect(release().read(remoteGatewayProvider), isA<UnconfiguredRemoteGateway>());
  });

  testWidgets('mở app ở release: /login → đăng nhập cục bộ → /notes không có ngoại lệ chưa bắt', (tester) async {
    tester.view.physicalSize = const Size(402, 874);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(overrides: [releaseModeProvider.overrideWithValue(true)], child: const BestNoteApp()));
    await tester.pump(const Duration(seconds: 1));
    final c = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
    c.read(routerProvider).go('/login');
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    await tester.tap(find.text('Đăng nhập bằng Google'));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(c.read(sessionProvider).signedIn, isTrue);
    c.read(sessionProvider.notifier)
      ..consent()
      ..chooseWorkspace();
    c.read(routerProvider).go('/notes');
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(tester.takeException(), isNull);
    expect(find.text('Ghi chú'), findsWidgets);
  });
}
