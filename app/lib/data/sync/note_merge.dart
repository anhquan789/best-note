import '../../core/utils/inline_spans.dart';
import '../../core/utils/note_table.dart';
import '../models/note_document.dart';

/// Cách gộp một chỗ trùng: giữ cả hai (mặc định, không mất chữ nào), chỉ bản của tôi, hoặc chỉ bản máy chủ ("của họ").
enum MergeChoice { both, mine, theirs }

sealed class MergeSegment {
  const MergeSegment();
}

/// Khối không cần chọn: giống nhau ở hai bên, hoặc chỉ một bên có ([fromOneSide]) nên được giữ nguyên.
class AutoBlock extends MergeSegment {
  const AutoBlock(this.block, {this.fromOneSide = false});
  final DocBlock block;
  final bool fromOneSide;
}

/// Cùng một khối ([blockId]) hai bên sửa khác nhau: cần người dùng chọn.
class ConflictBlock extends MergeSegment {
  const ConflictBlock(this.blockId, this.mine, this.theirs);
  final String blockId;
  final DocBlock mine, theirs;
}

class MergeResult {
  const MergeResult({required this.mineDoc, required this.theirsDoc, required this.segments});
  final NoteDocument mineDoc, theirsDoc;
  final List<MergeSegment> segments;

  bool get titleConflict => mineDoc.title != theirsDoc.title;

  /// Số chỗ trùng cần chọn (kể cả tiêu đề).
  int get conflictCount => segments.whereType<ConflictBlock>().length + (titleConflict ? 1 : 0);

  /// Số khối chỉ một bên có và được giữ tự động.
  int get autoMerged => segments.whereType<AutoBlock>().where((s) => s.fromOneSide).length;
}

/// Một khối từ JSON của nó; null khi không có id. Kiểu chưa biết thì giữ nguyên mọi trường trong [DocBlock.foreign] (Q328).
DocBlock? blockFromPayload(Map<Object?, Object?> e) {
  String str(Object? v) => v is String ? v : '';
  final id = e['id'];
  if (id is! String || id.isEmpty) return null;
  final known = DocBlockKind.values.where((k) => k.name == e['kind']).firstOrNull;
  if (known == null && e['kind'] is String) {
    return DocBlock(id: id, kind: DocBlockKind.paragraph, text: str(e['text']), foreign: {for (final f in e.entries) '${f.key}': f.value});
  }
  final kind = known ?? DocBlockKind.paragraph;
  final h = e['highlight'];
  final highlight = h is int && h >= 0 && h <= highlightColors ? h : 0;
  return kind == DocBlockKind.table
      ? DocBlock(id: id, kind: kind, cells: tableCellsFromJson(e['cells']), headerRow: e['header'] is bool ? e['header'] as bool : true)
      : DocBlock(id: id, kind: kind, text: str(e['text']), done: e['done'] == true, highlight: highlight, spans: decodeSpans(str(e['spans']), str(e['text']).length));
}

/// Dựng tài liệu từ JSON của thao tác/bản máy chủ (xem `documentPayload`). Dữ liệu sai kiểu không làm sập: khối không hợp lệ bị bỏ, giá trị thiếu dùng mặc định.
NoteDocument documentFromPayload(Map<String, Object?> payload, {required int revision}) {
  String str(Object? v) => v is String ? v : '';
  final blocks = <DocBlock>[];
  final raw = payload['blocks'];
  if (raw is List) {
    for (final e in raw) {
      if (e is Map) {
        if (blockFromPayload(e) case final b?) blocks.add(b);
      }
    }
  }
  return NoteDocument(id: str(payload['id']), title: str(payload['title']), folderId: str(payload['folderId']), blocks: blocks, revision: revision);
}

bool _same(DocBlock a, DocBlock b) => a.sameContentAs(b);

/// Gộp hai bản của cùng một ghi chú theo khối (id khối). Không có bản gốc chung nên khối chỉ một bên có được coi là thêm mới (giữ lại).
/// Khung thứ tự là bản [theirs]; khối chỉ có ở [mine] được chèn ngay sau khối đứng trước nó trong bản của tôi.
MergeResult mergeDocuments(NoteDocument mine, NoteDocument theirs) {
  final mineById = {for (final b in mine.blocks) b.id: b};
  final theirIds = {for (final b in theirs.blocks) b.id};

  // Khối chỉ có ở bản của tôi, gom theo khối đứng trước nó (null = đứng đầu).
  final attached = <String?, List<DocBlock>>{};
  String? prev;
  for (final b in mine.blocks) {
    if (!theirIds.contains(b.id)) (attached[prev] ??= []).add(b);
    prev = b.id;
  }

  final out = <MergeSegment>[];
  void emitMineOnly(String? anchor) {
    for (final b in attached[anchor] ?? const <DocBlock>[]) {
      out.add(AutoBlock(b, fromOneSide: true));
      emitMineOnly(b.id);
    }
  }

  emitMineOnly(null);
  for (final t in theirs.blocks) {
    final m = mineById[t.id];
    if (m == null) {
      out.add(AutoBlock(t, fromOneSide: true));
    } else if (_same(m, t)) {
      out.add(AutoBlock(t));
    } else {
      out.add(ConflictBlock(t.id, m, t));
    }
    emitMineOnly(t.id);
  }
  return MergeResult(mineDoc: mine, theirsDoc: theirs, segments: out);
}

/// Dựng bản gộp từ lựa chọn của người dùng ([choices] theo id khối; thiếu thì giữ cả hai). Bản gộp mang id, thư mục và REVISION của bản máy chủ
/// để lưu tiếp không bị xung đột lần nữa. Tiêu đề: [title] (mặc định giữ cả hai, ghép bằng " / ").
NoteDocument applyMerge(MergeResult r, Map<String, MergeChoice> choices, {MergeChoice title = MergeChoice.both}) {
  final blocks = <DocBlock>[];
  final used = <String>{};
  void add(DocBlock b) {
    var id = b.id;
    while (!used.add(id)) {
      id = '$id~';
    }
    blocks.add(id == b.id ? b : b.withId(id));
  }

  for (final s in r.segments) {
    switch (s) {
      case AutoBlock(:final block):
        add(block);
      case ConflictBlock(:final blockId, :final mine, :final theirs):
        switch (choices[blockId] ?? MergeChoice.both) {
          case MergeChoice.mine:
            add(mine);
          case MergeChoice.theirs:
            add(theirs);
          case MergeChoice.both:
            if (mine.kind == theirs.kind && mine.plainText == theirs.plainText && mine.highlight == theirs.highlight && mine.sameContentAs(theirs.withId(mine.id).copyWith(done: mine.done))) {
              add(mine.copyWith(done: mine.done || theirs.done));
            } else {
              add(mine);
              add(theirs.withId('$blockId~theirs'));
            }
        }
    }
  }

  final mt = r.mineDoc.title, tt = r.theirsDoc.title;
  final mergedTitle = !r.titleConflict
      ? tt
      : switch (title) {
          MergeChoice.mine => mt,
          MergeChoice.theirs => tt,
          MergeChoice.both => '$mt / $tt',
        };
  return NoteDocument(id: r.theirsDoc.id, title: mergedTitle, folderId: r.theirsDoc.folderId, blocks: blocks, revision: r.theirsDoc.revision);
}
