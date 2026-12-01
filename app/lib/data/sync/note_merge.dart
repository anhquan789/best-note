import '../models/note_document.dart';

enum MergeChoice { both, mine, theirs }

sealed class MergeSegment {
  const MergeSegment();
}

class AutoBlock extends MergeSegment {
  const AutoBlock(this.block);
  final DocBlock block;
}

class ConflictBlock extends MergeSegment {
  const ConflictBlock(this.blockId, this.mine, this.theirs);
  final String blockId;
  final DocBlock mine, theirs;
}

class MergeResult {
  const MergeResult({required this.mineDoc, required this.theirsDoc, required this.segments});
  final NoteDocument mineDoc, theirsDoc;
  final List<MergeSegment> segments;
  bool get titleConflict => throw UnimplementedError();
  int get conflictCount => throw UnimplementedError();
  int get autoMerged => throw UnimplementedError();
}

NoteDocument documentFromPayload(Map<String, Object?> payload, {required int revision}) => throw UnimplementedError();

MergeResult mergeDocuments(NoteDocument mine, NoteDocument theirs) => throw UnimplementedError();

NoteDocument applyMerge(MergeResult r, Map<String, MergeChoice> choices, {MergeChoice title = MergeChoice.both}) => throw UnimplementedError();
