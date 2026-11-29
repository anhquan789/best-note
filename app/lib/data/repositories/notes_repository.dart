import '../models/note.dart';

/// Nguồn danh sách ghi chú. M2: bản thật đọc từ Drift/Firestore.
abstract class NotesRepository {
  Future<NotesSnapshot> loadNotes();
}

class NotesLoadException implements Exception {
  const NotesLoadException(this.message);
  final String message;
  @override
  String toString() => message;
}
