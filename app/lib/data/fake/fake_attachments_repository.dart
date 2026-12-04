import '../models/note_attachment.dart';
import '../repositories/attachments_repository.dart';

/// Bản giả trong bộ nhớ, chỉ cho debug và test.
class FakeAttachmentsRepository implements AttachmentsRepository {
  FakeAttachmentsRepository({this.seed = true});

  /// Có nạp sẵn hai tệp mẫu cho ghi chú `n1` (như prototype) hay không.
  final bool seed;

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
