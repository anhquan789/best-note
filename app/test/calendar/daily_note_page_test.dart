import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/daily/daily_note.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/tasks_repository.dart';
import 'package:best_note/features/calendar/daily_note_page.dart';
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
  @override
  bool build() => false;
}

/// Kho ghi chú trong bộ nhớ giống bản Drift: `load` ném lỗi khi chưa có, `create` giữ id máy khách và không ghi đè, `save` so revision.
class MemNotesRepo implements NoteDocumentsRepository {
  final docs = <String, NoteDocument>{};
  var creates = 0, saves = 0;
  @override
  Future<NoteDocument> load(String id) async => docs[id] ?? (throw const DocumentException('không có'));
  @override
  Future<NoteDocument> create(NoteDocument draft) async {
    final cur = docs[draft.id];
    if (cur != null) return cur;
    creates++;
    return docs[draft.id] = draft.copyWith(revision: draft.revision + 1);
  }

  @override
  Future<NoteDocument> save(NoteDocument doc) async {
    final cur = docs[doc.id]!;
    if (cur.revision != doc.revision) throw DocumentException.conflict(cur);
    saves++;
    return docs[doc.id] = doc.copyWith(revision: doc.revision + 1);
  }

  @override
  Future<void> discard(String id) async => docs.remove(id);
}

class _Tasks implements TasksRepository {
  _Tasks(this.list);
  final List<DayTask> list;
  @override
  Future<TasksData> load({required DateTime today, required DateTime from, required DateTime to}) async => TasksData(tasks: list, from: from, to: to);
  @override
  Future<DayTask> create(DayTask task) async => task;
  @override
  Future<DayTask> update(DayTask task) async => task;
}

final _now = DateTime(2026, 10, 26, 10, 40);

late MemNotesRepo repo;
late GoRouter router;

Future<void> open(WidgetTester tester, {DateTime? day, WorkspaceRole role = WorkspaceRole.owner, double scale = 1, List<DayTask> tasks = const [], bool dark = false}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final d = day ?? DateTime(2026, 10, 26);
  router = GoRouter(initialLocation: '/start', routes: [
    GoRoute(path: '/start', builder: (_, _) => const Scaffold(body: Text('GỐC'))),
    GoRoute(path: '/calendar/daily/:d', builder: (_, _) => Scaffold(body: DailyNotePage(day: d))),
    GoRoute(path: '/calendar/date/:d', builder: (_, s) => Scaffold(body: Text('NGÀY ${s.pathParameters['d']}'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      noteDocumentsRepositoryProvider.overrideWithValue(repo),
      noteIdProvider.overrideWithValue(() => 'blk${repo.docs.length}-${DateTime.now().microsecondsSinceEpoch}'),
      tasksRepositoryProvider.overrideWithValue(_Tasks(tasks)),
      clockProvider.overrideWithValue(() => _now),
      currentRoleProvider.overrideWith(() => _Role(role)),
      offlineProvider.overrideWith(_Offline.new),
    ],
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      routerConfig: router,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    ),
  ));
  await tester.pump();
  router.push('/calendar/daily/${dateKey0(d)}');
  await settle(tester);
}

String dateKey0(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

NoteDocument seeded(DateTime day, String text) => dailyDocument(id: dailyNoteId(day), title: 'x', text: text, newBlockId: () => 'b${text.hashCode}', revision: 1);

void main() {
  setUpAll(loadTestFonts);
  setUp(() => repo = MemNotesRepo());

  testWidgets('ngày chưa có ghi chú: hiện trạng thái trống và nút tạo, chưa tạo gì', (tester) async {
    await open(tester);
    expect(find.text('Chưa có ghi chú cho 26/10'), findsOneWidget);
    expect(find.text('Tạo ghi chú'), findsOneWidget);
    expect(find.text('Một ghi chú chung cho cả không gian'), findsOneWidget);
    expect(repo.docs, isEmpty);
  });

  testWidgets('chạm "Tạo ghi chú": tạo đúng một ghi chú mã theo ngày và hiện ô soạn', (tester) async {
    await open(tester);
    await tester.tap(find.text('Tạo ghi chú'));
    await settle(tester);
    expect(repo.creates, 1);
    expect(repo.docs.keys, ['daily-2026-10-26']);
    expect(find.byKey(const Key('daily-editor')), findsOneWidget);
    expect(find.text('Chưa có ghi chú cho 26/10'), findsNothing);
  });

  testWidgets('gõ chữ: tự lưu sau một nhịp ngắn, revision tăng và nội dung đúng', (tester) async {
    await open(tester);
    await tester.tap(find.text('Tạo ghi chú'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('daily-editor')), 'Chốt báo giá\nGọi Kuma');
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    expect(dailyNoteText(repo.docs['daily-2026-10-26']!), 'Chốt báo giá\nGọi Kuma');
    expect(repo.docs['daily-2026-10-26']!.revision, greaterThan(1));
    expect(find.text('Đã lưu'), findsOneWidget);
  });

  testWidgets('mở ngày đã có: hiện nội dung, không tạo thêm', (tester) async {
    repo.docs['daily-2026-10-26'] = seeded(DateTime(2026, 10, 26), 'Đã viết từ trước');
    await open(tester);
    expect(find.text('Đã viết từ trước'), findsOneWidget);
    expect(find.text('Tạo ghi chú'), findsNothing);
    expect(repo.creates, 0);
  });

  testWidgets('thoát ngay khi còn chưa kịp lưu: vẫn lưu', (tester) async {
    await open(tester);
    await tester.tap(find.text('Tạo ghi chú'));
    await settle(tester);
    await tester.enterText(find.byKey(const Key('daily-editor')), 'Gõ vội');
    router.go('/start'); // rời màn trước khi hết nhịp chờ
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(dailyNoteText(repo.docs['daily-2026-10-26']!), 'Gõ vội');
  });

  testWidgets('nút Ngày sau/Ngày trước đổi ngày: mỗi ngày một ghi chú riêng', (tester) async {
    repo.docs['daily-2026-10-26'] = seeded(DateTime(2026, 10, 26), 'Ngày hai mươi sáu');
    repo.docs['daily-2026-10-27'] = seeded(DateTime(2026, 10, 27), 'Ngày hai mươi bảy');
    await open(tester);
    expect(find.text('Ngày hai mươi sáu'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Ngày sau'));
    await settle(tester);
    expect(find.text('Ngày hai mươi bảy'), findsOneWidget);
    expect(find.text('Ngày hai mươi sáu'), findsNothing);
    await tester.tap(find.bySemanticsLabel('Ngày sau'));
    await settle(tester);
    expect(find.text('Chưa có ghi chú cho 28/10'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Ngày trước'));
    await tester.tap(find.bySemanticsLabel('Ngày trước'));
    await settle(tester);
    expect(find.text('Ngày hai mươi sáu'), findsOneWidget);
  });

  testWidgets('vuốt ngang đổi ngày (trái = ngày sau, phải = ngày trước)', (tester) async {
    repo.docs['daily-2026-10-27'] = seeded(DateTime(2026, 10, 27), 'Ngày hai mươi bảy');
    await open(tester);
    await tester.fling(find.text('Một ghi chú chung cho cả không gian'), const Offset(-300, 0), 1200);
    await settle(tester);
    expect(find.text('Ngày hai mươi bảy'), findsOneWidget);
    await tester.fling(find.text('Một ghi chú chung cho cả không gian'), const Offset(300, 0), 1200);
    await settle(tester);
    expect(find.text('Chưa có ghi chú cho 26/10'), findsOneWidget);
  });

  testWidgets('"Chèn mẫu theo ngày" ở ngày chưa có: tạo ghi chú với mẫu điền ngày', (tester) async {
    await open(tester);
    await tester.tap(find.text('Chèn mẫu theo ngày'));
    await settle(tester);
    final text = dailyNoteText(repo.docs['daily-2026-10-26']!);
    expect(text, startsWith('Thứ Hai, 26/10'));
    for (final s in ['Mục tiêu hôm nay', 'Đã làm', 'Vướng mắc', 'Việc ngày mai']) {
      expect(text, contains(s));
    }
  });

  testWidgets('"Chèn mẫu theo ngày" ở ghi chú có sẵn: mẫu lên trên, nội dung cũ giữ nguyên', (tester) async {
    repo.docs['daily-2026-10-26'] = seeded(DateTime(2026, 10, 26), 'Đã viết');
    await open(tester);
    await tester.tap(find.text('Chèn mẫu theo ngày'));
    await tester.pump(const Duration(seconds: 2));
    await tester.pump();
    final text = dailyNoteText(repo.docs['daily-2026-10-26']!);
    expect(text, startsWith('Thứ Hai, 26/10'));
    expect(text, endsWith('\n\nĐã viết'));
  });

  testWidgets('người chỉ xem: không tạo được, ghi chú có sẵn chỉ đọc và không có nút mẫu', (tester) async {
    await open(tester, role: WorkspaceRole.viewer);
    expect(find.text('Bạn chỉ có quyền xem nên không tạo được ghi chú mới.'), findsOneWidget);
    expect(find.text('Tạo ghi chú'), findsNothing);
    expect(find.text('Chèn mẫu theo ngày'), findsNothing);

    repo.docs['daily-2026-10-27'] = seeded(DateTime(2026, 10, 27), 'Chỉ đọc');
    await open(tester, role: WorkspaceRole.viewer, day: DateTime(2026, 10, 27));
    final field = tester.widget<TextField>(find.byKey(const Key('daily-editor')));
    expect(field.readOnly, isTrue);
    expect(find.text('Chèn mẫu theo ngày'), findsNothing);
    expect(repo.creates, 0);
  });

  testWidgets('"Việc từ ghi chú này": liệt kê việc gắn với ghi chú hằng ngày của đúng ngày', (tester) async {
    await open(tester, tasks: [
      DayTask.dated(id: 't1', title: 'Gọi khách Nhật', dueDate: DateTime(2026, 10, 26), noteId: 'daily-2026-10-26'),
      DayTask.dated(id: 't2', title: 'Việc của ghi chú khác', dueDate: DateTime(2026, 10, 26), noteId: 'n1'),
      DayTask.dated(id: 't3', title: 'Việc ngày mai', dueDate: DateTime(2026, 10, 27), noteId: 'daily-2026-10-27'),
    ]);
    expect(find.text('Việc từ ghi chú này'), findsOneWidget);
    expect(find.text('Gọi khách Nhật'), findsOneWidget);
    expect(find.text('Việc của ghi chú khác'), findsNothing);
    expect(find.text('Việc ngày mai'), findsNothing);
  });

  testWidgets('chưa có việc nào: nói rõ', (tester) async {
    await open(tester);
    expect(find.text('Ngày này chưa có công việc nào gắn với ghi chú hằng ngày.'), findsOneWidget);
  });

  testWidgets('"Xem cả ngày trên lịch" mở lịch ngày', (tester) async {
    await open(tester);
    await tester.ensureVisible(find.text('Xem cả ngày trên lịch'));
    await tester.tap(find.text('Xem cả ngày trên lịch'));
    await settle(tester);
    expect(find.text('NGÀY 2026-10-26'), findsOneWidget);
  });

  testWidgets('chữ 200% không tràn; nút chính cao ≥ 44', (tester) async {
    await open(tester, scale: 2);
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.text('Tạo ghi chú').hitTestable()).height, greaterThan(0));
    final btn = find.ancestor(of: find.text('Tạo ghi chú'), matching: find.byType(GestureDetector)).first;
    expect(tester.getSize(btn).height, greaterThanOrEqualTo(44));
    repo.docs['daily-2026-10-27'] = seeded(DateTime(2026, 10, 27), 'Nội dung\n' * 6);
    await open(tester, scale: 2, day: DateTime(2026, 10, 27));
    expect(tester.takeException(), isNull);
  });
}
