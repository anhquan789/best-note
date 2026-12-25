import 'dart:io';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/connectivity_banner.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/connectivity_states.dart';
import 'package:best_note/features/folders/folders_page.dart';
import 'package:best_note/features/settings/offline_actions_page.dart';
import 'package:best_note/features/settings/sync_settings_page.dart';
import 'package:best_note/features/tags/tags_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Offline extends OfflineNotifier {
  @override
  bool build() => true;
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Các câu hứa "sẽ đồng bộ / gửi / gộp khi có mạng": chỉ được dùng qua `offlineCopy` (quyết định theo `syncBlockProvider`).
const _promises = [
  'quickOffline', 'quickSyncLater', 'newNoteOffline', 'calQuickOffline', 'calQuickSavedOffline', 'meetTasksOffline', 'calOfflineOfflineHint', 'planLimitOffline',
  'settingsSyncRuleNone', 'settingsMoreOfflineLead', 'settingsMoreScopesOffline', 'settingsM2LogOffline', 'settingsM2StudioOffline', 'tagsOffline', 'foldersOffline',
  'seriesOfflineBanner', 'connectivityOfflineBanner', 'connectivityResultNow', 'edPageOfflineBanner', 'attachmentOffline',
  // Qua lớp chuỗi riêng của trình soạn.
  'savedOffline', 'toEventOffline', 'edPres.offline',
];

/// Ngoại lệ có lý do.
const _allowed = {
  'lib/features/editor/meeting_mode_strings.dart': 'khai báo chuỗi; nơi dùng mới bị quét',
  'lib/features/editor/presence_strings.dart': 'khai báo chuỗi; nơi dùng mới bị quét',
  'lib/features/settings/merge_lab_page.dart': 'màn thử gộp (mô phỏng), không nói về dữ liệu thật',
};

Future<void> _pump(WidgetTester tester, Widget page, {required SyncBlock block, required String lang, bool owner = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [offlineProvider.overrideWith(_Offline.new), syncBlockProvider.overrideWithValue(block), if (owner) currentRoleProvider.overrideWith(_Owner.new)],
    child: MaterialApp(
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(Brightness.light),
      home: Scaffold(body: page),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  setUpAll(loadTestFonts);

  test('không màn nào dùng thẳng câu hứa đồng bộ', () {
    final bad = <String>[];
    for (final f in Directory('lib').listSync(recursive: true).whereType<File>()) {
      final path = f.path.replaceAll('\\', '/');
      if (!path.endsWith('.dart') || path.startsWith('lib/l10n/') || _allowed.containsKey(path)) continue;
      for (final (i, line) in f.readAsLinesSync().indexed) {
        for (final k in _promises) {
          if (RegExp('\\.${RegExp.escape(k)}\\b').hasMatch(line) && !line.contains('offlineCopy(')) bad.add('$path:${i + 1} $k');
        }
      }
    }
    expect(bad, isEmpty);
  });

  const local = {'vi': 'Ngoại tuyến — thay đổi lưu trên máy này', 'en': 'Offline — changes are saved on this device', 'ja': 'オフライン — 変更はこの端末に保存されます'};
  final pages = <String, (Widget, String Function(AppLocalizations))>{
    'thẻ': (const TagsPage(), (l) => l.tagsOffline),
    'thư mục': (const FoldersPage(), (l) => l.foldersOffline),
    'thanh kết nối': (const ConnectivityBanner(kind: BannerKind.offline), (l) => l.connectivityOfflineBanner),
  };
  for (final lang in local.keys) {
    final l = lookupAppLocalizations(Locale(lang));
    for (final MapEntry(key: name, value: (page, promise)) in pages.entries) {
      for (final block in [SyncBlock.disabled, SyncBlock.notRealAccount]) {
        testWidgets('$name, đồng bộ chưa chạy được (${block.name}, $lang): không hứa đồng bộ', (tester) async {
          await _pump(tester, page, block: block, lang: lang);
          expect(find.text(local[lang]!), findsOneWidget);
          expect(find.text(promise(l)), findsNothing);
        });
      }
      testWidgets('$name, đồng bộ đang chạy ($lang): giữ câu cũ', (tester) async {
        await _pump(tester, page, block: SyncBlock.none, lang: lang);
        expect(find.text(promise(l)), findsOneWidget);
      });
    }
  }

  // Hai chỗ này nói về việc SẼ làm, không phải việc vừa lưu xong: không được ghi "Đã lưu".
  for (final lang in local.keys) {
    final l = lookupAppLocalizations(Locale(lang));
    testWidgets('màn "làm được gì khi mất mạng", đồng bộ chưa chạy được ($lang): nói làm được ngay, không ghi "đã lưu"', (tester) async {
      await _pump(tester, const OfflineActionsPage(), block: SyncBlock.disabled, lang: lang, owner: true);
      final edit = find.byKey(const Key('action-edit'));
      await tester.scrollUntilVisible(edit, 200, scrollable: find.byType(Scrollable).first);
      await tester.tap(edit);
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.textContaining(l.connectivityResultNowLocal), findsWidgets);
      expect(find.textContaining(l.savedLocalOnly), findsNothing);
      expect(find.textContaining(l.connectivityResultNow), findsNothing);
    });
    testWidgets('quy tắc đồng bộ khi không có mạng, đồng bộ chưa chạy được ($lang): giữ lại trên máy', (tester) async {
      await _pump(tester, const SyncSettingsPage(), block: SyncBlock.disabled, lang: lang);
      await tester.scrollUntilVisible(find.textContaining(l.settingsSyncRuleNoneLocal), 200, scrollable: find.byType(Scrollable).first);
      expect(find.textContaining(l.savedLocalOnly), findsNothing);
    });
  }
}
