import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_workspace_repository.dart';
import 'package:best_note/features/workspace/join_page.dart';
import 'package:best_note/features/workspace/providers.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q282: thiếu tên người mời hay email thì màn lời mời nói câu trung tính, không chừa chỗ trống trong câu.
final vi = lookupAppLocalizations(const Locale('vi'));

Future<void> _show(WidgetTester tester, InviteStatus s) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: buildTheme(Brightness.light),
    home: JoinView(invite: Invite(status: s, role: WorkspaceRole.editor), offline: false, onClose: () {}, onLogin: () {}, onJoin: () async {}, onOpenNotes: () {}, onAsk: (_, _) async => true),
  ));
  await tester.pump();
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('hết hạn: câu và nút trung tính, bấm xong báo đã chia sẻ', (tester) async {
    await _show(tester, InviteStatus.expired);
    expect(find.text(vi.wsfInviteExpiredTextPlain), findsOneWidget);
    await tester.tap(find.text(vi.wsfAskNewLinkPlain));
    await tester.pump(const Duration(seconds: 1));
    expect(find.text(vi.wsfAskShared), findsOneWidget);
  });

  testWidgets('thu hồi: nút trung tính', (tester) async {
    await _show(tester, InviteStatus.revoked);
    expect(find.text(vi.wsfAskNewInvitePlain), findsOneWidget);
  });

  testWidgets('sai tài khoản: không có email thì không nhắc email', (tester) async {
    await _show(tester, InviteStatus.wrongAccount);
    expect(find.text(vi.wsfWrongAccountPlain), findsOneWidget);
  });

  testWidgets('kho giả (bản gỡ lỗi) vẫn đưa dữ liệu mẫu cho mọi trạng thái', (tester) async {
    final repo = FakeWorkspaceRepository();
    for (final token in ['invalid', 'expired', 'revoked', 'member', 'wrong', 'viewer', 'commenter', 'ok']) {
      final f = repo.loadInvite(token, signedIn: true);
      await tester.pump(const Duration(seconds: 1));
      expect((await f).inviterName, isNotEmpty, reason: token);
    }
    final f = repo.loadInvite('ok', signedIn: false);
    await tester.pump(const Duration(seconds: 1));
    expect((await f).status, InviteStatus.needLogin);
  });
}
