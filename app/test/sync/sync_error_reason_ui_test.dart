import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/providers/auth_providers.dart' show firebaseReadyProvider, firebaseInitErrorProvider;
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/sync/sync_coordinator.dart';
import 'package:best_note/features/sync/sync_status_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Trung tâm đồng bộ phải nói lý do chặn THẬT: lỗi chi tiết khi đồng bộ lỗi, và việc Firebase không khởi tạo được khi chưa có tài khoản thật.
Future<void> _pump(WidgetTester tester, {required SyncStatus status, SyncBlock block = SyncBlock.none, bool firebaseReady = true, String? initError, String lang = 'vi'}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues({});
  final sp = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      sharedPreferencesProvider.overrideWithValue(sp),
      syncBlockProvider.overrideWithValue(block),
      firebaseReadyProvider.overrideWithValue(firebaseReady),
      firebaseInitErrorProvider.overrideWithValue(initError),
      syncStatusProvider.overrideWith((ref) => Stream.value(status)),
      syncQueueProvider.overrideWith((ref) async => const []),
    ],
    child: MaterialApp(theme: buildTheme(Brightness.light), locale: Locale(lang), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, home: const Scaffold(body: SyncStatusPage())),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 700));
}

void main() {
  setUpAll(loadTestFonts);
  final vi = lookupAppLocalizations(const Locale('vi'));
  final en = lookupAppLocalizations(const Locale('en'));
  final ja = lookupAppLocalizations(const Locale('ja'));

  testWidgets('đồng bộ lỗi: hiện chi tiết kỹ thuật thật (không chỉ "Chưa đồng bộ được")', (tester) async {
    await _pump(tester, status: const SyncStatus(mode: SyncMode.error, errorDetail: 'StateError: khong ket noi duoc Firestore'));
    expect(find.text(vi.syncHeadError), findsOneWidget);
    expect(find.byKey(const Key('sync-error-detail')), findsOneWidget);
    expect(find.textContaining('khong ket noi duoc Firestore'), findsOneWidget);
    expect(find.text(vi.syncErrorDetailLabel), findsOneWidget);
  });

  testWidgets('đồng bộ lỗi nhưng không có chi tiết: không hiện khung chi tiết', (tester) async {
    await _pump(tester, status: const SyncStatus(mode: SyncMode.error));
    expect(find.byKey(const Key('sync-error-detail')), findsNothing);
  });

  testWidgets('chưa có tài khoản thật vì Firebase không khởi tạo được: nêu đúng lý do kèm lỗi', (tester) async {
    await _pump(tester, status: const SyncStatus(mode: SyncMode.disabled), block: SyncBlock.notRealAccount, firebaseReady: false, initError: 'FirebaseException: [core/no-app] thieu GoogleService-Info.plist');
    expect(find.text(vi.syncHeadDisabledFirebaseText), findsOneWidget);
    expect(find.textContaining('thieu GoogleService-Info.plist'), findsOneWidget);
    expect(find.text(vi.syncHeadDisabledAccountText), findsNothing);
  });

  testWidgets('chưa có tài khoản thật, Firebase đã sẵn sàng: vẫn là lời giải thích tài khoản như cũ', (tester) async {
    await _pump(tester, status: const SyncStatus(mode: SyncMode.disabled), block: SyncBlock.notRealAccount, firebaseReady: true);
    expect(find.text(vi.syncHeadDisabledAccountText), findsOneWidget);
  });

  testWidgets('ba ngôn ngữ đều có nhãn chi tiết và lời giải thích Firebase', (tester) async {
    for (final l in [en, ja]) {
      expect(l.syncErrorDetailLabel, isNotEmpty);
      expect(l.syncHeadDisabledFirebaseText, isNotEmpty);
    }
    expect(vi.syncErrorDetailLabel, isNotEmpty);
  });
}
