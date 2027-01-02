import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/settings/setting_scopes.dart';
import 'package:best_note/features/settings/offline_prefs_page.dart';
import 'package:best_note/features/settings/scopes_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q255: màn "Dùng khi không có mạng" chỉ nói điều app làm thật (đồng bộ tải toàn bộ, không lọc theo không gian hay tháng).
const _promises = {'vi': ['Chọn', 'giữ sẵn'], 'en': ['Choose', 'Preload'], 'ja': ['選', '事前']};

Future<ProviderContainer> _open(WidgetTester tester, Widget page, {required SyncBlock block, String lang = 'vi', bool saved = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 2600));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  final c = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(prefs), syncBlockProvider.overrideWithValue(block)]);
  addTearDown(c.dispose);
  c.listen(scopedSettingsProvider, (_, _) {});
  if (saved) {
    c.read(scopedSettingsProvider.notifier).set(defOfflineMonths, 12);
    c.read(scopedSettingsProvider.notifier).set(defOfflineWorkspaces, ['w1']);
  }
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(locale: Locale(lang), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, theme: buildTheme(Brightness.light), home: page),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  return c;
}

void main() {
  setUpAll(loadTestFonts);

  for (final lang in _promises.keys) {
    for (final block in [SyncBlock.none, SyncBlock.notRealAccount]) {
      testWidgets('không còn lựa chọn không có tác dụng ($lang, ${block.name}), kể cả khi đã lưu lựa chọn cũ', (tester) async {
        await _open(tester, const OfflinePrefsPage(), block: block, lang: lang, saved: true);
        expect(tester.takeException(), isNull);
        expect(find.byType(Switch), findsNothing);
        for (final m in [1, 3, 6, 12]) {
          expect(find.byKey(Key('offline-months-$m')), findsNothing);
        }
        expect(find.byKey(const Key('offline-reset')), findsNothing);
        for (final word in _promises[lang]!) {
          expect(find.textContaining(word), findsNothing, reason: word);
        }
        expect(find.byKey(const Key('offline-open-storage')), findsOneWidget);
      });
    }
  }

  testWidgets('đồng bộ đang chạy thì nói tải toàn bộ mọi không gian; chưa chạy thì chỉ nói dữ liệu nằm trên máy', (tester) async {
    await _open(tester, const OfflinePrefsPage(), block: SyncBlock.none);
    expect(find.textContaining('mọi không gian'), findsOneWidget);
    await _open(tester, const OfflinePrefsPage(), block: SyncBlock.disabled);
    expect(find.textContaining('mọi không gian'), findsNothing);
    expect(find.textContaining('nằm trên máy này'), findsOneWidget);
  });

  testWidgets('trang phạm vi cài đặt không liệt kê hai lựa chọn đã bỏ', (tester) async {
    await _open(tester, const ScopesPage(), block: SyncBlock.none, saved: true);
    expect(find.byKey(const Key('scope-row-offline_months')), findsNothing);
    expect(find.byKey(const Key('scope-row-offline_workspaces')), findsNothing);
    expect(find.byKey(const Key('scope-row-dark_theme')), findsWidgets);
  });
}
