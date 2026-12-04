import '../db/app_database.dart';
import '../models/note_attachment.dart';
import '../repositories/attachments_repository.dart';
import '../sync/outbox_recorder.dart';

class DriftAttachmentsRepository implements AttachmentsRepository {
  DriftAttachmentsRepository(this.db, {required this.now, required this.actorId, required this.newId, this.outbox});
  final AppDatabase db;
  final DateTime Function() now;
  final String Function() actorId;
  final String Function() newId;
  final OutboxRecorder? outbox;

  @override
  Future<List<NoteAttachment>> list(String noteId) => throw UnimplementedError();
  @override
  Future<NoteAttachment> add(String noteId, {required String name, required int sizeBytes, String localPath = ''}) => throw UnimplementedError();
  @override
  Future<void> remove(String id) => throw UnimplementedError();
  @override
  Future<void> markFailed(String id) => throw UnimplementedError();
  @override
  Future<void> retry(String id) => throw UnimplementedError();
}
