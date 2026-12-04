import '../../core/utils/attachment_rules.dart';
import '../models/note_attachment.dart';
import '../repositories/attachments_repository.dart';

/// Bản giả trong bộ nhớ, chỉ cho debug và test.
class FakeAttachmentsRepository implements AttachmentsRepository {
  FakeAttachmentsRepository({this.seed = true}) {
    if (seed) {
      _items.addAll([
        NoteAttachment(id: 'a1', noteId: 'n1', name: 'Bao-gia-Kuma.pdf', sizeBytes: 2516582, addedBy: 'Linh Trần', addedAt: DateTime.utc(2026, 10, 18), status: AttachmentStatus.uploaded),
        NoteAttachment(id: 'a2', noteId: 'n1', name: '議事録_10月.docx', sizeBytes: 184320, addedBy: '田中 優子', addedAt: DateTime.utc(2026, 10, 20), status: AttachmentStatus.uploaded),
      ]);
    }
  }

  /// Có nạp sẵn hai tệp mẫu cho ghi chú `n1` (như prototype) hay không.
  final bool seed;
  final _items = <NoteAttachment>[];
  var _seq = 100;

  @override
  Future<List<NoteAttachment>> list(String noteId) async => [for (final a in _items) if (a.noteId == noteId) a];

  @override
  Future<NoteAttachment> add(String noteId, {required String name, required int sizeBytes, String localPath = ''}) async {
    final problem = checkAttachment(name: name, sizeBytes: sizeBytes);
    if (problem != null) throw AttachmentException(problem);
    final a = NoteAttachment(
      id: 'att-${_seq++}',
      noteId: noteId,
      name: uniqueAttachmentName(cleanAttachmentName(name), [for (final e in _items) if (e.noteId == noteId) e.name]),
      sizeBytes: sizeBytes,
      addedBy: 'Bạn',
      addedAt: DateTime.now().toUtc(),
      localPath: localPath,
    );
    _items.add(a);
    return a;
  }

  @override
  Future<void> remove(String id) async => _items.removeWhere((a) => a.id == id);

  void _set(String id, AttachmentStatus Function(NoteAttachment) f) {
    final i = _items.indexWhere((a) => a.id == id);
    if (i >= 0) _items[i] = _items[i].copyWith(status: f(_items[i]));
  }

  @override
  Future<void> markFailed(String id) async => _set(id, (_) => AttachmentStatus.failed);

  @override
  Future<void> retry(String id) async => _set(id, (a) => a.status == AttachmentStatus.failed ? AttachmentStatus.local : a.status);
}
