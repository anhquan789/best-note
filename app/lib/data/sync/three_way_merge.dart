import '../models/note_document.dart';
import 'note_merge.dart';

/// Gộp THEO KHỐI có bản gốc chung (SCR-EDIT-OFFLINE): [base] là bản cả hai bên cùng xuất phát khi mất mạng.
/// - Khối chỉ một bên sửa → lấy bản đã sửa, không tính xung đột. Hai bên sửa giống nhau → không xung đột.
/// - Hai bên sửa khác nhau cùng một khối → [ConflictBlock] để người dùng chọn giữ bản nào (hoặc giữ cả hai).
/// - Một bên xóa khối: bên kia không đụng tới thì khối bị xóa; bên kia có sửa thì GIỮ lại (không bao giờ mất chữ của bên nào).
/// - Tiêu đề chỉ xung đột khi cả hai bên đổi khác nhau.
MergeResult mergeThreeWay(NoteDocument base, NoteDocument mine, NoteDocument theirs) {
  var m = mine, t = theirs;
  if (mine.title == base.title && theirs.title != base.title) {
    m = mine.copyWith(title: theirs.title);
  } else if (theirs.title == base.title && mine.title != base.title) {
    t = theirs.copyWith(title: mine.title);
  }
  final baseById = {for (final b in base.blocks) b.id: b};
  final base2 = mergeDocuments(m, t);
  final out = <MergeSegment>[];
  for (final s in base2.segments) {
    switch (s) {
      case AutoBlock(:final block, :final fromOneSide):
        final orig = baseById[block.id];
        // Có trong bản gốc mà chỉ còn một bên → bên kia đã xóa. Không đổi so với gốc thì xóa thật.
        if (fromOneSide && orig != null && block.sameContentAs(orig)) continue;
        out.add(s);
      case ConflictBlock(:final blockId, :final mine, :final theirs):
        final orig = baseById[blockId];
        if (orig != null && mine.sameContentAs(orig)) {
          out.add(AutoBlock(theirs, fromOneSide: true));
        } else if (orig != null && theirs.sameContentAs(orig)) {
          out.add(AutoBlock(mine, fromOneSide: true));
        } else {
          out.add(s);
        }
    }
  }
  return MergeResult(mineDoc: m, theirsDoc: t, segments: out);
}
