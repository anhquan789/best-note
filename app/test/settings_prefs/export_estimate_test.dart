import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/features/settings/export_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart' show TestOffline, TestRole;

/// Q74 (SCR-SET-EXPORT): khối "Dung lượng ước tính" đổi theo lựa chọn dữ liệu và định dạng; không chọn gì thì "Chưa chọn gì" và nút bị vô hiệu.
/// Ước tính giả: ghi chú 1.500.000 B, sự kiện 500.000 B; định dạng "cả hai" gấp đôi.
int _fake(ExportInclude i, ExportFormat f) => ((i.notes ? 1500000 : 0) + (i.events ? 500000 : 0)) * (f == ExportFormat.both ? 2 : 1);

Future<void> _open(WidgetTester tester, {String lang = 'vi', Brightness b = Brightness.light, double scale = 1}) async {
  tester.view.physicalSize = const Size(402, 1400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(
    overrides: [
      offlineProvider.overrideWith(() => TestOffline(false)),
      currentRoleProvider.overrideWith(() => TestRole(WorkspaceRole.owner)),
      releaseModeProvider.overrideWithValue(false),
      workspaceExportSizeProvider.overrideWithValue((i, f) async => _fake(i, f)),
    ],
    child: MaterialApp(
      theme: buildTheme(b),
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: const ExportPage(),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> _tap(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
}

String _est(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('export-estimate-value'))).data!;

void main() {
  setUpAll(loadTestFonts);

  testWidgets('vi: số đổi theo lựa chọn và định dạng; dấu phẩy thập phân', (tester) async {
    await _open(tester);
    expect(_est(tester), '~ 1,9 MB'); // 2.000.000 B
    await _tap(tester, 'export-events-switch');
    expect(_est(tester), '~ 1,4 MB'); // 1.500.000 B
    await _tap(tester, 'export-fmt-both');
    expect(_est(tester), '~ 2,9 MB'); // 3.000.000 B
    await _tap(tester, 'export-notes-switch');
    expect(find.byKey(const Key('export-estimate-none')), findsOneWidget);
    expect(find.text('Chưa chọn gì'), findsOneWidget);
    expect(find.byKey(const Key('export-estimate-value')), findsNothing);
  });

  testWidgets('không chọn gì: nút Tạo tệp xuất bị vô hiệu, bật lại thì dùng được', (tester) async {
    await _open(tester);
    await _tap(tester, 'export-notes-switch');
    await _tap(tester, 'export-events-switch');
    final btn = find.byKey(const Key('export-create'));
    await tester.ensureVisible(btn);
    await tester.tap(btn, warnIfMissed: false);
    await tester.pump();
    expect(find.byKey(const Key('export-running')), findsNothing, reason: 'không chọn gì thì bấm không chạy xuất');
    await _tap(tester, 'export-notes-switch');
    expect(_est(tester), '~ 1,4 MB');
  });

  testWidgets('en và ja: dấu thập phân là dấu chấm, chữ theo ngôn ngữ', (tester) async {
    await _open(tester, lang: 'en');
    expect(_est(tester), '~ 1.9 MB');
    expect(find.text('Estimated size'), findsOneWidget);
    await _tap(tester, 'export-notes-switch');
    await _tap(tester, 'export-events-switch');
    expect(find.text('Nothing selected'), findsOneWidget);
    await tester.pumpWidget(const SizedBox()); // bỏ trạng thái cũ trước khi mở lại ở ngôn ngữ khác
    await _open(tester, lang: 'ja');
    expect(_est(tester), '~ 1.9 MB');
    expect(find.text('推定サイズ'), findsOneWidget);
    await _tap(tester, 'export-notes-switch');
    await _tap(tester, 'export-events-switch');
    expect(find.text('未選択'), findsOneWidget);
  });

  for (final lang in ['vi', 'ja']) {
    for (final dark in [false, true]) {
      testWidgets('$lang ${dark ? 'tối' : 'sáng'} chữ 200%: khối ước tính không tràn', (tester) async {
        await _open(tester, lang: lang, b: dark ? Brightness.dark : Brightness.light, scale: 2);
        expect(find.byKey(const Key('export-estimate')), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
