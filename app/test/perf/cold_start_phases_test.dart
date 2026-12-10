import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/router/app_router.dart' show routerProvider;
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/data/db/app_database.dart' show AppDatabase;
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/features/notes/widgets/note_row.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q67 (WP-19): khởi động nguội theo pha với dữ liệu thật (Drift trong bộ nhớ, 5.000 ghi chú, 500 sự kiện), đo bằng đồng hồ thật.
/// Mỗi pha lấy TRUNG VỊ của 3 lần chạy (mỗi lần DB mới) để không chập chờn. Ngưỡng dưới đây rộng (khoảng 5-10 lần số đo thường gặp
/// trên máy dev, có biên cho CI chậm); số đo và chỗ nghẽn lớn nhất nằm ở docs/features/perf-cold-start-budget/README.md.
const budgetOpenDb = Duration(seconds: 1); // mở DB + chạy migration + truy vấn đầu tiên
const budgetLoadData = Duration(milliseconds: 1500); // nạp 5.000 ghi chú (kèm khối, thẻ, thành viên) qua repository thật
const budgetFirstFrame = Duration(milliseconds: 1500); // runApp tới khung hình đầu tiên (chưa có dữ liệu)
const budgetInteractive = Duration(milliseconds: 2500); // runApp tới khi danh sách Ghi chú có dòng đầu tiên bấm được
const budgetTotal = Duration(seconds: 4); // cộng các pha của app (không tính chuẩn bị dữ liệu)

const _notes = 5000, _events = 500, _runs = 3;

class _Sess extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

int _median(List<int> v) => (List.of(v)..sort())[v.length ~/ 2];

Future<void> _seed(AppDatabase db) async {
  await db.transaction(() async {
    for (var i = 0; i < _notes; i++) {
      await db.notes.insert(NoteRecord(
        doc: NoteDocument(id: 'n$i', title: 'Ghi chú $i', folderId: '', revision: 1, blocks: [
          DocBlock(id: 'n$i-b1', kind: DocBlockKind.paragraph, text: 'Nội dung xem trước của ghi chú số $i, đủ dài để cắt gọn.'),
          DocBlock(id: 'n$i-b2', kind: DocBlockKind.task, text: 'Việc $i'),
        ]),
        updatedAt: DateTime.utc(2026, 12, 1).subtract(Duration(minutes: i)),
        pinned: i < 3,
        authorId: 'u${i % 4}',
      ));
    }
    for (var i = 0; i < _events; i++) {
      await db.events.upsert(CalendarEvent.timed(
        id: 'e$i',
        title: 'Sự kiện $i',
        startUtc: DateTime.utc(2026, 12, 1 + i % 28, 2),
        endUtc: DateTime.utc(2026, 12, 1 + i % 28, 3),
        tz: 'Asia/Ho_Chi_Minh',
      ));
    }
  });
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('khởi động nguội theo pha với 5.000 ghi chú và 500 sự kiện: trung vị 3 lần trong ngân sách', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final open = <int>[], load = <int>[], frame = <int>[], interactive = <int>[];

    for (var run = 0; run < _runs; run++) {
      // Pha 1: mở DB (tạo schema + truy vấn đầu tiên).
      late AppDatabase db;
      final swOpen = Stopwatch()..start();
      await tester.runAsync(() async {
        db = AppDatabase(NativeDatabase.memory());
        await db.customSelect('select 1').get();
      });
      swOpen.stop();
      await tester.runAsync(() => _seed(db)); // chuẩn bị dữ liệu: không tính vào ngân sách

      SharedPreferences.setMockInitialValues({});
      final sp = await SharedPreferences.getInstance();
      final container = ProviderContainer(overrides: [
        useLocalDataProvider.overrideWithValue(true),
        appDatabaseProvider.overrideWithValue(db),
        sharedPreferencesProvider.overrideWithValue(sp),
        sessionProvider.overrideWith(_Sess.new),
      ]);

      // Pha 2: nạp dữ liệu qua repository thật (truy vấn + ánh xạ 5.000 ghi chú).
      final swLoad = Stopwatch()..start();
      final snap = await tester.runAsync(() => container.read(notesRepositoryProvider).loadNotes());
      swLoad.stop();
      expect(snap!.notes.length, _notes);
      container.invalidate(notesProvider);

      // Pha 3: runApp tới khung hình đầu; pha 4: tới khi có dòng ghi chú đầu tiên.
      final swFrame = Stopwatch()..start();
      await tester.pumpWidget(UncontrolledProviderScope(container: container, child: const BestNoteApp()));
      swFrame.stop();
      final swInter = Stopwatch()..start();
      container.read(routerProvider).go('/notes');
      for (var i = 0; i < 200 && find.byType(NoteRow).evaluate().isEmpty; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 20)));
        await tester.pump(const Duration(milliseconds: 50));
      }
      swInter.stop();
      expect(find.byType(NoteRow), findsWidgets, reason: 'danh sách phải có dòng ghi chú thật');

      open.add(swOpen.elapsedMilliseconds);
      load.add(swLoad.elapsedMilliseconds);
      frame.add(swFrame.elapsedMilliseconds);
      interactive.add(swFrame.elapsedMilliseconds + swInter.elapsedMilliseconds);

      await tester.pumpWidget(const SizedBox());
      await tester.pump(const Duration(seconds: 3));
      container.dispose();
      await tester.runAsync(db.close);
    }

    final m = (open: _median(open), load: _median(load), frame: _median(frame), inter: _median(interactive));
    final total = m.open + m.load + m.inter;
    // ignore: avoid_print
    print('PERF cold-start phases (trung vị $_runs lần, ms): mở DB ${m.open} | nạp dữ liệu ${m.load} | khung đầu ${m.frame} | tới dòng đầu tương tác ${m.inter} | tổng ${total}ms\n'
        '  chi tiết: mở DB $open, nạp $load, khung đầu $frame, tương tác $interactive');

    String why(String phase, int ms, Duration b) => 'pha "$phase" mất ${ms}ms (ngân sách ${b.inMilliseconds}ms); số đo từng lần ở dòng PERF phía trên';
    expect(m.open, lessThan(budgetOpenDb.inMilliseconds), reason: why('mở DB', m.open, budgetOpenDb));
    expect(m.load, lessThan(budgetLoadData.inMilliseconds), reason: why('nạp dữ liệu', m.load, budgetLoadData));
    expect(m.frame, lessThan(budgetFirstFrame.inMilliseconds), reason: why('khung đầu', m.frame, budgetFirstFrame));
    expect(m.inter, lessThan(budgetInteractive.inMilliseconds), reason: why('tới dòng đầu tương tác', m.inter, budgetInteractive));
    expect(total, lessThan(budgetTotal.inMilliseconds), reason: why('tổng', total, budgetTotal));
  }, timeout: const Timeout(Duration(minutes: 5)));
}
