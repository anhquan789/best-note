import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'workspace_danger_pages_test.dart' show pump, settle;

/// Q317: trình đọc màn hình, công tắc và giọng nói không "giữ" được, nên nút giữ để chuyển quyền phải mở hộp xác nhận khi được chạm.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('chuyển quyền qua cây trợ năng: mở hộp xác nhận; Hủy thì không đổi, đồng ý thì chuyển', (tester) async {
    final handle = tester.ensureSemantics();
    final (c, _) = await pump(tester, start: '/settings/workspace/transfer/confirm?to=u3');
    await tester.ensureVisible(find.byKey(const Key('transfer-hold')));
    await tester.pump();
    final button = find.semantics.byLabel('Giữ để chuyển quyền');

    tester.semantics.tap(button);
    await settle(tester);
    expect(find.byKey(const Key('hold-alt-dialog')), findsOneWidget);
    expect(find.textContaining('không tự lấy lại được'), findsWidgets);
    await tester.tap(find.byKey(const Key('hold-alt-cancel')));
    await settle(tester);
    expect(c.read(currentRoleProvider), WorkspaceRole.owner);

    tester.semantics.tap(button);
    await settle(tester);
    await tester.tap(find.byKey(const Key('hold-alt-confirm')));
    await tester.pump(const Duration(seconds: 1));
    await settle(tester);
    expect(c.read(currentRoleProvider), WorkspaceRole.admin);
    handle.dispose();
  });
}
