import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/providers/entry_providers.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:best_note/features/settings/settings_l10n.dart';
import 'package:best_note/features/settings/settings_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/app_localizations_vi.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

/// Q389: trên trang Cài đặt, bấm mở từng nhóm rồi bấm từng mục (không dùng ô tìm) đều tới đúng màn của mục đó.
void main() {
  setUpAll(loadTestFonts);

  for (final role in [WorkspaceRole.owner, WorkspaceRole.editor, WorkspaceRole.viewer]) {
    testWidgets('mọi mục Cài đặt tới được bằng cách mở nhóm, ${role.name}', (tester) async {
      // Màn rất cao để thấy hết danh sách, khỏi cuộn.
      await tester.binding.setSurfaceSize(const Size(402, 6000));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final c = ProviderContainer(overrides: [
        currentRoleProvider.overrideWith(() => _Role(role)),
        entryAvailableProvider.overrideWith((ref, entry) => true),
      ]);
      addTearDown(c.dispose);
      c.read(sessionProvider.notifier).signIn();
      final routes = {for (final g in settingsGroups) for (final i in g.items) Uri.parse(i.route).path};
      final router = GoRouter(initialLocation: '/settings', routes: [
        GoRoute(path: '/settings', builder: (_, _) => const SettingsPage()),
        for (final r in routes) GoRoute(path: r, builder: (_, s) => Scaffold(body: Text('đích ${s.uri}'))),
      ]);
      addTearDown(router.dispose);
      await tester.pumpWidget(UncontrolledProviderScope(
        container: c,
        child: MaterialApp.router(theme: buildTheme(Brightness.light), locale: const Locale('vi'), supportedLocales: AppLocalizations.supportedLocales, localizationsDelegates: AppLocalizations.localizationsDelegates, routerConfig: router),
      ));
      await tester.pump(const Duration(seconds: 1));
      final l = AppLocalizationsVi();

      Future<void> tap(Finder f) async {
        await tester.tap(f.first);
        await tester.pumpAndSettle();
      }

      var tapped = 0;
      for (final g in settingsGroups) {
        final items = [for (final i in g.items) if (i.visibleTo(role, signedIn: true)) i];
        if (items.isEmpty) continue;
        final header = find.bySemanticsLabel(RegExp('^${RegExp.escape('${l.settingsGroupTitle(g)}. ${l.settingsGroupDesc(g)}')}'));
        if (g.id != 'account') await tap(header); // nhóm Tài khoản mở sẵn
        for (final i in items) {
          final title = RegExp.escape(l.settingsItemTitle(i)), desc = l.settingsItemDesc(i);
          await tap(find.bySemanticsLabel(RegExp(desc == null ? '^$title(\\. |\\n|\$)' : '^$title\\. (.*\\. )?${RegExp.escape(desc)}')).last); // nhóm và mục có thể trùng cả tên lẫn mô tả (Thông báo): mục nằm sau
          expect(find.text('đích ${i.route}'), findsOneWidget, reason: '${g.id}/${i.id}');
          router.pop();
          await tester.pumpAndSettle();
          tapped++;
        }
        await tap(header); // đóng lại
      }
      expect(tapped, greaterThan(20));
    });
  }
}
