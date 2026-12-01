import '../db/app_database.dart';
import '../models/note_document.dart';
import '../repositories/note_documents_repository.dart';

class DriftNoteDocumentsRepository implements NoteDocumentsRepository {
  DriftNoteDocumentsRepository(this.db, {required this.now, required this.actorId, required this.newId});
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() actorId;
  final String Function() newId;

  @override
  Future<NoteDocument> load(String id) => throw UnimplementedError();
  @override
  Future<NoteDocument> create(NoteDocument draft) => throw UnimplementedError();
  @override
  Future<NoteDocument> save(NoteDocument doc) => throw UnimplementedError();
  @override
  Future<void> discard(String id) => throw UnimplementedError();
}
