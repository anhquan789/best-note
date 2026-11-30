import '../db/app_database.dart';
import '../models/note_template.dart';
import '../repositories/templates_repository.dart';

class DriftTemplatesRepository implements TemplatesRepository {
  DriftTemplatesRepository(this.db, {this.actorName = _anon});
  static String _anon() => '';
  final AppDatabase db;
  final String Function() actorName;

  @override
  Future<List<NoteTemplate>> load() => throw UnimplementedError();
  @override
  Future<NoteTemplate> create(String name, List<TemplateBlock> blocks) => throw UnimplementedError();
  @override
  Future<void> rename(String id, String name) => throw UnimplementedError();
  @override
  Future<void> delete(String id) => throw UnimplementedError();
  @override
  Future<void> restore(NoteTemplate template, {required int index}) => throw UnimplementedError();
}
