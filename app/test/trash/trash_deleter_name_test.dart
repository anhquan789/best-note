import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:best_note/data/repositories/trash_repository.dart';
import 'package:best_note/features/trash/trash_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q266: dòng "ai đã xóa" không bao giờ hiện mã người dùng.
class _Repo implements TrashRepository {
  @override
  Future<List<TrashedNote>> load() async => [
        for (final (i, by) in ['u1', 'local', 'u2', 'kQ9xZ7uid'].indexed)
          TrashedNote(id: 't$i', title: 'Ghi chú $i', preview: '', deletedBy: by, trashedAt: DateTime.now().toUtc().subtract(Duration(days: i + 1))),
      ];
  @override
  Future<void> restore(String id) async {}
  @override
  Future<void> undoRestore(String id) async {}
  @override
  Future<void> purge(String id) async {}
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('mình thì "Bạn", thành viên khác ghi tên, không tra được thì câu chung', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 1600));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [trashRepositoryProvider.overrideWithValue(_Repo())],
      child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: TrashPage())),
    ));
    for (var i = 0; i < 4; i++) {
      await tester.pump(const Duration(milliseconds: 400));
    }
    expect(find.textContaining('Bạn đã xóa'), findsNWidgets(2));
    expect(find.textContaining('Linh Trần đã xóa'), findsOneWidget);
    expect(find.textContaining(RegExp('^Đã xóa · ')), findsOneWidget);
    for (final code in ['u1 ', 'u2 ', 'local', 'kQ9xZ7uid']) {
      expect(find.textContaining(code), findsNothing, reason: code);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });
}
