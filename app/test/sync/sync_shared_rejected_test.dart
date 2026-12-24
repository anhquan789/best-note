import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/features/sync/sync_status_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

final vi = lookupAppLocalizations(const Locale('vi'));

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  Future<void> pump(WidgetTester tester, {required int own, required int shared, bool dark = false}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer(overrides: [
      syncStatusProvider.overrideWith((ref) => Stream.value(SyncStatus(mode: SyncMode.synced, rejected: own))),
      syncQueueProvider.overrideWith((ref) async => const <OutboxOp>[]),
      sharedRejectedCountProvider.overrideWith((ref) async => shared),
    ]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(
      key: UniqueKey(),
      container: c,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(dark ? Brightness.dark : Brightness.light),
        locale: const Locale('vi'),
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        home: const Scaffold(body: SyncStatusPage()),
      ),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
  }

  Finder countIn(String n) => find.descendant(of: find.byKey(const ValueKey('sync-row-rejected')), matching: find.text(n));

  testWidgets('đếm cả không gian chung và nói rõ trong dòng phụ', (tester) async {
    await pump(tester, own: 1, shared: 2);
    expect(countIn('3'), findsOneWidget);
    expect(find.text(vi.syncRejectedSharedSub), findsOneWidget);
    // Còn thay đổi bị từ chối thì không được nói "mọi thay đổi đã lên máy chủ".
    expect(find.text(vi.syncHeadSynced), findsNothing);
    expect(find.text(vi.syncHeadNeedsReview), findsOneWidget);
  });

  testWidgets('không có ở không gian chung: như cũ', (tester) async {
    await pump(tester, own: 1, shared: 0);
    expect(countIn('1'), findsOneWidget);
    expect(find.text(vi.syncRejectedRowSub), findsOneWidget);
  });

  for (final dark in [false, true]) {
    testWidgets('golden chỉ có ở không gian chung (${dark ? 'tối' : 'sáng'})', (tester) async {
      await pump(tester, own: 0, shared: 2, dark: dark);
      expect(countIn('2'), findsOneWidget);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/shared_rejected_${dark ? 'dark' : 'light'}.png'));
    });
  }
}
