import '../../core/utils/zoned_time.dart';
import '../models/note_document.dart';
import 'doc_diff.dart';

/// Một phiên bản đã chụp của ghi chú. [restoredFromId] khác null khi phiên bản này được tạo bằng cách khôi phục một phiên bản cũ.
class DocVersion {
  const DocVersion({required this.id, required this.createdAt, required this.authorId, required this.doc, this.restoredFromId, this.name});
  final String id, authorId;

  /// Tên do người dùng đặt (tùy chọn, tối đa [versionNameMax] ký tự); đặt tên KHÔNG đổi nội dung hay số bản.
  final String? name;
  final DateTime createdAt;
  final NoteDocument doc;
  final String? restoredFromId;
}

int _byTime(DocVersion a, DocVersion b) {
  final c = a.createdAt.compareTo(b.createdAt);
  return c != 0 ? c : a.id.compareTo(b.id);
}

DocVersion? latestVersion(List<DocVersion> history) => history.isEmpty ? null : ([...history]..sort(_byTime)).last;

/// Mới nhất lên đầu; hòa thời gian thì theo id tăng dần để thứ tự ổn định.
List<DocVersion> newestFirst(List<DocVersion> history) {
  final byTimeDesc = [...history]..sort((a, b) {
      final c = b.createdAt.compareTo(a.createdAt);
      return c != 0 ? c : a.id.compareTo(b.id);
    });
  return byTimeDesc;
}

/// Khôi phục = TẠO phiên bản mới mang nội dung của phiên bản cũ (revision tăng tiếp từ lớn nhất hiện có), KHÔNG ghi đè hay xóa lịch sử.
/// Trả về null nếu không có phiên bản [versionId]. Không sửa [history] gốc.
({List<DocVersion> history, DocVersion restored})? restoreVersion(List<DocVersion> history, String versionId, {required DateTime now, required String Function() newId, required String actorId}) {
  final src = history.where((v) => v.id == versionId).firstOrNull;
  if (src == null) return null;
  final maxRevision = history.map((v) => v.doc.revision).reduce((a, b) => a > b ? a : b);
  final restored = DocVersion(
    id: newId(),
    createdAt: now.toUtc(),
    authorId: actorId,
    doc: src.doc.copyWith(blocks: List.of(src.doc.blocks), revision: maxRevision + 1),
    restoredFromId: src.id,
  );
  return (history: [...history, restored], restored: restored);
}

/// So hai phiên bản, luôn từ bản CŨ hơn tới bản MỚI hơn bất kể thứ tự đối số. Null nếu thiếu phiên bản.
DocDiff? compareVersions(List<DocVersion> history, String aId, String bId) {
  final a = history.where((v) => v.id == aId).firstOrNull, b = history.where((v) => v.id == bId).firstOrNull;
  if (a == null || b == null) return null;
  final (older, newer) = _byTime(a, b) <= 0 ? (a, b) : (b, a);
  return diffDocuments(older.doc, newer.doc);
}


const versionNameMax = 40;

/// Chuẩn hóa tên phiên bản: bỏ khoảng trắng hai đầu, xuống dòng thành dấu cách, cắt còn [versionNameMax] ký tự (không cắt đôi cặp thay thế); rỗng → null.
String? normalizeVersionName(String? raw) {
  if (raw == null) return null;
  final t = raw.replaceAll(RegExp(r'\s*[\r\n]+\s*'), ' ').trim();
  if (t.isEmpty) return null;
  final runes = t.runes.toList();
  return runes.length <= versionNameMax ? t : String.fromCharCodes(runes.take(versionNameMax)).trim();
}

/// Đặt/sửa/xóa tên một phiên bản: chỉ đổi trường tên (giữ nguyên tham chiếu tài liệu, số bản, thời gian, tác giả); các bản khác giữ nguyên.
/// Null nếu không có phiên bản [versionId]. Không sửa [history] gốc.
List<DocVersion>? renameVersion(List<DocVersion> history, String versionId, String? name) {
  if (!history.any((v) => v.id == versionId)) return null;
  final n = normalizeVersionName(name);
  return [
    for (final v in history)
      if (v.id == versionId) DocVersion(id: v.id, createdAt: v.createdAt, authorId: v.authorId, doc: v.doc, restoredFromId: v.restoredFromId, name: n) else v,
  ];
}

/// Một điểm trên thanh dòng thời gian: [delta] = số khối đổi so với bản liền trước (bản đầu: số khối), [startsDay] = bản đầu tiên của ngày (giờ người xem).
class ScrubPoint {
  const ScrubPoint({required this.version, required this.index, required this.delta, required this.startsDay});
  final DocVersion version;
  final int index, delta;
  final bool startsDay;
}

/// Các phiên bản theo thời gian tăng dần, kèm độ lớn thay đổi và mốc ngày theo múi giờ [tz].
List<ScrubPoint> scrubPoints(List<DocVersion> history, {required String tz}) {
  final asc = [...history]..sort(_byTime);
  final out = <ScrubPoint>[];
  DateTime? day;
  for (var i = 0; i < asc.length; i++) {
    final v = asc[i];
    final w = wallTime(v.createdAt, tz);
    final d = DateTime(w.year, w.month, w.day);
    final starts = day == null || d != day;
    day = d;
    final int delta;
    if (i == 0) {
      delta = v.doc.blocks.length;
    } else {
      final diff = diffDocuments(asc[i - 1].doc, v.doc);
      delta = diff.added + diff.removed + diff.changed;
    }
    out.add(ScrubPoint(version: v, index: i, delta: delta, startsDay: starts));
  }
  return out;
}

/// Các phiên bản của một ngày (giờ người xem), mới nhất trước.
class VersionDay {
  const VersionDay(this.day, this.versions);
  final DateTime day;
  final List<DocVersion> versions;
}

/// Nhóm lịch sử theo ngày của người xem ([tz]): ngày mới trước, trong ngày bản mới trước. Không sửa [history] gốc.
List<VersionDay> groupVersionsByDay(List<DocVersion> history, {required String tz}) {
  final out = <VersionDay>[];
  for (final v in newestFirst(history)) {
    final w = wallTime(v.createdAt, tz);
    final d = DateTime(w.year, w.month, w.day);
    if (out.isNotEmpty && out.last.day == d) {
      out.last.versions.add(v);
    } else {
      out.add(VersionDay(d, [v]));
    }
  }
  return out;
}

/// Số khối thêm và xóa của mỗi phiên bản so với bản liền trước theo thời gian (bản đầu: số khối là phần thêm). Khóa là id phiên bản.
Map<String, ({int added, int removed})> versionDeltas(List<DocVersion> history) {
  final asc = [...history]..sort(_byTime);
  final out = <String, ({int added, int removed})>{};
  for (var i = 0; i < asc.length; i++) {
    if (i == 0) {
      out[asc[i].id] = (added: asc[i].doc.blocks.length, removed: 0);
    } else {
      final d = diffDocuments(asc[i - 1].doc, asc[i].doc);
      out[asc[i].id] = (added: d.added, removed: d.removed);
    }
  }
  return out;
}

/// Chỉ các phiên bản đã đặt tên, giữ thứ tự.
List<DocVersion> namedOnly(List<DocVersion> history) => [for (final v in history) if (v.name != null) v];
