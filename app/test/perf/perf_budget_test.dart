import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:best_note/features/notes/widgets/note_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/perf_stats.dart';
import '../support/test_fonts.dart';

/// WP-19 (Q50): ngân sách hiệu năng, đo bằng đồng hồ thật trên máy CI. Ngưỡng rộng (khoảng 5–10 lần số đo thường gặp)
/// để không chập chờn; số đo trước/sau nằm trong mô tả PR và docs/features/perf-startup/README.md.
const coldStartBudget = Duration(seconds: 3);
const listOpenBudget = Duration(seconds: 3);
const maxRowsBuilt = 40;
const keystrokeBudget = Duration(milliseconds: 250);

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _BigNotes implements NotesRepository {
  _BigNotes(this.n);
  final int n;
  @override
  Future<NotesSnapshot> loadNotes() async => NotesSnapshot(notes: [
        for (var i = 0; i < n; i++)
          NoteItem(id: 'n$i', title: 'Ghi chú $i', preview: 'Nội dung xem trước của ghi chú số $i', time: const NoteTime(NoteTimeKind.clock, text: '09:00'), pinned: i < 3, folderId: '', tagIds: const [], by: const NoteUser('Linh Trần', 'LT', 1), collab: 0, colorIndex: i % 8),
      ]);
}

class _Repo implements NoteDocumentsRepository {
  _Repo(this.doc);
  final NoteDocument doc;
  @override
  Future<NoteDocument> load(String id) async => doc;
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<NoteDocument> save(NoteDocument d) async => d.copyWith(revision: d.revision + 1);
  @override
  Future<void> discard(String id) async {}
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('khởi động nguội: từ dựng app tới khung đầu tiên trong ngân sách', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final sp = await SharedPreferences.getInstance();
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    // Ba lượt dựng lại từ cây trống, lấy lượt nhanh nhất (Q344). Từ lượt hai phông và mã đã nạp, nên đây là chi phí dựng app chứ không gồm
    // lần biên dịch đầu.
    final took = await fastestOf(3, () async {
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(seconds: 2));
      final sw = Stopwatch()..start();
      await tester.pumpWidget(ProviderScope(key: UniqueKey(), overrides: [sharedPreferencesProvider.overrideWithValue(sp)], child: const BestNoteApp()));
      sw.stop();
      return sw.elapsed;
    });
    // ignore: avoid_print
    print('PERF cold-start-first-frame ${took.inMilliseconds}ms');
    expect(find.byType(MaterialApp), findsOneWidget);
    expect(took, lessThan(coldStartBudget), reason: 'khung đầu tiên mất ${took.inMilliseconds}ms');
    await tester.pump(const Duration(seconds: 2));
  });

  testWidgets('danh sách 5.000 ghi chú: chỉ dựng các dòng gần màn hình và mở trong ngân sách', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final took = await fastestOf(3, () async {
      await tester.pumpWidget(const SizedBox.shrink());
      final sw = Stopwatch()..start();
      await tester.pumpWidget(ProviderScope(
        key: UniqueKey(),
        overrides: [notesRepositoryProvider.overrideWithValue(_BigNotes(5000)), currentRoleProvider.overrideWith(_Role.new)],
        child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), home: const Scaffold(body: NotesPage())),
      ));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      await tester.pump();
      sw.stop();
      return sw.elapsed;
    });
    final rows = find.byType(NoteRow).evaluate().length;
    // ignore: avoid_print
    print('PERF notes-5000-open ${took.inMilliseconds}ms, NoteRow dựng: $rows');
    expect(rows, greaterThan(0));
    expect(rows, lessThan(maxRowsBuilt), reason: 'không dựng toàn bộ 5000 dòng (đang dựng $rows)');
    expect(took, lessThan(listOpenBudget), reason: 'mở danh sách 5000 ghi chú mất ${took.inMilliseconds}ms');
  });

  testWidgets('danh sách 5.000 ghi chú: cuộn tới dòng cuối vẫn tới được và vẫn lười', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [notesRepositoryProvider.overrideWithValue(_BigNotes(5000)), currentRoleProvider.overrideWith(_Role.new)],
      child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), home: const Scaffold(body: NotesPage())),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.scrollUntilVisible(find.text('Ghi chú 4999'), 20000, maxScrolls: 200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Ghi chú 4999'), findsOneWidget);
    expect(find.byType(NoteRow).evaluate().length, lessThan(maxRowsBuilt));
  });

  testWidgets('gõ trong ghi chú dài 20.000 ký tự: mỗi phím trong ngân sách', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final text = List.generate(2000, (i) => 'Câu số ${i.toString().padLeft(4, '0')}.').join(' ').substring(0, 20000);
    expect(text.length, 20000);
    final doc = NoteDocument(id: 'n1', title: 'Ghi chú dài', revision: 1, blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: text)]);
    final router = GoRouter(initialLocation: '/page', routes: [
      GoRoute(path: '/page', builder: (_, _) => const Scaffold(body: EditorPage(args: EditorArgs(noteId: 'n1')))),
      GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
    ]);
    addTearDown(router.dispose);
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [
        noteDocumentsRepositoryProvider.overrideWithValue(_Repo(doc)),
        currentRoleProvider.overrideWith(_Role.new),
        noteRejectedProvider('n1').overrideWith((ref) async => null),
      ],
      child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), routerConfig: router),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    final field = find.byType(TextField).last;
    var current = text;
    // Q106: 4 đợt x 5 phím (sau 1 phím làm nóng), mỗi đợt lấy trung bình rồi lấy đợt NHANH NHẤT (Q344): đợt gặp GC hay máy bận không làm đỏ test.
    Future<void> type() async {
      current = '${current}x';
      await tester.enterText(field, current);
      await tester.pump();
    }

    await type();
    final batchUs = <int>[];
    for (var b = 0; b < 4; b++) {
      final sw = Stopwatch()..start();
      for (var i = 0; i < 5; i++) {
        await type();
      }
      sw.stop();
      batchUs.add(sw.elapsedMicroseconds ~/ 5);
    }
    final per = fastest(batchUs) / 1000;
    // ignore: avoid_print
    print('PERF typing-20000 ${per.toStringAsFixed(1)}ms/phím (đợt nhanh nhất trong 4; từng đợt µs/phím: $batchUs)');
    expect(per, lessThan(keystrokeBudget.inMilliseconds), reason: 'mỗi phím mất ${per.toStringAsFixed(1)}ms');
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });
}
