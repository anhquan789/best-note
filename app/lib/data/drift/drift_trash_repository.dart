import '../db/app_database.dart';
import '../models/note.dart';
import '../repositories/trash_repository.dart';

class DriftTrashRepository implements TrashRepository {
  DriftTrashRepository(this.db, {required this.now, required this.actorId});
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() actorId;

  @override
  Future<List<TrashedNote>> load() => throw UnimplementedError();
  @override
  Future<void> restore(String id) => throw UnimplementedError();
  @override
  Future<void> undoRestore(String id) => throw UnimplementedError();
  @override
  Future<void> purge(String id) => throw UnimplementedError();
}
