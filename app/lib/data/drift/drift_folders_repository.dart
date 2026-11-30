import '../db/app_database.dart';
import '../models/folder.dart';
import '../repositories/folders_repository.dart';

class DriftFoldersRepository implements FoldersRepository {
  DriftFoldersRepository(this.db, {required this.now});
  final AppDatabase db;
  final DateTime Function() now;

  @override
  Future<List<Folder>> load() => throw UnimplementedError();
  @override
  Future<Folder> create(String name, int colorIndex) => throw UnimplementedError();
  @override
  Future<void> update(String id, {required String name, required int colorIndex}) => throw UnimplementedError();
  @override
  Future<void> reorder(List<String> idsInOrder) => throw UnimplementedError();
  @override
  Future<void> delete(String id, {required bool notesToTrash}) => throw UnimplementedError();
}
