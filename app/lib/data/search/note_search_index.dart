import '../../core/utils/search_ranges.dart';
import '../../core/utils/text_fold.dart';
import '../db/note_record.dart';

/// Một kết quả tìm kiếm trong toàn bộ nội dung ghi chú. [body] là nội dung ghép các khối (xuống dòng giữa khối); [bodyRanges] trỏ vào [body], [titleRanges] vào tiêu đề.
class NoteHit {
  const NoteHit({required this.note, required this.score, required this.titleRanges, required this.bodyRanges, required this.foldedMatch, required this.body});
  final NoteRecord note;
  final int score;
  final List<(int, int)> titleRanges, bodyRanges;

  /// Khớp nhờ bỏ dấu (người dùng gõ không dấu) — giao diện nhắc "đã bỏ dấu".
  final bool foldedMatch;
  final String body;

  /// Đoạn trích quanh chỗ khớp đầu tiên của nội dung (không cắt giữa cặp thay thế).
  String get snippetText => snippet(body, bodyRanges).text;
}

class _Entry {
  _Entry(this.record, this.tagText)
      : title = foldText(record.doc.title),
        body = record.doc.blocks.map((b) => b.plainText).join('\n') {
    foldedBody = foldText(body);
  }
  final NoteRecord record;
  final Folded title;
  final String body;
  late final Folded foldedBody;
  final String tagText;
}

/// Chỉ mục tìm kiếm trong bộ nhớ trên TOÀN BỘ nội dung (tiêu đề, mọi khối, tên thẻ). BẤT BIẾN: thêm/sửa/xóa trả về chỉ mục mới (chỉ mục cũ giữ nguyên),
/// nên dùng trực tiếp làm trạng thái Riverpod. Bỏ dấu tiếng Việt (kể cả đ), hạ chữ, toàn chiều → bán chiều; tiếng Nhật khớp một phần chuỗi; emoji tìm được.
/// Thay cho FTS5 của SQLite ở giai đoạn này: 5000 ghi chú tìm dưới ~150 ms (có test); nếu sau này cần hơn thì chỉ đổi phần cài đặt phía sau [search].
class NoteSearchIndex {
  NoteSearchIndex._(this._entries, this._tagNames);

  factory NoteSearchIndex.build(Iterable<NoteRecord> notes, {Map<String, String> tagNames = const {}}) {
    final m = <String, _Entry>{};
    final idx = NoteSearchIndex._(m, tagNames);
    for (final n in notes) {
      m[n.id] = idx._entry(n);
    }
    return idx;
  }

  final Map<String, _Entry> _entries;
  final Map<String, String> _tagNames;

  _Entry _entry(NoteRecord r) => _Entry(r, [for (final t in r.tagIds) foldText(_tagNames[t] ?? '').text].join('\n'));

  int get length => _entries.length;

  /// Thêm ghi chú mới hoặc thay bản cũ (sửa, vào/ra thùng rác).
  NoteSearchIndex withNote(NoteRecord r) => NoteSearchIndex._({..._entries, r.id: _entry(r)}, _tagNames);

  NoteSearchIndex withoutNote(String id) => _entries.containsKey(id) ? NoteSearchIndex._(Map.of(_entries)..remove(id), _tagNames) : this;

  /// Thứ tự gốc: ghim trước, sửa gần nhất trước, rồi theo id.
  static int _base(_Entry a, _Entry b) {
    if (a.record.pinned != b.record.pinned) return a.record.pinned ? -1 : 1;
    final c = b.record.updatedAt.compareTo(a.record.updatedAt);
    return c != 0 ? c : a.record.id.compareTo(b.record.id);
  }

  /// Mọi từ khóa phải khớp (ở tiêu đề, nội dung hoặc thẻ). Điểm: tiêu đề ×3 mỗi lần, nội dung ×1, thẻ +2, tiêu đề BẮT ĐẦU bằng từ khóa +5.
  /// Truy vấn rỗng (hoặc chỉ khoảng trắng) trả toàn bộ theo thứ tự gốc. Cùng điểm thì giữ thứ tự gốc (ổn định). Ghi chú trong thùng rác bị loại trừ khi [includeTrashed] false.
  List<NoteHit> search(String query, {String folderId = '', String tagId = '', bool includeTrashed = false, int? limit}) {
    final terms = queryTerms(query);
    final folded = [for (final t in terms) foldText(t).text];
    final candidates = [
      for (final e in _entries.values)
        if ((includeTrashed || e.record.deletedAt == null) && (folderId.isEmpty || e.record.doc.folderId == folderId) && (tagId.isEmpty || e.record.tagIds.contains(tagId))) e,
    ]..sort(_base);

    final hits = <NoteHit>[];
    for (final e in candidates) {
      var score = 0;
      var ok = true, fold = false;
      final tr = <(int, int)>[], br = <(int, int)>[];
      for (var k = 0; k < folded.length; k++) {
        final a = findRanges(e.title, folded[k]), b = findRanges(e.foldedBody, folded[k]);
        final tg = e.tagText.contains(folded[k]);
        if (a.isEmpty && b.isEmpty && !tg) {
          ok = false;
          break;
        }
        score += a.length * 3 + b.length + (tg ? 2 : 0) + (e.title.text.startsWith(folded[k]) ? 5 : 0);
        tr.addAll(a);
        br.addAll(b);
        final raw = terms[k].toLowerCase();
        if ((a.isNotEmpty && !e.record.doc.title.toLowerCase().contains(raw)) || (a.isEmpty && b.isNotEmpty && !e.body.toLowerCase().contains(raw))) fold = true;
      }
      if (terms.isNotEmpty && !ok) continue;
      hits.add(NoteHit(note: e.record, score: score, titleRanges: mergeRanges(tr), bodyRanges: mergeRanges(br), foldedMatch: fold && RegExp('[a-zA-Z]').hasMatch(query), body: e.body));
    }
    if (terms.isNotEmpty) {
      final order = {for (var i = 0; i < hits.length; i++) hits[i].note.id: i};
      hits.sort((a, b) {
        final c = b.score.compareTo(a.score);
        return c != 0 ? c : order[a.note.id]!.compareTo(order[b.note.id]!);
      });
    }
    return limit == null || limit >= hits.length ? hits : hits.sublist(0, limit);
  }
}
