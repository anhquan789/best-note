import '../db/app_database.dart';
import '../repositories/note_actions_repository.dart';
import '../sync/outbox_recorder.dart';

class DriftNoteActionsRepository implements NoteActionsRepository {
  DriftNoteActionsRepository(this.db, {required this.now, required this.actorId, required this.newId, this.outbox});
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() actorId;
  final String Function() newId;
  final OutboxRecorder? outbox;

  @override
  Future<void> pin(String id) => throw UnimplementedError();
  @override
  Future<void> unpin(String id) => throw UnimplementedError();
  @override
  Future<void> moveToFolder(String id, String folderId) => throw UnimplementedError();
  @override
  Future<void> setTags(String id, List<String> tagIds) => throw UnimplementedError();
  @override
  Future<String> duplicate(String id) => throw UnimplementedError();
  @override
  Future<void> trash(String id) => throw UnimplementedError();
}
