import '../db/app_database.dart';
import '../models/tag.dart';
import '../repositories/tags_repository.dart';

class DriftTagsRepository implements TagsRepository {
  DriftTagsRepository(this.db);
  final AppDatabase db;

  @override
  Future<List<Tag>> load() => throw UnimplementedError();
  @override
  Future<Tag> create(String name, int colorIndex) => throw UnimplementedError();
  @override
  Future<void> update(String id, {required String name, required int colorIndex}) => throw UnimplementedError();
  @override
  Future<void> delete(String id) => throw UnimplementedError();
  @override
  Future<void> merge(String fromId, String toId) => throw UnimplementedError();
}
