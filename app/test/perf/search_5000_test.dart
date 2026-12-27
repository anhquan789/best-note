import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/features/search/search_logic.dart';
import 'package:best_note/features/search/search_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/perf_stats.dart';
import '../support/test_fonts.dart';

/// Q112 (WP-19): đo `SCR-SEARCH` với 5.000 ghi chú (tìm tuần tự `searchNotes` trên tiêu đề + xem trước + thẻ), theo mẫu trung vị N lần của Q106.
/// Ngân sách (đề xuất của Tech Lead): **100 ms cho một lần lọc** (`searchNotes`), vì gõ phím là tương tác liên tục và người dùng thấy giật khi
/// mỗi phím chậm hơn khoảng 100 ms (ngưỡng "phản hồi tức thì"); và **400 ms từ lúc gõ tới lúc dòng kết quả đầu hiện** ở màn thật (gồm lọc,
/// sắp xếp, dựng lười và hai khung hình; rộng hơn lọc vì có dựng widget và đồng hồ thật trên CI chậm). Số đo và quyết định nằm ở
/// docs/features/perf-search-5000/README.md.
const _n = 5000, _runs = 7, _warmup = 1;
const budgetFilter = Duration(milliseconds: 100);
const budgetTypeToFirstRow = Duration(milliseconds: 400);

/// Lần lọc ĐẦU sau khi nạp danh sách (chưa có chuỗi đã bỏ dấu nhớ sẵn): phải bỏ dấu cả 5.000 ghi chú một lần. Chỉ xảy ra một lần mỗi lần nạp
/// danh sách nên cho rộng hơn: 250 ms.
const budgetColdFilter = Duration(milliseconds: 250);

final _tagNames = {for (var i = 0; i < 20; i++) 't$i': 'Thẻ số $i'};

List<NoteItem> notes() => [
      for (var i = 0; i < _n; i++)
        NoteItem(
          id: 'n$i',
          title: i % 7 == 0 ? 'Kế hoạch ngân sách quý ${i % 4 + 1} số $i' : 'Ghi chú $i',
          preview: 'Nội dung xem trước của ghi chú số $i: đồng bộ ngoại tuyến, họp với khách hàng và chốt ngân sách, ${i % 5 == 0 ? 'kế hoạch triển khai' : 'việc cần làm tiếp'}.',
          time: const NoteTime(NoteTimeKind.clock, text: '09:00'),
          pinned: i < 3,
          folderId: i % 3 == 0 ? 'f1' : '',
          tagIds: [if (i % 4 == 0) 't${i % 20}'],
          by: const NoteUser('Linh Trần', 'LT', 1),
          collab: 0,
          colorIndex: i % 8,
        ),
    ];

class _Big implements NotesRepository {
  @override
  Future<NotesSnapshot> loadNotes() async => NotesSnapshot(notes: notes());
}

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Trung vị (ms) của [_runs] lần đo sau [_warmup] lần làm nóng.
int measureMs(void Function() body) {
  final ms = <int>[];
  for (var i = 0; i < _warmup + _runs; i++) {
    final sw = Stopwatch()..start();
    body();
    sw.stop();
    ms.add(sw.elapsedMicroseconds ~/ 1000);
  }
  return median(ms.sublist(_warmup));
}

void main() {
  setUpAll(loadTestFonts);

  test('lọc 5.000 ghi chú: mỗi phím của chuỗi gõ "ngan sach", trung vị $_runs lần, trong ngân sách', () {
    final data = notes();
    final results = <String, int>{};
    for (final q in ['n', 'ng', 'ngan', 'ngan s', 'ngan sach', 'ngân sách quý', 'ghi chú 4999', 'khong-co-tu-nay']) {
      var hits = 0;
      results[q] = measureMs(() => hits = searchNotes(data, q, tagNames: _tagNames).length);
      expect(q == 'khong-co-tu-nay' ? hits == 0 : hits > 0, isTrue, reason: 'truy vấn "$q" trả $hits kết quả');
    }
    // Lọc theo thư mục và thẻ cùng lúc với từ khóa.
    results['ngan sach + thư mục + thẻ'] = measureMs(() => searchNotes(data, 'ngan sach', folder: 'f1', tag: 't0', tagNames: _tagNames));
    // ignore: avoid_print
    print('PERF search-filter-5000 (trung vị $_runs lần sau $_warmup làm nóng, ms): $results');
    final worst = results.entries.reduce((a, b) => a.value >= b.value ? a : b);
    expect(worst.value, lessThan(budgetFilter.inMilliseconds), reason: 'lọc "${worst.key}" mất ${worst.value}ms (ngân sách ${budgetFilter.inMilliseconds}ms); số đo từng truy vấn ở dòng PERF phía trên');
  });

  test('lần lọc đầu sau khi nạp danh sách (chưa nhớ chuỗi đã bỏ dấu): lần nhanh nhất của 5 lần trong ngân sách', () {
    final ms = <int>[];
    for (var i = 0; i < 5; i++) {
      final fresh = notes(); // đối tượng mới nên chưa có gì được nhớ
      final sw = Stopwatch()..start();
      searchNotes(fresh, 'ngan', tagNames: _tagNames);
      sw.stop();
      ms.add(sw.elapsedMilliseconds);
    }
    final m = ms.reduce((a, b) => a < b ? a : b); // máy bận chỉ làm chậm đi: lần nhanh nhất là chi phí thật (Q337)
    // ignore: avoid_print
    print('PERF search-first-filter-5000 (nhanh nhất / 5 lần, ms): $m; từng lần $ms');
    expect(m, lessThan(budgetColdFilter.inMilliseconds), reason: 'lần lọc đầu mất ${m}ms (ngân sách ${budgetColdFilter.inMilliseconds}ms); từng lần: $ms');
  });

  testWidgets('màn tìm kiếm 5.000 ghi chú: từ lúc gõ tới lúc có dòng kết quả đầu, trung vị $_runs lần, trong ngân sách', (tester) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [notesRepositoryProvider.overrideWithValue(_Big()), currentRoleProvider.overrideWith(_Role.new)],
      child: MaterialApp(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), home: const Scaffold(body: SearchPage())),
    ));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    final field = find.byType(TextField);
    final ms = <int>[];
    // Luân phiên hai truy vấn khác nhau để mỗi lần gõ thật sự phải lọc lại.
    const qs = ['ngan sach', 'ghi chu 4999'];
    for (var i = 0; i < _warmup + _runs; i++) {
      final q = qs[i % 2];
      final sw = Stopwatch()..start();
      await tester.enterText(field, q);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 16));
      sw.stop();
      expect(find.textContaining('Ghi chú', findRichText: true), findsWidgets, reason: 'phải có dòng kết quả sau khi gõ "$q"');
      ms.add(sw.elapsedMilliseconds);
    }
    final m = median(ms.sublist(_warmup));
    // ignore: avoid_print
    print('PERF search-type-to-first-row-5000 (trung vị $_runs lần sau $_warmup làm nóng, ms): $m; từng lần $ms');
    expect(m, lessThan(budgetTypeToFirstRow.inMilliseconds), reason: 'từ gõ tới dòng đầu mất ${m}ms (ngân sách ${budgetTypeToFirstRow.inMilliseconds}ms); từng lần: $ms');
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
  });
}
