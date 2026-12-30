// Ghi chú vừa tạo (đường dẫn chưa có mã) mà lần gửi bị từ chối do hạ quyền: thẻ "bị từ chối" phải hiện ngay (#832).
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/rejected_resolver.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
  void demote() => state = WorkspaceRole.viewer;
}

const _demoted = RejectedChange(opId: 'op1', title: 'Ghi chú mới', reason: 'permission-denied', lines: ['Chữ tôi đã gõ'], canKeepAsNote: true);

void main() {
  setUpAll(loadTestFonts);

  testWidgets('ghi chú vừa tạo bị từ chối khi hạ quyền thì hiện thẻ sao chép bản nháp', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final container = ProviderContainer(overrides: [
      noteDocumentsRepositoryProvider.overrideWithValue(FakeNoteDocumentsRepository()),
      currentRoleProvider.overrideWith(_Role.new),
      noteRejectedProvider.overrideWith((ref, id) async => id.isEmpty ? null : _demoted),
    ]);
    addTearDown(container.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      container: container,
      child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: EditorPage(args: EditorArgs(noteId: '')))),
    ));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.enterText(find.byType(TextField).first, 'Ghi chú mới');
    await tester.pump(autosaveDelay);
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Chữ tôi đã gõ'), findsNothing);

    (container.read(currentRoleProvider.notifier) as _Role).demote();
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.text('Chữ tôi đã gõ'), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });
}
