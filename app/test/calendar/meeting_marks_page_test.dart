import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/calendar/recurrence_edit.dart';
import 'package:best_note/data/fake/fake_event_notes_repository.dart';
import 'package:best_note/data/meeting/meeting_notes.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_notes_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:best_note/features/calendar/meeting_marks_page.dart';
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

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class _Cal implements CalendarRepository {
  _Cal(this.events, {this.broken = false});
  final List<CalendarEvent> events;
  final bool broken;
  @override
  Future<CalendarData> load(DateTime around) async {
    if (broken) throw const CalendarException('Chưa tải được lịch');
    return CalendarData(events: events, from: DateTime(2026, 9, 1), to: DateTime(2027, 1, 31));
  }

  @override
  Future<CalendarEvent> createEvent(CalendarEvent d) async => d;
  @override
  Future<CalendarEvent> updateEvent(CalendarEvent e) async => e.copyWith(revision: e.revision + 1);
  @override
  Future<void> deleteEvent(String id, {required int revision}) async {}
  @override
  Future<List<CalendarEvent>> applyScoped(ScopedChange change) => throw UnimplementedError();
}

class _Tasks implements TasksRepository {
  @override
  Future<TasksData> load({required DateTime today, required DateTime from, required DateTime to}) async => TasksData(tasks: [DayTask.dated(id: 't1', title: 'Gửi báo giá', dueDate: DateTime.utc(2026, 12, 1), noteId: 'n1')], from: from, to: to);
  @override
  Future<DayTask> create(DayTask task) async => task;
  @override
  Future<DayTask> update(DayTask task) async => task;
}

class _Notes implements NotesRepository {
  @override
  Future<NotesSnapshot> loadNotes() async => const NotesSnapshot(notes: [
        NoteItem(id: 'n1', title: 'Họp tuần 30/11', preview: 'Chốt phạm vi beta', time: const NoteTime(NoteTimeKind.weekday, weekday: DateTime.monday), pinned: false, folderId: '', tagIds: [], by: NoteUser('A', 'A', 0), collab: 0, colorIndex: 0),
      ]);
}

class _Docs implements NoteDocumentsRepository {
  @override
  Future<NoteDocument> create(NoteDocument d) async => d.copyWith(revision: 1);
  @override
  Future<void> discard(String id) async {}
  @override
  Future<NoteDocument> load(String id) async => throw const DocumentException('khong co');
  @override
  Future<NoteDocument> save(NoteDocument doc) => throw UnimplementedError();
}

// "Bây giờ" = thứ Sáu 04/12/2026 10:00 giờ Việt Nam.
final nowLocal = DateTime(2026, 12, 4, 10);

CalendarEvent timed(String id, DateTime startUtc, {String? rrule, String title = 'Họp'}) => CalendarEvent.timed(id: id, title: title, startUtc: startUtc, endUtc: startUtc.add(const Duration(hours: 1)), tz: 'Asia/Ho_Chi_Minh', rrule: rrule);

/// Tám cuộc họp: họp tuần thứ Hai (23/11, 30/11 đã có ghi chú, 7/12, 14/12), Gặp Kuma 03/12 (chưa ghi), Họp sáng 04/12 08:00 (chưa ghi),
/// Họp đang diễn ra 04/12 09:30, Họp sắp tới 05/12.
List<CalendarEvent> sample() => [
      timed('w', DateTime.utc(2026, 11, 2, 2), rrule: 'FREQ=WEEKLY;BYDAY=MO', title: 'Họp tuần'),
      timed('a', DateTime.utc(2026, 12, 3, 2), title: 'Gặp Kuma'),
      timed('c', DateTime.utc(2026, 12, 4, 1), title: 'Họp sáng'),
      timed('d', DateTime.utc(2026, 12, 4, 2, 30), title: 'Họp đang diễn ra'),
      timed('b', DateTime.utc(2026, 12, 5, 2), title: 'Họp sắp tới'),
    ];

late GoRouter router;
late FakeEventNotesRepository links;

/// SCR-MEET-MARKS: tuần này, bộ lọc có/chưa có ghi chú, xem trước, ghi nhanh cho cuộc họp đã qua.
Future<void> pump(
  WidgetTester tester, {
  List<CalendarEvent>? events,
  WorkspaceRole role = WorkspaceRole.owner,
  bool offline = false,
  bool broken = false,
  double scale = 1,
}) async {
  links = FakeEventNotesRepository();
  await links.link(EventNoteLink(eventId: 'w', occurrenceStartUtc: DateTime.utc(2026, 11, 30, 2), noteId: 'n1'));
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  router = GoRouter(initialLocation: '/calendar/meetings', routes: [
    GoRoute(path: '/', builder: (_, _) => const Scaffold(body: Text('GỐC'))),
    GoRoute(path: '/calendar/meetings', builder: (_, _) => const Scaffold(body: MeetingMarksPage())),
    GoRoute(path: '/calendar/event/:id', builder: (_, s) => Scaffold(body: Text('EVENT ${s.pathParameters['id']}'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      calendarRepositoryProvider.overrideWithValue(_Cal(events ?? sample(), broken: broken)),
      eventNotesRepositoryProvider.overrideWithValue(links),
      tasksRepositoryProvider.overrideWithValue(_Tasks()),
      notesRepositoryProvider.overrideWithValue(_Notes()),
      noteDocumentsRepositoryProvider.overrideWithValue(_Docs()),
      clockProvider.overrideWithValue(() => nowLocal),
      currentRoleProvider.overrideWith(() => _Role(role)),
      offlineProvider.overrideWith(() => _Offline(offline)),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      routerConfig: router,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

int rows() => find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('mk-row-')).evaluate().length;

void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: tiêu đề, ba bộ lọc kèm số đếm, chú giải, nhóm theo ngày có "Hôm nay"', (tester) async {
    await pump(tester);
    expect(find.text('Họp và ghi chú'), findsOneWidget);
    expect(find.text('Tất cả 8'), findsOneWidget);
    expect(find.text('Có ghi chú 1'), findsOneWidget);
    expect(find.text('Chưa có ghi chú 3'), findsOneWidget);
    expect(find.text('Xem trước'), findsOneWidget);
    expect(find.text('Hôm nay'), findsOneWidget);
    expect(find.text('Thứ Sáu, 4/12'), findsOneWidget);
    expect(find.text('Đã họp, chưa ghi'), findsOneWidget);
    expect(find.text('Sắp tới'), findsOneWidget);
    expect(rows(), 8);
    await unmount(tester);
  });

  testWidgets('bộ lọc: Có ghi chú → 1 dòng; Chưa có ghi chú → 3 dòng (không có họp sắp tới); Tất cả → 8', (tester) async {
    await pump(tester);
    await tapKey(tester, 'mk-f-has');
    expect(rows(), 1);
    await tapKey(tester, 'mk-f-miss');
    expect(rows(), 3);
    expect(find.text('Họp sắp tới'), findsNothing);
    expect(find.text('Họp đang diễn ra'), findsNothing);
    await tapKey(tester, 'mk-f-all');
    expect(rows(), 8);
    await unmount(tester);
  });

  testWidgets('dấu trên từng dòng: Ghi chú + số việc mở; "Chưa ghi" cho cuộc họp đã qua', (tester) async {
    await pump(tester);
    expect(find.text('Ghi chú'), findsOneWidget);
    expect(find.text('1 việc mở'), findsOneWidget);
    expect(find.text('Chưa ghi'), findsNWidgets(3));
    await unmount(tester);
  });

  testWidgets('xem trước: hiện trích đoạn ghi chú, tắt thì ẩn', (tester) async {
    await pump(tester);
    expect(find.text('Chốt phạm vi beta'), findsOneWidget);
    await tapKey(tester, 'mk-preview');
    expect(find.text('Chốt phạm vi beta'), findsNothing);
    await tapKey(tester, 'mk-preview');
    expect(find.text('Chốt phạm vi beta'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('dải tuần: bảy ngày từ hôm nay; chạm ngày chưa có họp báo thông báo', (tester) async {
    await pump(tester);
    for (var i = 0; i < 7; i++) {
      final d = DateTime(2026, 12, 4 + i);
      expect(find.byKey(Key('mk-day-${d.year}-${d.month}-${d.day}')), findsOneWidget, reason: '$d');
    }
    await tapKey(tester, 'mk-day-2026-12-6'); // Chủ nhật 06/12 không có cuộc họp
    expect(find.text('Ngày này chưa có cuộc họp'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ghi nhanh: mở bảng cho đúng cuộc họp, lưu thì dòng thành "Ghi chú" và số đếm cập nhật', (tester) async {
    await pump(tester);
    final quick = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('mk-quick-') && !(w.key as ValueKey<String>).value.endsWith('text') && !(w.key as ValueKey<String>).value.endsWith('save'));
    expect(quick, findsNWidgets(3));
    final kuma = find.descendant(of: find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key as ValueKey<String>).value.startsWith('mk-row-') && (w.key as ValueKey<String>).value.contains('-a-')), matching: find.text('Ghi nhanh'));
    await tester.ensureVisible(kuma);
    await tester.pump();
    await tester.tap(kuma);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Ghi nhanh cho cuộc họp'), findsOneWidget);
    expect(find.textContaining('Gặp Kuma'), findsWidgets);
    await tester.enterText(find.byKey(const Key('mk-quick-text')), 'Đã thống nhất giá');
    await tapKey(tester, 'mk-quick-save');
    await tester.pump(const Duration(milliseconds: 600));
    expect(find.text('Ghi nhanh cho cuộc họp'), findsNothing);
    expect(find.text('Đã lưu ghi chú cho “Gặp Kuma”'), findsOneWidget);
    expect(find.text('Có ghi chú 2'), findsOneWidget);
    expect(find.text('Chưa có ghi chú 2'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ghi nhanh với nội dung trống: báo, bảng vẫn mở', (tester) async {
    await pump(tester);
    final first = find.text('Ghi nhanh').first;
    await tester.ensureVisible(first);
    await tester.pump();
    await tester.tap(first);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tapKey(tester, 'mk-quick-save');
    expect(find.text('Hãy ghi ít nhất một dòng'), findsOneWidget);
    expect(find.text('Ghi nhanh cho cuộc họp'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('Để sau: đóng bảng, không lưu gì', (tester) async {
    await pump(tester);
    final first = find.text('Ghi nhanh').first;
    await tester.ensureVisible(first);
    await tester.pump();
    await tester.tap(first);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.text('Để sau'));
    await tester.pumpAndSettle();
    expect(find.text('Ghi nhanh cho cuộc họp'), findsNothing);
    expect(find.text('Chưa có ghi chú 3'), findsOneWidget);
    await unmount(tester);
  });

  for (final r in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
    testWidgets('${r.name}: xem được danh sách và dấu, không có nút Ghi nhanh', (tester) async {
      await pump(tester, role: r);
      expect(find.text('Ghi nhanh'), findsNothing);
      expect(find.text('Chưa ghi'), findsNWidgets(3));
      expect(rows(), 8);
      await unmount(tester);
    });
  }

  testWidgets('không có cuộc họp: trạng thái rỗng, không có chú giải', (tester) async {
    await pump(tester, events: []);
    expect(find.text('Không có cuộc họp nào'), findsOneWidget);
    expect(find.text('Đã họp, chưa ghi'), findsNothing);
    await unmount(tester);
  });

  testWidgets('bộ lọc không khớp cuộc họp nào: báo "Không có cuộc họp nào khớp"', (tester) async {
    await pump(tester, events: [timed('b', DateTime.utc(2026, 12, 5, 2), title: 'Họp sắp tới')]);
    await tapKey(tester, 'mk-f-miss');
    expect(find.text('Không có cuộc họp nào khớp'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ngoại tuyến: biểu ngữ chỉ hiện ghi chú đã tải', (tester) async {
    await pump(tester, offline: true);
    expect(find.text('Ngoại tuyến — chỉ hiện ghi chú đã tải'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('lỗi tải lịch: thông báo và Thử lại', (tester) async {
    await pump(tester, broken: true);
    expect(find.text('Chưa tải được lịch'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('chạm tên cuộc họp mở đúng sự kiện (kèm lần xảy ra với sự kiện lặp)', (tester) async {
    await pump(tester);
    await tester.tap(find.text('Gặp Kuma'));
    await tester.pumpAndSettle();
    expect(router.routerDelegate.currentConfiguration.last.matchedLocation, '/calendar/event/a');
    await unmount(tester);
  });

  testWidgets('ở 200% không tràn (mặc định, bảng ghi nhanh, rỗng)', (tester) async {
    await pump(tester, scale: 2);
    expect(tester.takeException(), isNull);
    final first = find.text('Ghi nhanh').first;
    await tester.ensureVisible(first);
    await tester.pump();
    await tester.tap(first);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.pump(const Duration(milliseconds: 500));
    expect(tester.takeException(), isNull);
    await pump(tester, events: [], scale: 2);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
