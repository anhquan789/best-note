import '../models/note_document.dart';
import 'doc_diff.dart';

class DocVersion {
  const DocVersion({required this.id, required this.createdAt, required this.authorId, required this.doc, this.restoredFromId});
  final String id, authorId;
  final DateTime createdAt;
  final NoteDocument doc;
  final String? restoredFromId;
}

({List<DocVersion> history, DocVersion restored})? restoreVersion(List<DocVersion> history, String versionId, {required DateTime now, required String Function() newId, required String actorId}) => throw UnimplementedError();

DocVersion? latestVersion(List<DocVersion> history) => throw UnimplementedError();

List<DocVersion> newestFirst(List<DocVersion> history) => throw UnimplementedError();

DocDiff? compareVersions(List<DocVersion> history, String aId, String bId) => throw UnimplementedError();
