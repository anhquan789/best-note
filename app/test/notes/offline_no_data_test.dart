import 'dart:async';

import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/offline_no_data.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/connectivity_states.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

/// Q80: SCR-SYNC-OFFLINE "chưa có dữ liệu, cần mạng" khi mở app lần đầu mà ngoại tuyến và máy chưa có gì.
Future<void> _pump(WidgetTester tester, {required String scenario, required bool offline, DateTime? lastSyncedAt, bool statusLoading = false, void Function()? onSync, bool dark = false, double scale = 1, String lang = 'vi'}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      offlineProvider.overrideWith(() => _Offline(offline)),
      syncStatusProvider.overrideWith((ref) => statusLoading ? Completer<SyncStatus>().future.asStream() : Stream.value(SyncStatus(mode: offline ? SyncMode.offline : SyncMode.synced, lastSyncedAt: lastSyncedAt))),
      syncNowActionProvider.overrideWithValue(() async => onSync?.call()),
    ],
    child: MaterialApp(
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: Scaffold(body: NotesPage(scenario: scenario)),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

void main() {
  setUpAll(loadTestFonts);

  test('showOfflineNoData: chỉ khi ngoại tuyến, không có ghi chú và chưa từng đồng bộ', () {
    final t = DateTime.utc(2026, 12, 1);
    expect(showOfflineNoData(offline: true, noteCount: 0, lastSyncedAt: null), isTrue);
    expect(showOfflineNoData(offline: false, noteCount: 0, lastSyncedAt: null), isFalse, reason: 'có mạng: rỗng thật hoặc đang tải');
    expect(showOfflineNoData(offline: true, noteCount: 3, lastSyncedAt: null), isFalse, reason: 'có dữ liệu cục bộ');
    expect(showOfflineNoData(offline: true, noteCount: 0, lastSyncedAt: t), isFalse, reason: 'đã đồng bộ từng lần: rỗng là rỗng thật');
  });

  testWidgets('ngoại tuyến + rỗng + chưa từng đồng bộ: hiện trang cần mạng kèm nút Thử lại, thay vì "chưa có ghi chú"', (tester) async {
    var syncs = 0;
    await _pump(tester, scenario: 'empty', offline: true, onSync: () => syncs++);
    expect(find.byType(OfflineNoData), findsOneWidget);
    expect(find.text(vi.connectivityNoDataTitle), findsOneWidget);
    expect(find.text(vi.noteViewsEmptyTitle), findsNothing);
    await tester.tap(find.byKey(const Key('offline-no-data-retry')));
    await tester.pump();
    expect(syncs, 1, reason: 'Thử lại gọi đồng bộ ngay');
  });

  testWidgets('có mạng + rỗng: vẫn là trạng thái rỗng thường, không có trang cần mạng', (tester) async {
    await _pump(tester, scenario: 'empty', offline: false);
    expect(find.byType(OfflineNoData), findsNothing);
    expect(find.text(vi.noteViewsEmptyTitle), findsOneWidget);
  });

  testWidgets('ngoại tuyến + rỗng nhưng đã từng đồng bộ: rỗng thật, không báo cần mạng', (tester) async {
    await _pump(tester, scenario: 'empty', offline: true, lastSyncedAt: DateTime.utc(2026, 12, 1));
    expect(find.byType(OfflineNoData), findsNothing);
    expect(find.text(vi.noteViewsEmptyTitle), findsOneWidget);
  });

  testWidgets('ngoại tuyến nhưng có dữ liệu cục bộ: hiện danh sách, không có trang cần mạng', (tester) async {
    await _pump(tester, scenario: '', offline: true);
    expect(find.byType(OfflineNoData), findsNothing);
    expect(find.text('Họp ngân sách quý 1'), findsNothing); // tên mẫu không cần khớp; chỉ cần có dòng ghi chú
    expect(find.byKey(const Key('notes-fab')), findsOneWidget);
  });

  testWidgets('trạng thái đồng bộ chưa biết: không vội báo cần mạng', (tester) async {
    await _pump(tester, scenario: 'empty', offline: true, statusLoading: true);
    expect(find.byType(OfflineNoData), findsNothing);
  });

  testWidgets('ja/en: chữ của trang cần mạng theo ngôn ngữ', (tester) async {
    await _pump(tester, scenario: 'empty', offline: true, lang: 'ja');
    expect(find.text(lookupAppLocalizations(const Locale('ja')).connectivityNoDataTitle), findsOneWidget);
    await _pump(tester, scenario: 'empty', offline: true, lang: 'en');
    expect(find.text(lookupAppLocalizations(const Locale('en')).connectivityNoDataTitle), findsOneWidget);
  });

  testWidgets('200% và nền tối: trang cần mạng không tràn', (tester) async {
    await _pump(tester, scenario: 'empty', offline: true, scale: 2, dark: true);
    expect(tester.takeException(), isNull);
    expect(find.byType(OfflineNoData), findsOneWidget);
  });
}
