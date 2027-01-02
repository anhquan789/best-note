import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/features/editor/event_deleted_card.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q302: bảng chọn sự kiện để gắn lại ghi chú.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final l = lookupAppLocalizations(const Locale('vi'));
final _now = DateTime(2026, 12, 26, 8);

CalendarEvent _event(String id, String title, DateTime startUtc, {String noteId = ''}) =>
    CalendarEvent.timed(id: id, title: title, startUtc: startUtc, endUtc: startUtc.add(const Duration(hours: 1)), tz: 'UTC', noteId: noteId, revision: 1);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  setUpAll(loadTestFonts);
  late AppDatabase db;
  late ProviderContainer c;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  Future<void> open(WidgetTester tester, {String tz = 'Asia/Ho_Chi_Minh', double width = 402}) async {
    await tester.binding.setSurfaceSize(Size(width, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    db = AppDatabase(NativeDatabase.memory(), workspaceId: 'p_u1');
    addTearDown(db.close);
    c = ProviderContainer(overrides: [
      useLocalDataProvider.overrideWithValue(true),
      currentRoleProvider.overrideWith(_Owner.new),
      currentUserIdProvider.overrideWithValue('u1'),
      appDatabaseProvider.overrideWithValue(db),
      clockProvider.overrideWithValue(() => _now),
      viewerTzProvider.overrideWithValue(tz),
      reminderCoordinatorProvider.overrideWithValue(null),
    ]);
    await tester.runAsync(() async {
      await db.notes.upsert(NoteRecord(doc: const NoteDocument(id: 'n', title: 'Biên bản', blocks: []), updatedAt: _now));
      await db.eventNotes.upsert(const EventNoteLink(eventId: 'da-xoa', occurrenceStartUtc: null, noteId: 'n'));
      await db.events.upsert(_event('xa', 'Tổng kết năm', DateTime.utc(2029, 3, 5, 20)));
      await db.events.upsert(_event('gan', 'Họp tuần này', DateTime.utc(2026, 12, 28, 20)));
      await db.events.upsert(_event('cu', 'Khởi động dự án', DateTime.utc(2020, 2, 1, 2)));
      await db.events.upsert(_event('co-ghi-chu', 'Đã có ghi chú', DateTime.utc(2026, 12, 27, 2), noteId: 'khac'));
    });
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: EventDeletedCard(noteId: 'n')))));
    await settle(tester);
    await tester.tap(find.byKey(const Key('deleted-attach')));
    await settle(tester);
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    c.dispose();
    for (var i = 0; i < 3; i++) {
      await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 50)));
      await tester.pump(const Duration(seconds: 5));
    }
  }

  double top(WidgetTester tester, String id) => tester.getTopLeft(find.byKey(Key('picker-$id'))).dy;

  testWidgets('mọi sự kiện chưa có ghi chú, gần hôm nay xếp trước', (tester) async {
    await open(tester);
    expect(find.byKey(const Key('picker-co-ghi-chu')), findsNothing);
    expect(top(tester, 'gan') < top(tester, 'xa'), isTrue);
    expect(top(tester, 'xa') < top(tester, 'cu'), isTrue);
    await close(tester);
  });

  testWidgets('tìm theo tên (không cần dấu); gắn được sự kiện ở xa', (tester) async {
    await open(tester);
    await tester.enterText(find.byKey(const Key('picker-search')), 'tong ket');
    await settle(tester);
    expect(find.byKey(const Key('picker-gan')), findsNothing);
    await tester.tap(find.byKey(const Key('picker-xa')));
    await settle(tester);
    expect((await tester.runAsync(() => db.events.byId('xa')))!.noteId, 'n');
    await close(tester);
  });

  testWidgets('tìm không ra thì nói rõ', (tester) async {
    await open(tester);
    await tester.enterText(find.byKey(const Key('picker-search')), 'khong co gi');
    await settle(tester);
    expect(find.text(l.seriesPickNoMatch), findsOneWidget);
    await close(tester);
  });

  testWidgets('ngày theo múi giờ người xem, không theo múi giờ của máy; trình đọc đọc cả tên và ngày', (tester) async {
    // 20:00 UTC ngày 28/12 là ngày 29/12 ở UTC+14.
    await open(tester, tz: 'Pacific/Kiritimati');
    expect(find.descendant(of: find.byKey(const Key('picker-gan')), matching: find.textContaining('29/12')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Họp tuần này.*29/12')), findsOneWidget);
    await close(tester);
  });

  testWidgets('màn hẹp 320, chữ 200%: không tràn, ô tìm và dòng sự kiện vẫn bấm được', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await open(tester, width: 320);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('picker-search')).hitTestable(), findsOneWidget);
    expect(find.byKey(const Key('picker-gan')).hitTestable(), findsOneWidget);
    await close(tester);
  });

  testWidgets('gõ tìm không trải lại các chuỗi lặp; chuỗi lặp hiện ngày của lần gần hôm nay nhất', (tester) async {
    attachCandidateBuilds = 0;
    await open(tester);
    await tester.runAsync(() => db.events.upsert(CalendarEvent.timed(id: 'lap', title: 'Họp hằng năm', startUtc: DateTime.utc(2023, 7, 4, 2), endUtc: DateTime.utc(2023, 7, 4, 3), tz: 'UTC', rrule: 'FREQ=YEARLY', revision: 1)));
    c.read(localWriteTickProvider.notifier).bump();
    await settle(tester);
    expect(find.descendant(of: find.byKey(const Key('picker-lap')), matching: find.textContaining('4/7')), findsOneWidget);
    final before = attachCandidateBuilds;
    for (final q in ['h', 'ho', 'hop']) {
      await tester.enterText(find.byKey(const Key('picker-search')), q);
      await settle(tester);
    }
    expect(attachCandidateBuilds, before);
    await close(tester);
  });
}
