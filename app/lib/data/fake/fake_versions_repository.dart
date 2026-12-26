import '../models/note_document.dart';
import '../repositories/versions_repository.dart';
import '../versions/version_history.dart';

/// Lịch sử phiên bản giả trong bộ nhớ (debug/test). Ghi chú chưa có lịch sử thì sinh sẵn một lịch sử mẫu ổn định.
class FakeVersionsRepository implements VersionsRepository {
  FakeVersionsRepository({Map<String, List<DocVersion>>? seed, DateTime Function()? now, String Function()? newId})
      : _store = {for (final e in (seed ?? const <String, List<DocVersion>>{}).entries) e.key: List.of(e.value)},
        _now = now ?? DateTime.now,
        _newId = newId ?? (() => 'v-${DateTime.now().microsecondsSinceEpoch}');
  final Map<String, List<DocVersion>> _store;
  final DateTime Function() _now;
  final String Function() _newId;

  /// Lịch sử mẫu 5 phiên bản của [noteId] (tạo sớm → muộn), phiên bản cuối là bản hiện tại.
  static List<DocVersion> sampleHistory(String noteId) {
    final base = DateTime.utc(2026, 12, 1, 9);
    NoteDocument doc(int rev, String title, List<DocBlock> blocks) => NoteDocument(id: noteId, title: title, revision: rev, blocks: blocks);
    const h = DocBlock(id: 'h', kind: DocBlockKind.heading, text: 'Mục tiêu');
    DocBlock p(String text) => DocBlock(id: 'p1', kind: DocBlockKind.paragraph, text: text);
    DocBlock task({bool done = false}) => DocBlock(id: 't1', kind: DocBlockKind.task, text: 'Gửi báo giá cho Kuma', done: done);
    const p2 = DocBlock(id: 'p2', kind: DocBlockKind.paragraph, text: 'Linh phụ trách phần thiết kế.');
    final docs = [
      doc(1, 'Họp kế hoạch quý 4', [h, p('Chốt phạm vi quý 4.')]),
      doc(2, 'Họp kế hoạch quý 4', [h, p('Chốt phạm vi quý 4.'), task()]),
      doc(3, 'Họp kế hoạch quý 4', [h, p('Chốt phạm vi và ngân sách quý 4.'), task()]),
      doc(4, 'Họp kế hoạch quý 4', [h, p('Chốt phạm vi và ngân sách quý 4.'), task(done: true), p2]),
      doc(5, 'Họp kế hoạch quý 4 (bản chốt)', [h, task(done: true), p2]),
    ];
    const authors = ['u1', 'u1', 'u2', 'u3', 'u1'];
    return [for (var i = 0; i < docs.length; i++) DocVersion(id: '$noteId-v${i + 1}', createdAt: base.add(Duration(hours: i * 5)), authorId: authors[i], doc: docs[i])];
  }

  List<DocVersion> _of(String noteId) => _store.putIfAbsent(noteId, () => sampleHistory(noteId));

  @override
  Future<List<DocVersion>> history(String noteId) async => List.of(_of(noteId));

  @override
  Future<DocVersion> restore(String noteId, String versionId, {required String actorId}) async {
    final r = restoreVersion(_of(noteId), versionId, now: _now(), newId: _newId, actorId: actorId);
    if (r == null) throw const VersionException(VersionError.notFound);
    _store[noteId] = r.history;
    return r.restored;
  }

  @override
  Future<DocVersion> rename(String noteId, String versionId, String? name) async {
    final r = renameVersion(_of(noteId), versionId, name);
    if (r == null) throw const VersionException(VersionError.notFound);
    _store[noteId] = r;
    return r.firstWhere((v) => v.id == versionId);
  }
}
