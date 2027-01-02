// Q408: dữ liệu thật chỉ nằm trên máy (chưa có nơi tải tệp lên) thì không trạng thái hay lời hứa tải lên nào được hiện.
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/features/attachments/attachments_page.dart';
import 'package:best_note/features/attachments/note_images_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';
import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

final vi = lookupAppLocalizations(const Locale('vi'));

void main() {
  setUpAll(loadTestFonts);

  Future<void> pump(WidgetTester tester, Widget page, {bool offline = false}) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      appDatabaseProvider.overrideWithValue(db),
      baseDatabaseProvider.overrideWithValue(db),
      currentRoleProvider.overrideWith(_Role.new),
      offlineProvider.overrideWith(() => _Offline(offline)),
      syncBlockProvider.overrideWithValue(SyncBlock.none),
    ]);
    addTearDown(c.dispose);
    await tester.runAsync(() async {
      await db.notes.insert(note('n1'));
      await c.read(attachmentsRepositoryProvider).add('n1', name: 'bien-ban.pdf', sizeBytes: 2048);
    });
    await tester.pumpWidget(UncontrolledProviderScope(
      container: c,
      child: MaterialApp(theme: buildTheme(Brightness.light), localizationsDelegates: AppLocalizations.localizationsDelegates, supportedLocales: AppLocalizations.supportedLocales, locale: const Locale('vi'), home: Scaffold(body: page)),
    ));
    for (var i = 0; i < 6; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  }

  testWidgets('danh sách tệp: chỉ ghi dung lượng, không "chờ có mạng để tải lên"', (tester) async {
    await pump(tester, const AttachmentsPage(noteId: 'n1'));
    expect(find.text('bien-ban.pdf'), findsOneWidget);
    expect(find.textContaining(vi.attachmentWaiting), findsNothing);
    expect(find.bySemanticsLabel(RegExp(vi.attachmentWaiting)), findsNothing);
    await close(tester);
  });

  testWidgets('ngoại tuyến: trang tệp và trang ảnh không hứa sẽ tải lên', (tester) async {
    for (final (page, promise) in [(const AttachmentsPage(noteId: 'n1') as Widget, vi.attachmentOffline), (const NoteImagesPage(noteId: 'n1'), vi.imageOffline)]) {
      await pump(tester, page, offline: true);
      expect(find.text(promise), findsNothing);
      expect(find.text(vi.offlineLocalOnly), findsOneWidget);
      await close(tester);
    }
  });
}
