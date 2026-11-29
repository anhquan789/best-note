import '../models/note.dart';

/// Thùng rác của không gian hiện tại. M2: bản thật đọc `trashedAt` từ Firestore/Drift; xóa vĩnh viễn cần mạng.
abstract class TrashRepository {
  Future<List<TrashedNote>> load();
  Future<void> restore(String id);
  Future<void> purge(String id);
}

class TrashException implements Exception {
  const TrashException(this.message);
  final String message;
  @override
  String toString() => message;
}
