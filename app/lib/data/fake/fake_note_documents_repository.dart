import 'dart:async';

import '../models/note_document.dart';
import '../repositories/note_documents_repository.dart';

enum FakeDocumentsScenario { normal, loading, error, noAccess }

/// Bản giả cho tới M3 (giữ trong bộ nhớ): chỉ dùng cho debug và test.
class FakeNoteDocumentsRepository implements NoteDocumentsRepository {
  FakeNoteDocumentsRepository([this.scenario = FakeDocumentsScenario.normal]);
  final FakeDocumentsScenario scenario;
  var _seq = 100;

  final Map<String, NoteDocument> _docs = {
    'n1': const NoteDocument(id: 'n1', title: 'Họp kế hoạch quý 4', folderId: 'f1', blocks: [
      DocBlock(id: 'b1', kind: DocBlockKind.heading, text: 'Mục tiêu'),
      DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Ra bản beta trước 15/12.'),
      DocBlock(id: 'b3', kind: DocBlockKind.heading, text: 'Việc cần làm'),
      DocBlock(id: 'b4', kind: DocBlockKind.task, text: 'Chốt phạm vi', done: true),
      DocBlock(id: 'b5', kind: DocBlockKind.task, text: 'Phân công'),
      DocBlock(id: 'b6', kind: DocBlockKind.task, text: 'Đặt phòng họp'),
    ]),
    'n2': const NoteDocument(id: 'n2', title: 'Retro sprint 12', folderId: 'f1', blocks: [
      DocBlock(id: 'b1', kind: DocBlockKind.heading, text: 'Tốt'),
      DocBlock(id: 'b2', kind: DocBlockKind.paragraph, text: 'Giao đúng hạn.'),
      DocBlock(id: 'b3', kind: DocBlockKind.heading, text: 'Cần cải thiện'),
      DocBlock(id: 'b4', kind: DocBlockKind.paragraph, text: 'Review chậm.'),
    ]),
  };

  /// Số lần `save` đã gọi (để test kiểm tra tự lưu).
  int saves = 0;

  /// Khi bật, `save` ném lỗi (mô phỏng mất mạng).
  bool failSaves = false;

  NoteDocument _fallback(String id) => NoteDocument(id: id, title: 'Ghi chú $id', blocks: [DocBlock(id: 'b1', kind: DocBlockKind.paragraph, text: 'Nội dung mẫu của ghi chú $id.')]);

  @override
  Future<NoteDocument> load(String id) async {
    if (scenario == FakeDocumentsScenario.loading) return Completer<NoteDocument>().future;
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (scenario == FakeDocumentsScenario.error) throw const DocumentException('Có thể do mạng yếu. Bản đã lưu trên máy không bị mất. Thử lại khi có mạng.');
    if (scenario == FakeDocumentsScenario.noAccess) throw const DocumentException('Bạn không có quyền xem ghi chú này', noAccess: true);
    return _docs[id] ?? _fallback(id);
  }

  @override
  Future<NoteDocument> create(NoteDocument draft) async {
    await Future<void>.delayed(const Duration(milliseconds: 100));
    // Id do máy khách sinh thì dùng đúng id đó; đã có thì không ghi đè, trả bản đang lưu (idempotent thật sự).
    final id = draft.id.isEmpty ? 'n${_seq++}' : draft.id;
    final cur = _docs[id];
    if (cur != null) return cur;
    final doc = draft.copyWith(id: id, revision: draft.revision + 1);
    _docs[doc.id] = doc;
    return doc;
  }

  @override
  Future<NoteDocument> save(NoteDocument doc) async {
    await Future<void>.delayed(saveLatency);
    saves++;
    if (failSaves) throw const DocumentException('Không lưu được');
    final current = _docs[doc.id];
    if (current != null && current.revision != doc.revision) throw DocumentException.conflict(current);
    final saved = doc.copyWith(revision: doc.revision + 1);
    _docs[doc.id] = saved;
    return saved;
  }

  /// Độ trễ của `save` (test dùng giá trị lớn để mô phỏng mạng chậm).
  Duration saveLatency = const Duration(milliseconds: 100);

  /// Mô phỏng thiết bị khác vừa sửa ghi chú: tăng revision và đổi tiêu đề.
  void editElsewhere(String id, String title) {
    final c = _docs[id] ?? _fallback(id);
    _docs[id] = c.copyWith(title: title, revision: c.revision + 1);
  }

  NoteDocument? peek(String id) => _docs[id];

  @override
  Future<void> discard(String id) async {
    _docs.remove(id);
  }
}
