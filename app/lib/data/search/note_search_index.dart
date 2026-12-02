import '../db/note_record.dart';

class NoteHit {
  const NoteHit({required this.note, required this.score, required this.titleRanges, required this.bodyRanges, required this.foldedMatch, required this.body});
  final NoteRecord note;
  final int score;
  final List<(int, int)> titleRanges, bodyRanges;
  final bool foldedMatch;
  final String body;
  String get snippetText => throw UnimplementedError();
}

class NoteSearchIndex {
  NoteSearchIndex.build(Iterable<NoteRecord> notes, {Map<String, String> tagNames = const {}});
  int get length => throw UnimplementedError();
  NoteSearchIndex withNote(NoteRecord r) => throw UnimplementedError();
  NoteSearchIndex withoutNote(String id) => throw UnimplementedError();
  List<NoteHit> search(String query, {String folderId = '', String tagId = '', bool includeTrashed = false, int? limit}) => throw UnimplementedError();
}
