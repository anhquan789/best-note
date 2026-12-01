import '../db/app_database.dart';
import '../models/note.dart';
import '../repositories/notes_repository.dart';

class DriftNotesRepository implements NotesRepository {
  DriftNotesRepository(this.db, {required this.now, required this.timeZone});
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() timeZone;

  @override
  Future<NotesSnapshot> loadNotes() => throw UnimplementedError();
}
