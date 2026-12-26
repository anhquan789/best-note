import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/features/workspace/join_page.dart';
import 'package:best_note/features/workspace/providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

Widget host(Widget child, {bool dark = false, double scale = 1}) => MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: child,
    );

JoinView view(InviteStatus s, {bool offline = false, WorkspaceRole role = WorkspaceRole.editor, Future<void> Function()? onJoin}) => JoinView(
      invite: Invite(status: s, role: role, workspaceName: 'Studio Hoa Mai', inviterName: 'Linh Trần', memberCount: 6, sentTo: 'yamada@example.com', currentEmail: 'quan@example.com'),
      offline: offline,
      onClose: () {},
      onLogin: () {},
      onJoin: onJoin ?? () async {},
      onOpenNotes: () {},
      onAsk: (_, _) async => true,
    );

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  // Golden sáng/tối cho mỗi trạng thái của ws-join.
  const states = {
    'default': InviteStatus.valid,
    'need-login': InviteStatus.needLogin,
    'expired': InviteStatus.expired,
    'revoked': InviteStatus.revoked,
    'already-member': InviteStatus.alreadyMember,
    'wrong-account': InviteStatus.wrongAccount,
    'not-found': InviteStatus.notFound,
  };
  for (final e in states.entries) {
    for (final dark in [false, true]) {
      testWidgets('golden join ${e.key} ${dark ? 'dark' : 'light'}', (tester) async {
        await tester.binding.setSurfaceSize(const Size(402, 874));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        await tester.pumpWidget(host(view(e.value), dark: dark));
        await tester.pump();
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/join_${e.key}_${dark ? 'dark' : 'light'}.png'));
      });
    }
  }

  // Cỡ chữ 200%: không tràn ở mọi trạng thái.
  for (final e in states.entries) {
    testWidgets('join ${e.key} ở 200% không tràn', (tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(host(view(e.value), scale: 2));
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('ngoại tuyến: hiện banner và khóa thanh trượt', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var joined = false;
    await tester.pumpWidget(host(view(InviteStatus.valid, offline: true, onJoin: () async => joined = true)));
    expect(find.text('Cần có mạng để tham gia'), findsWidgets);
    await tester.tap(find.bySemanticsLabel('Trượt hoặc chạm để tham gia'));
    await tester.pump(const Duration(seconds: 1));
    expect(joined, isFalse);
  });

  testWidgets('chạm nút tròn thì tham gia và hiện màn chào mừng', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(host(view(InviteStatus.valid)));
    await tester.tap(find.bySemanticsLabel('Trượt hoặc chạm để tham gia'));
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Chào mừng đến Studio Hoa Mai!'), findsOneWidget);
    expect(find.text('Mở ghi chú'), findsOneWidget);
  });

  testWidgets('tham gia lỗi mạng: hiện lỗi, vẫn ở màn lời mời để thử lại', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(host(view(InviteStatus.valid, onJoin: () async => throw const WorkspaceException('Mất mạng'))));
    await tester.tap(find.bySemanticsLabel('Trượt hoặc chạm để tham gia'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Mất mạng'), findsOneWidget);
    expect(find.text('Chào mừng đến Studio Hoa Mai!'), findsNothing);
  });

  testWidgets('hết hạn: nút xin liên kết mới chuyển sang đã chia sẻ', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(host(view(InviteStatus.expired)));
    await tester.tap(find.text('Nhắn Linh Trần xin liên kết mới'));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Đã chia sẻ lời nhắn'), findsOneWidget);
  });

  testWidgets('vùng chạm các nút ≥ 44dp', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final handle = tester.ensureSemantics();
    for (final s in [InviteStatus.valid, InviteStatus.needLogin, InviteStatus.expired, InviteStatus.wrongAccount]) {
      await tester.pumpWidget(host(view(s)));
      final buttons = tester.semantics.simulatedAccessibilityTraversal().where((n) => n.flagsCollection.isButton).toList();
      expect(buttons, isNotEmpty, reason: '$s phải có nút');
      for (final n in buttons) {
        expect(n.rect.height, greaterThanOrEqualTo(44), reason: '$s: ${n.label}');
      }
    }
    handle.dispose();
  });
}
