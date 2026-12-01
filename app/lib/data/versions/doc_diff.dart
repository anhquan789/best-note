import '../models/note_document.dart';

enum DiffOp { equal, insert, delete }

class DiffSpan {
  const DiffSpan(this.op, this.text);
  final DiffOp op;
  final String text;
}

List<DiffSpan> textDiff(String a, String b) => throw UnimplementedError();

enum BlockChange { unchanged, added, removed, changed }

class BlockDiff {
  const BlockDiff({required this.change, required this.blockId, this.before, this.after, this.spans = const [], this.kindChanged = false, this.doneChanged = false});
  final BlockChange change;
  final String blockId;
  final DocBlock? before, after;
  final List<DiffSpan> spans;
  final bool kindChanged, doneChanged;
}

class DocDiff {
  const DocDiff({required this.titleSpans, required this.titleChanged, required this.blocks, required this.reordered});
  final List<DiffSpan> titleSpans;
  final bool titleChanged, reordered;
  final List<BlockDiff> blocks;
  int get added => throw UnimplementedError();
  int get removed => throw UnimplementedError();
  int get changed => throw UnimplementedError();
  bool get isEmpty => throw UnimplementedError();
}

DocDiff diffDocuments(NoteDocument a, NoteDocument b) => throw UnimplementedError();
