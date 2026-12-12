import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

Future<ProviderContainer> pumpApp(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [currentRoleProvider.overrideWith(_Role.new)]);
  addTearDown(c.dispose);
  c.read(sessionProvider.notifier)
    ..signIn()
    ..consent()
    ..chooseWorkspace();
  c.read(scopedSettingsProvider.notifier).setupOffered(); // gợi ý thiết lập lần đầu không phải đối tượng của bài kiểm này
  await tester.pumpWidget(UncontrolledProviderScope(container: c, child: const BestNoteApp()));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  return c;
}

Future<void> go(WidgetTester tester, ProviderContainer c, String loc) async {
  c.read(routerProvider).go(loc);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

String path(ProviderContainer c) => c.read(routerProvider).state.uri.path;

/// Ghi chú khóa chưa mở: mọi màn con của ghi chú (xuất, tìm, phiên bản…) quay về màn khóa, không lộ nội dung qua đường tắt.
void main() {
  setUpAll(loadTestFonts);

  testWidgets('ghi chú khóa chưa mở: đi thẳng tới màn con bị đưa về màn khóa của ghi chú', (tester) async {
    final c = await pumpApp(tester);
    c.read(noteLockSettingsProvider.notifier).set('n1', const NoteLockSettings(enabled: true));
    for (final sub in ['export', 'find', 'versions', 'links', 'checkdue', 'attachments', 'access']) {
      await go(tester, c, '/notes/edit/n1/$sub');
      expect(path(c), '/notes/edit/n1', reason: sub);
      expect(find.byKey(const Key('note-lock-cover')), findsOneWidget, reason: sub);
    }
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('mở khóa xong thì vào được màn con; ghi chú không khóa không bị chặn', (tester) async {
    final c = await pumpApp(tester);
    c.read(noteLockSettingsProvider.notifier).set('n1', const NoteLockSettings(enabled: true));
    await go(tester, c, '/notes/edit/n1');
    await tester.tap(find.byKey(const Key('note-lock-unlock')));
    await tester.pump(const Duration(milliseconds: 400));
    await go(tester, c, '/notes/edit/n1/export');
    expect(path(c), '/notes/edit/n1/export');
    await go(tester, c, '/notes/edit/n2/export');
    expect(path(c), '/notes/edit/n2/export');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });
}
