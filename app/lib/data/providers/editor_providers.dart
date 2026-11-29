import 'dart:async';

import 'package:flutter/foundation.dart' show kReleaseMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../fake/fake_note_documents_repository.dart';
import '../models/note_document.dart';
import '../models/note_template.dart';
import '../repositories/note_documents_repository.dart';
import 'templates_providers.dart';

/// Bản release phải nối repository thật (M3: Drift + Yjs); chỉ debug/test dùng bản giả.
final noteDocumentsRepositoryProvider = Provider<NoteDocumentsRepository>((ref) {
  if (kReleaseMode) throw UnimplementedError('NoteDocumentsRepository thật chưa được nối (M3). Ghi đè noteDocumentsRepositoryProvider.');
  return FakeNoteDocumentsRepository();
});

/// Tham số mở trình soạn thảo: ghi chú có sẵn ([noteId]) hoặc ghi chú mới ([start]: blank|checklist|template).
class EditorArgs {
  const EditorArgs({this.noteId = '', this.start = 'blank', this.folderId = '', this.templateId = ''});
  final String noteId, start, folderId, templateId;

  bool get isNew => noteId.isEmpty;

  @override
  bool operator ==(Object other) => other is EditorArgs && other.noteId == noteId && other.start == start && other.folderId == folderId && other.templateId == templateId;
  @override
  int get hashCode => Object.hash(noteId, start, folderId, templateId);
}

/// Trạng thái lưu hiển thị ở thanh trên: đã lưu, đang lưu, đã lưu trên máy chờ đồng bộ (ngoại tuyến), lỗi.
enum SaveStatus { saved, saving, pending, failed }

class EditorState {
  const EditorState({required this.doc, this.save = SaveStatus.saved});
  final NoteDocument doc;
  final SaveStatus save;

  bool get isNew => doc.id.isEmpty;
  EditorState copyWith({NoteDocument? doc, SaveStatus? save}) => EditorState(doc: doc ?? this.doc, save: save ?? this.save);
}

const autosaveDelay = Duration(milliseconds: 600);

/// Bộ điều khiển trình soạn thảo cho một ghi chú. Mọi thao tác sửa kiểm quyền (editor+) tại đây;
/// nội dung tự lưu sau [autosaveDelay] kể từ lần sửa cuối; ghi chú mới chỉ được tạo khi đã gõ gì đó.
/// Lỗi lưu giữ nguyên nội dung trên màn hình và đặt trạng thái `failed` (không mất chữ), thử lại bằng [retrySave].
class EditorNotifier extends AsyncNotifier<EditorState> {
  EditorNotifier(this.args);
  final EditorArgs args;

  Timer? _timer;
  var _version = 0, _savedVersion = 0;
  var _saving = false;
  var _createdHere = false;
  var _seq = 0;

  NoteDocumentsRepository get _repo => ref.read(noteDocumentsRepositoryProvider);

  @override
  Future<EditorState> build() async {
    ref.onDispose(() => _timer?.cancel());
    if (!args.isNew) return EditorState(doc: await ref.watch(noteDocumentsRepositoryProvider).load(args.noteId));
    return EditorState(doc: await _draft());
  }

  String _newId() => 'b${DateTime.now().microsecondsSinceEpoch}_${_seq++}';

  Future<NoteDocument> _draft() async {
    var title = '';
    var blocks = <DocBlock>[DocBlock(id: _newId(), kind: DocBlockKind.paragraph)];
    if (args.start == 'checklist') {
      blocks = [DocBlock(id: _newId(), kind: DocBlockKind.task)];
    } else if (args.start == 'template') {
      final list = await ref.read(templatesProvider.future);
      final t = list.where((x) => x.id == args.templateId).firstOrNull;
      if (t != null) {
        final fromTemplate = <DocBlock>[];
        for (final b in t.blocks) {
          if (b.kind == TemplateBlockKind.title) {
            title = b.text;
          } else {
            fromTemplate.add(DocBlock(id: _newId(), kind: switch (b.kind) { TemplateBlockKind.heading => DocBlockKind.heading, TemplateBlockKind.task => DocBlockKind.task, _ => DocBlockKind.paragraph }, text: b.text));
          }
        }
        if (fromTemplate.isNotEmpty) blocks = fromTemplate;
      }
    }
    return NoteDocument(id: '', title: title, blocks: blocks, folderId: args.folderId);
  }

  EditorState get _s => state.requireValue;

  void _requireEdit() {
    if (!ref.read(currentRoleProvider).canEdit) throw const DocumentException('Bạn không có quyền sửa ghi chú này');
  }

  void _change(NoteDocument doc) {
    _requireEdit();
    state = AsyncData(_s.copyWith(doc: doc, save: SaveStatus.saving));
    _version++;
    _timer?.cancel();
    _timer = Timer(autosaveDelay, _saveNow);
  }

  void setTitle(String v) => _change(_s.doc.copyWith(title: v));

  void setText(String blockId, String v) => _change(_s.doc.copyWith(blocks: [for (final b in _s.doc.blocks) b.id == blockId ? b.copyWith(text: v) : b]));

  void setKind(String blockId, DocBlockKind k) => _change(_s.doc.copyWith(blocks: [for (final b in _s.doc.blocks) b.id == blockId ? b.copyWith(kind: k, done: k == DocBlockKind.task ? b.done : false) : b]));

  void toggleDone(String blockId) => _change(_s.doc.copyWith(blocks: [for (final b in _s.doc.blocks) b.id == blockId && b.kind == DocBlockKind.task ? b.copyWith(done: !b.done) : b]));

  /// Chèn khối mới sau [afterId] (hoặc cuối nếu null); trả về id khối mới để giao diện đặt con trỏ vào.
  String insertAfter(String? afterId, DocBlockKind kind) {
    final id = _newId();
    final list = [..._s.doc.blocks];
    final at = afterId == null ? list.length : list.indexWhere((b) => b.id == afterId) + 1;
    list.insert(at.clamp(0, list.length), DocBlock(id: id, kind: kind));
    _change(_s.doc.copyWith(blocks: list));
    return id;
  }

  /// Xóa khối; luôn giữ lại ít nhất một khối (khối cuối cùng chỉ bị xóa chữ).
  void remove(String blockId) {
    final list = [..._s.doc.blocks];
    if (list.length <= 1) {
      _change(_s.doc.copyWith(blocks: [list.first.copyWith(text: '', done: false)]));
      return;
    }
    list.removeWhere((b) => b.id == blockId);
    _change(_s.doc.copyWith(blocks: list));
  }

  void move(String blockId, int delta) {
    final list = [..._s.doc.blocks];
    final i = list.indexWhere((b) => b.id == blockId), j = i + delta;
    if (i < 0 || j < 0 || j >= list.length) return;
    list.insert(j, list.removeAt(i));
    _change(_s.doc.copyWith(blocks: list));
  }

  /// Lưu ngay (gọi khi đóng màn hình). Trả sau khi xong.
  Future<void> flush() async {
    _timer?.cancel();
    if (_version != _savedVersion) await _saveNow();
  }

  Future<void> retrySave() => _saveNow();

  Future<void> _saveNow() async {
    if (_saving || !state.hasValue) return;
    _timer?.cancel();
    final startVersion = _version;
    var doc = _s.doc;
    // Ghi chú mới còn trống thì không tạo.
    if (doc.id.isEmpty && doc.isEmpty) {
      _savedVersion = startVersion;
      state = AsyncData(_s.copyWith(save: SaveStatus.saved));
      return;
    }
    _saving = true;
    state = AsyncData(_s.copyWith(save: SaveStatus.saving));
    try {
      if (doc.id.isEmpty) {
        final created = await _repo.create(doc);
        _createdHere = true;
        doc = created;
        // Giữ nội dung người dùng vừa gõ trong lúc chờ, chỉ lấy id mới.
        state = AsyncData(_s.copyWith(doc: _s.doc.copyWith(id: created.id)));
      } else {
        await _repo.save(doc);
      }
      _savedVersion = startVersion;
      state = AsyncData(_s.copyWith(save: _version == startVersion ? (ref.read(offlineProvider) ? SaveStatus.pending : SaveStatus.saved) : SaveStatus.saving));
    } on DocumentException {
      state = AsyncData(_s.copyWith(save: SaveStatus.failed));
    } catch (_) {
      state = AsyncData(_s.copyWith(save: SaveStatus.failed));
    } finally {
      _saving = false;
    }
    if (_version != startVersion && _s.save != SaveStatus.failed) _timer = Timer(autosaveDelay, _saveNow);
  }

  /// Thoát: lưu phần đang chờ; ghi chú mới do phiên này tạo mà đã xóa hết chữ thì bỏ đi.
  Future<void> close() async {
    await flush();
    if (state.hasValue && _createdHere && _s.doc.isEmpty && _s.doc.id.isNotEmpty) await _repo.discard(_s.doc.id);
  }
}

final editorProvider = AsyncNotifierProvider.autoDispose.family<EditorNotifier, EditorState, EditorArgs>(EditorNotifier.new, retry: (_, _) => null);
