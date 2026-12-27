import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/search/note_bodies.dart';
import 'package:best_note/features/search/search_logic.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/perf_stats.dart';

/// Q252: 1.000 ghi chú dài (~3.000 ký tự mỗi ghi chú) tìm trong toàn văn dưới 200 ms, kể cả lần đầu (chưa bỏ dấu sẵn).
const _n = 1000;
const _budget = Duration(milliseconds: 200);

void main() {
  final sentence = 'Biên bản họp: đồng bộ ngoại tuyến, chốt ngân sách và kế hoạch triển khai. ';
  final notes = [
    for (var i = 0; i < _n; i++)
      NoteItem(id: 'n$i', title: 'Ghi chú $i', preview: sentence, time: const NoteTime(NoteTimeKind.clock, text: '09:00'), pinned: false, folderId: '', tagIds: const [], by: const NoteUser('A', 'A', 0), collab: 0, colorIndex: 0),
  ];
  Map<String, String> texts() => {for (var i = 0; i < _n; i++) 'n$i': '${sentence * 40}${i % 100 == 0 ? 'mã đặc biệt 予算' : 'hết'} $i'};

  test('tìm trong toàn văn 1.000 ghi chú dài, mỗi truy vấn kể cả lần đầu, trong ngân sách', () async {
    const queries = ['dac biet', 'ngân sách', '予算', 'khong-co-tu-nay'];
    for (var at = 0; at < queries.length; at++) {
      final q = queries[at];
      final elapsed = await fastestOf(5, () async {
        // Dựng lại toàn văn rồi chạy các truy vấn đứng trước (không tính giờ): truy vấn đầu vẫn là lần chưa bỏ dấu sẵn, như cũ.
        final bodies = NoteBodies(texts());
        for (final before in queries.take(at)) {
          searchNotes(notes, before, bodies: bodies);
        }
        final sw = Stopwatch()..start();
        final hits = searchNotes(notes, q, bodies: bodies);
        sw.stop();
        expect(q == 'khong-co-tu-nay' ? hits.isEmpty : hits.isNotEmpty, isTrue, reason: q);
        // Vài dòng đầu được vẽ: tính chỗ tô sáng cũng nằm trong ngân sách của một lần gõ.
        sw.start();
        for (final h in hits.take(8)) {
          h.bodyRanges;
          h.foldedMatch;
        }
        sw.stop();
        return sw.elapsed;
      });
      expect(elapsed, lessThan(_budget), reason: '"$q": ${elapsed.inMilliseconds} ms');
      printOnFailure('"$q": ${elapsed.inMilliseconds} ms');
    }
  });
}
