import '../../core/utils/note_style.dart';
import '../models/note.dart';
import '../repositories/note_actions_repository.dart';
import 'fake_notes_repository.dart';

/// Thao tác ghi chú trên [FakeNotesStore], chỉ cho debug và test. Cùng luật với bản Drift (tối đa 5 ghim, nhân đôi, xóa).
class FakeNoteActionsRepository implements NoteActionsRepository {
  FakeNoteActionsRepository(this.store);
  final FakeNotesStore store;
  var _dup = 0;

  int _index(String id) {
    final i = store.items.indexWhere((n) => n.id == id);
    if (i < 0) throw const NoteActionException(NoteActionError.notFound);
    return i;
  }

  void _update(String id, NoteItem Function(NoteItem) f) {
    final i = _index(id);
    store.items[i] = f(store.items[i]);
  }

  @override
  Future<void> pin(String id) async {
    final i = _index(id);
    if (store.items[i].pinned) return;
    if (store.items.where((n) => n.pinned).length >= NoteActionsRepository.maxPinned) throw const NoteActionException.pinLimit();
    _update(id, (n) => n.copyWith(pinned: true));
  }

  @override
  Future<void> unpin(String id) async => _update(id, (n) => n.copyWith(pinned: false));

  @override
  Future<void> moveToFolder(String id, String folderId) async => _update(id, (n) => n.copyWith(folderId: folderId));

  @override
  Future<void> setTags(String id, List<String> tagIds) async => _update(id, (n) => n.copyWith(tagIds: tagIds.toSet().toList()));

  @override
  Future<void> setStyle(String id, {required int colorIndex, required String icon}) async {
    final s = normalizeNoteStyle(colorIndex, icon);
    _update(id, (n) => n.copyWith(colorIndex: s.colorIndex, icon: s.icon));
  }

  @override
  Future<String> duplicate(String id) async {
    final n = store.items[_index(id)];
    final copy = n.copyWith(id: 'dup-${++_dup}', title: '${n.title} (bản sao)', pinned: false);
    store.items.insert(_index(id) + 1, copy);
    return copy.id;
  }

  @override
  Future<void> trash(String id) async => store.items.removeAt(_index(id));
}
