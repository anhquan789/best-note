import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/features/calendar/calendar_offline_page.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:best_note/features/sync/sync_pending_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

final _at = DateTime.utc(2026, 12, 5, 9);
SyncStatus _status({SyncMode mode = SyncMode.synced, int pending = 0, int conflicts = 0, int rejected = 0, bool synced = true}) =>
    SyncStatus(mode: mode, pending: pending, conflicts: conflicts, rejected: rejected, lastSyncedAt: synced ? _at : null);

Future<void> _pump(WidgetTester tester, {required Widget page, String lang = 'vi', SyncBlock block = SyncBlock.none, SyncStatus? status, bool offline = false, int sharedRejected = 0, double width = 402, double scale = 1}) async {
  await tester.binding.setSurfaceSize(Size(width, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(initialLocation: '/page', routes: [
    GoRoute(path: '/page', builder: (_, _) => Scaffold(body: page)),
    GoRoute(path: '/notes/sync', builder: (_, _) => const Scaffold(body: Text('TRUNG-TAM'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      offlineProvider.overrideWith(() => _Offline(offline)),
      syncBlockProvider.overrideWithValue(block),
      syncStatusProvider.overrideWith((ref) => Stream.value(status ?? _status())),
      syncQueueProvider.overrideWith((ref) async => const []),
      sharedRejectedCountProvider.overrideWith((ref) async => sharedRejected),
      sharedConflictCountProvider.overrideWith((ref) async => 0),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      locale: Locale(lang),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(Brightness.light),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

const _pill = Key('notes-sync-pill');
String _text(WidgetTester tester) => tester.widget<Text>(find.descendant(of: find.byKey(_pill), matching: find.byType(Text))).data!;

typedef _Case = ({String name, SyncBlock block, SyncStatus status, bool offline, int shared, String Function(AppLocalizations l) expected});

final _cases = <_Case>[
  (name: 'đã đồng bộ thật', block: SyncBlock.none, status: _status(), offline: false, shared: 0, expected: (l) => l.notesSynced),
  for (final b in [SyncBlock.notRealAccount, SyncBlock.noConsent, SyncBlock.disabled, SyncBlock.noServer])
    (name: 'chưa đồng bộ được (${b.name})', block: b, status: _status(), offline: false, shared: 0, expected: (l) => l.settingsSyncLocalOnly),
  (name: 'chưa đồng bộ lần nào', block: SyncBlock.none, status: _status(synced: false), offline: false, shared: 0, expected: (l) => l.syncLastNever),
  (name: 'còn chờ gửi', block: SyncBlock.none, status: _status(mode: SyncMode.pending, pending: 2), offline: false, shared: 0, expected: (l) => l.syncHeadPending(2)),
  (name: 'đang đồng bộ', block: SyncBlock.none, status: _status(mode: SyncMode.syncing), offline: false, shared: 0, expected: (l) => l.settingsStatusSyncing),
  (name: 'lỗi', block: SyncBlock.none, status: _status(mode: SyncMode.error), offline: false, shared: 0, expected: (l) => l.settingsStatusError),
  (name: 'xung đột', block: SyncBlock.none, status: _status(mode: SyncMode.pending, conflicts: 1), offline: false, shared: 0, expected: (l) => l.syncHeadNeedsReview),
  (name: 'bị từ chối', block: SyncBlock.none, status: _status(mode: SyncMode.pending, rejected: 1), offline: false, shared: 0, expected: (l) => l.syncHeadNeedsReview),
  (name: 'bị từ chối ở không gian chung', block: SyncBlock.none, status: _status(), offline: false, shared: 1, expected: (l) => l.syncHeadNeedsReview),
  (name: 'ngoại tuyến', block: SyncBlock.none, status: _status(mode: SyncMode.offline), offline: true, shared: 0, expected: (l) => l.notesOffline),
  (name: 'ngoại tuyến còn chờ', block: SyncBlock.none, status: _status(mode: SyncMode.offline, pending: 3), offline: true, shared: 0, expected: (l) => l.settingsSyncOfflinePending(3)),
];

void main() {
  setUpAll(loadTestFonts);

  for (final lang in ['vi', 'en', 'ja']) {
    final l = lookupAppLocalizations(Locale(lang));
    for (final c in _cases) {
      testWidgets('viên trạng thái ở Ghi chú: ${c.name} ($lang)', (tester) async {
        await _pump(tester, page: const NotesPage(), lang: lang, block: c.block, status: c.status, offline: c.offline, sharedRejected: c.shared);
        expect(_text(tester), c.expected(l));
      });
    }
  }

  testWidgets('chạm viên mở trung tâm đồng bộ, vùng chạm đủ 44', (tester) async {
    await _pump(tester, page: const NotesPage(), block: SyncBlock.disabled);
    expect(tester.getSize(find.byKey(_pill)).height, greaterThanOrEqualTo(44));
    await tester.tap(find.byKey(_pill));
    await tester.pumpAndSettle();
    expect(find.text('TRUNG-TAM'), findsOneWidget);
  });

  for (final (lang, scale) in [('vi', 1.0), ('en', 1.0), ('ja', 1.0), ('vi', 2.0), ('en', 2.0), ('ja', 2.0)]) {
    testWidgets('300 px không tràn ($lang, chữ ${scale}x)', (tester) async {
      await _pump(tester, page: const NotesPage(), lang: lang, width: 300, scale: scale, status: _status(mode: SyncMode.pending, conflicts: 1));
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('Lịch ngoại tuyến: đồng bộ tắt thì không ghi "đã đồng bộ xong"', (tester) async {
    final vi = lookupAppLocalizations(const Locale('vi'));
    await _pump(tester, page: const CalendarOfflinePage(), block: SyncBlock.disabled);
    expect(find.text(vi.calOfflineAllSynced), findsNothing);
    expect(find.text(vi.settingsSyncLocalOnly), findsOneWidget);
    expect(find.text(vi.calOfflineSyncNow), findsNothing);
  });

  testWidgets('Lịch ngoại tuyến: chưa đồng bộ lần nào / lỗi thì không ghi "đã đồng bộ xong"', (tester) async {
    final vi = lookupAppLocalizations(const Locale('vi'));
    for (final (s, label) in [(_status(synced: false), vi.syncLastNever), (_status(mode: SyncMode.error), vi.settingsStatusError)]) {
      await _pump(tester, page: const CalendarOfflinePage(), status: s);
      expect(find.text(vi.calOfflineAllSynced), findsNothing);
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('Thay đổi chưa đồng bộ: đồng bộ tắt, hàng đợi rỗng thì không ghi "đã đồng bộ tất cả"', (tester) async {
    final vi = lookupAppLocalizations(const Locale('vi'));
    await _pump(tester, page: const SyncPendingPage(), block: SyncBlock.disabled, status: _status(mode: SyncMode.disabled, synced: false));
    expect(find.text(vi.syncPendingAllSentTitle), findsNothing);
    expect(find.text(vi.syncPHeadAllSyncedText), findsNothing);
    expect(find.text(vi.syncHeadDisabled), findsOneWidget);
  });
}
