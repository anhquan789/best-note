import '../../core/utils/paste_split.dart';
import '../db/db_health.dart';
import 'write_failure_provider.dart';
import '../../core/utils/inline_spans.dart';
import '../../core/utils/note_find.dart' show FindMatch;
import '../../core/utils/note_replace.dart';
import 'dart:async';
import 'dart:convert';

import '../errors/err_code.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../meeting/event_note_series.dart';

import 'attachments_providers.dart' show localFileRemoverProvider;
import '../../core/utils/note_links.dart' show linkToken;
import '../../core/state/app_state.dart';
import '../../core/utils/ids.dart';
import '../../core/utils/note_table.dart';
import '../drift/drift_note_documents_repository.dart';
import 'database_providers.dart';
import '../fake/fake_note_documents_repository.dart';
import '../models/day_task.dart';
import '../models/note_document.dart';
import '../models/note_template.dart';
import '../repositories/note_documents_repository.dart';
import '../sync/payloads.dart';
import 'silent_reload.dart';
import 'templates_providers.dart';
import 'workspace_admin_providers.dart' show currentWorkspaceIdProvider;
import '../firebase/firestore_remote_gateway.dart' show isPersonalWorkspaceId;
import 'workspace_guard_providers.dart' show lostWorkspaceIdsProvider;

/// Release dùng repository Drift (dữ liệu thật trong máy); debug/test dùng bản giả.
final noteDocumentsRepositoryProvider = Provider<NoteDocumentsRepository>((ref) {
  if (ref.watch(useLocalDataProvider)) {
    return DriftNoteDocumentsRepository(ref.watch(appDatabaseProvider), now: () => DateTime.now(), actorId: () => ref.read(currentUserIdProvider), newId: newUuid, outbox: ref.watch(outboxRecorderProvider), removeFiles: ref.read(localFileRemoverProvider));
  }
  return FakeNoteDocumentsRepository();
});

/// Sinh id ghi chú mới ở máy khách (thay được trong test).
final noteIdProvider = Provider<String Function()>((ref) => newUuid);

/// Nơi tạo ghi chú khi người dùng bấm "Giữ thành ghi chú mới": [own] là kho của không gian [wid] mà màn đã mở. Đã mất quyền ở [wid] thì tạo ở đó
/// sẽ thành thao tác chờ mồ côi, nên dùng không gian cá nhân mà app vừa chuyển về; không đang ở không gian cá nhân thì từ chối (Q386).
final keepTextRepositoryProvider = Provider<NoteDocumentsRepository Function(String wid, NoteDocumentsRepository own)>((ref) => (wid, own) {
      final lost = ref.read(lostWorkspaceIdsProvider);
      if (!lost.contains(wid)) return own;
      final now = ref.read(currentWorkspaceIdProvider);
      if (!isPersonalWorkspaceId(now) || lost.contains(now)) throw DocumentException(ErrCode.noPermEditNote.msg, noAccess: true);
      return ref.read(noteDocumentsRepositoryProvider);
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

/// Trạng thái lưu hiển thị ở thanh trên: đã lưu, đang lưu, đã lưu trên máy chờ đồng bộ (ngoại tuyến), lỗi,
/// xung đột (nơi khác đã sửa ghi chú này; người dùng chọn giữ bản nào).
enum SaveStatus { saved, saving, pending, failed, conflict }

class EditorState {
  const EditorState({required this.doc, this.save = SaveStatus.saved, this.persisted = true, this.fate = NoteFate.active});
  final NoteDocument doc;

  /// Khác `active`: ghi chú vừa bị đưa vào thùng rác hay xóa hẳn ở nơi khác; không tự lưu, giao diện hiện dải báo (Q287).
  final NoteFate fate;
  final SaveStatus save;

  /// false với bản nháp mới chưa được repository nhận. Bản nháp có sẵn id (UUID máy khách) ngay từ đầu nên tạo lại sau lỗi là idempotent.
  final bool persisted;

  bool get isNew => !persisted;
  EditorState copyWith({NoteDocument? doc, SaveStatus? save, bool? persisted, NoteFate? fate}) => EditorState(doc: doc ?? this.doc, save: save ?? this.save, persisted: persisted ?? this.persisted, fate: fate ?? this.fate);
}

const autosaveDelay = Duration(milliseconds: 600);

/// Đang soạn dấu/âm (IME) thì chưa lưu; nếu bộ gõ không báo kết thúc thì vẫn lưu sau ngưỡng này để không mất chữ.
const composeMaxDefer = Duration(seconds: 3);

/// Bộ điều khiển trình soạn thảo cho một ghi chú. Mọi thao tác sửa kiểm quyền (editor+) tại đây;
/// nội dung tự lưu sau [autosaveDelay] kể từ lần sửa cuối; ghi chú mới chỉ được tạo khi đã gõ gì đó.
/// Lỗi lưu giữ nguyên nội dung trên màn hình và đặt trạng thái `failed` (không mất chữ), thử lại bằng [retrySave].
class EditorNotifier extends AsyncNotifier<EditorState> {
  EditorNotifier(this.args);
  final EditorArgs args;

  Timer? _timer;
  var _version = 0, _savedVersion = 0;
  var _createdHere = false;
  var _seq = 0;

  /// Chốt repository của không gian lúc MỞ ghi chú: đổi không gian khi đang soạn thì vẫn lưu vào chỗ ghi chú thuộc về (Q189).
  late final NoteDocumentsRepository _repo = ref.read(noteDocumentsRepositoryProvider);
  late final String _wid = ref.read(currentWorkspaceIdProvider);

  late SilentReload<NoteFate> _reload;

  /// Nội dung đã biết là đang nằm trong kho (lần tải hay lưu gần nhất), để khi khôi phục biết người khác có sửa không.
  NoteDocument? _base;

  NoteFateSource? get _fates => _repo is NoteFateSource ? _repo as NoteFateSource : null;

  @override
  Future<EditorState> build() async {
    ref.onDispose(() => _timer?.cancel());
    // Chỉ theo dõi số phận ghi chú, không đọc lại chữ: đọc lại lúc đang gõ sẽ đè chữ.
    _reload = SilentReload(
      load: () async {
        await future;
        final source = _fates;
        if (source == null || !state.hasValue || !_s.persisted) return NoteFate.active;
        return source.fate(_s.doc.id);
      },
      apply: _onFate,
    );
    ref.onDispose(_reload.dispose);
    ref.listen(localWriteTickProvider, (_, _) => _reload.request());
    if (!args.isNew) {
      final doc = _base = await _repo.load(args.noteId);
      return EditorState(doc: doc, fate: await _fates?.fate(args.noteId) ?? NoteFate.active);
    }
    _repo; // chốt ngay cả khi là ghi chú mới
    _wid;
    return EditorState(doc: await _draft(), persisted: false);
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
            fromTemplate.add(b.toDocBlock(_newId()));
          }
        }
        if (fromTemplate.isNotEmpty) blocks = fromTemplate;
      }
    }
    return NoteDocument(id: ref.read(noteIdProvider)(), title: title, blocks: blocks, folderId: args.folderId);
  }

  EditorState get _s => state.requireValue;

  void _onFate(NoteFate fate) {
    if (!state.hasValue || !_s.persisted || fate == _s.fate) return;
    if (fate == NoteFate.active) {
      unawaited(_resume());
      return;
    }
    _timer?.cancel();
    state = AsyncData(_s.copyWith(fate: fate, save: _version == _savedVersion ? _s.save : SaveStatus.failed));
  }

  Future<void>? _resuming;

  /// Ghi chú trở lại dùng được (khôi phục ở đây hay ở máy khác). Không có chữ chờ lưu thì lấy bản trong kho; có chữ chờ mà bản trong kho
  /// không ai sửa thì lưu tiếp; người khác đã sửa thì báo xung đột để người dùng chọn, không đè.
  Future<void> _resume() => _resuming ??= _doResume().whenComplete(() => _resuming = null);

  Future<void> _doResume() async {
    final stored = await _repo.load(_s.doc.id);
    if (_version == _savedVersion) {
      _base = stored;
      state = AsyncData(EditorState(doc: stored));
      return;
    }
    final base = _base;
    if (base != null && _sameContent(base, stored)) {
      state = AsyncData(_s.copyWith(doc: _s.doc.copyWith(revision: stored.revision), fate: NoteFate.active, save: SaveStatus.saving));
      await _saveNow();
    } else {
      _remote = stored;
      state = AsyncData(_s.copyWith(fate: NoteFate.active, save: SaveStatus.conflict));
    }
  }

  static bool _sameContent(NoteDocument a, NoteDocument b) => jsonEncode(documentPayload(a.copyWith(revision: 0))) == jsonEncode(documentPayload(b.copyWith(revision: 0)));

  /// Đưa ghi chú khỏi thùng rác rồi soạn tiếp.
  Future<void> restore() async {
    _requireEdit();
    final source = _fates;
    if (source == null || _s.fate != NoteFate.trashed) return;
    await source.restore(_s.doc.id);
    await _resume();
  }

  /// Ghi chú đã bị xóa hẳn: giữ chữ đang có thành ghi chú mới; trả mã ghi chú đó (null khi không áp dụng).
  Future<String?> keepAsNew() async {
    _requireEdit();
    if (_s.fate != NoteFate.purged) return null;
    final repo = ref.read(keepTextRepositoryProvider)(_wid, _repo);
    final copy = await repo.create(_s.doc.copyWith(id: ref.read(noteIdProvider)(), revision: 0, folderId: ''));
    _savedVersion = _version;
    state = AsyncData(_s.copyWith(save: SaveStatus.saved));
    return copy.id;
  }

  void _requireEdit() {
    if (!ref.read(currentRoleProvider).canEdit) throw DocumentException(ErrCode.noPermEditNote.msg);
  }

  void _change(NoteDocument doc, {bool defer = false}) {
    _requireEdit();
    state = AsyncData(_s.copyWith(doc: doc, save: SaveStatus.saving));
    _version++;
    _timer?.cancel();
    _timer = Timer(defer ? composeMaxDefer : autosaveDelay, _saveNow);
  }

  /// Đẩy trạng thái XONG của các việc đã giao từ ghi chú này (trên lịch) vào khối việc tương ứng; trả số khối đã đổi.
  /// Chỉ trạng thái xong: chữ của khối thuộc về ghi chú (lịch không có chỗ đổi tên, và ghi đè chữ đang gõ là nguy hiểm).
  /// Không đổi gì (đã khớp, việc của ghi chú khác, việc tự do, khối mất hoặc không còn là khối việc) thì không lưu; người không sửa được thì bỏ qua.
  int applyLinkedTasks(List<DayTask> tasks) {
    if (!ref.read(currentRoleProvider).canEdit) return 0;
    final cur = state.asData?.value;
    if (cur == null) return 0;
    final doneById = <String, bool>{for (final t in tasks) if (t.noteId == cur.doc.id && t.blockId.isNotEmpty) t.blockId: t.done};
    var changed = 0;
    final blocks = [
      for (final b in cur.doc.blocks)
        if (b.kind == DocBlockKind.task && doneById[b.id] != null && doneById[b.id] != b.done) ...[b.copyWith(done: doneById[b.id]), ] else b,
    ];
    for (var i = 0; i < blocks.length; i++) {
      if (blocks[i].done != cur.doc.blocks[i].done) changed++;
    }
    if (changed > 0) _change(cur.doc.copyWith(blocks: blocks));
    return changed;
  }

  void setTitle(String v) => _change(_s.doc.copyWith(title: v));

  /// [composing]: bộ gõ đang soạn dở (có gạch chân) nên hoãn lưu tự động tới khi soạn xong (hoặc quá [composeMaxDefer]).
  /// [spans]: định dạng chữ trong dòng sau khi sửa (do ô nhập tính theo chữ); không nêu thì định dạng cũ được cắt cho vừa chữ mới.
  void setText(String blockId, String v, {bool composing = false, List<StyleSpan>? spans}) {
    final old = _s.doc.blocks.where((b) => b.id == blockId).firstOrNull;
    if (old?.isForeign ?? false) return; // khối của bản app mới hơn chỉ đọc: sửa chữ sẽ lệch với các trường khác của nó (Q328)
    if (old != null && !composing && !old.isTable && isHugePaste(old.text, v)) return _splitPaste(old, v, spans ?? old.spans);
    _change(_s.doc.copyWith(blocks: [for (final b in _s.doc.blocks) b.id == blockId ? b.copyWith(text: v, spans: spans) : b]), defer: composing);
  }

  /// Dán rất nhiều dòng: tách thành khối theo dòng (không mất chữ) để trình soạn chỉ dựng phần đang thấy (Q326).
  void _splitPaste(DocBlock old, String v, List<StyleSpan> spans) {
    final parts = splitPasted(v, spans);
    // Tiêu đề và việc chỉ là dòng đầu: không biến phần dán thành hàng nghìn mục dàn ý hay việc phải làm.
    final rest = old.kind == DocBlockKind.mono ? DocBlockKind.mono : DocBlockKind.paragraph;
    _change(_s.doc.copyWith(blocks: [
      for (final b in _s.doc.blocks)
        if (b.id != old.id)
          b
        else
          for (var i = 0; i < parts.length; i++)
            DocBlock(id: i == 0 ? old.id : _newId(), kind: i == 0 ? old.kind : rest, text: parts[i].text, spans: normalizeSpans(parts[i].spans, parts[i].text.length), done: i == 0 && old.done, highlight: old.highlight),
    ]));
  }

  /// Đặt định dạng chữ trong dòng của khối (đậm/nghiêng/gạch chân); bảng không có định dạng này.
  void setSpans(String blockId, List<StyleSpan> spans) => _editBlock(blockId, (b) => b.isTable ? b : b.copyWith(spans: normalizeSpans(spans, b.text.length)));

  /// Đoạn văn thành việc ngay khi gõ `[]`/`[x]` (cài đặt "Gõ [] tự thành checklist"): đặt chữ đã bỏ tiền tố và trạng thái xong.
  void convertToTask(String blockId, String text, {required bool done}) => _editBlock(blockId, (b) => b.kind != DocBlockKind.paragraph ? b : b.copyWith(kind: DocBlockKind.task, text: text, done: done));

  /// Đổi kiểu khối chữ. Bảng chỉ tạo bằng [insertTable] và không đổi sang kiểu khác (sẽ mất ô), nên bỏ qua.
  void setKind(String blockId, DocBlockKind k) => _editBlock(blockId, (b) => b.isTable || k == DocBlockKind.table ? b : b.copyWith(kind: k, done: k == DocBlockKind.task ? b.done : false));

  /// Thay [matches] bằng [replacement] trong MỘT lần sửa (SCR-EDIT-FIND). Trả các khối trước khi thay để hoàn tác; rỗng nếu không đổi gì.
  List<DocBlock> replaceMatches(List<FindMatch> matches, String replacement) {
    _requireEdit();
    final before = <DocBlock>[];
    final blocks = [
      for (final b in _s.doc.blocks)
        () {
          final mine = [for (final m in matches) if (m.blockId == b.id && m.inCell == b.isTable && !b.isForeign) m];
          if (mine.isEmpty) return b;
          before.add(b);
          if (b.isTable) {
            return b.copyWith(cells: [
              for (var r = 0; r < b.cells.length; r++)
                [
                  for (var c = 0; c < b.cells[r].length; c++)
                    replaceRanges(b.cells[r][c], const [], [for (final m in mine) if (m.row == r && m.col == c && m.end <= b.cells[r][c].length) (m.start, m.end)], replacement).text,
                ],
            ]);
          }
          final r = replaceRanges(b.text, b.spans, [for (final m in mine) if (m.end <= b.text.length) (m.start, m.end)], replacement);
          return b.copyWith(text: r.text, spans: r.spans);
        }(),
    ];
    if (before.isNotEmpty) _change(_s.doc.copyWith(blocks: blocks));
    return before;
  }

  /// Trả lại các khối như trước lần thay (một bước hoàn tác).
  void restoreBlocks(List<DocBlock> before) {
    final old = {for (final b in before) b.id: b};
    _change(_s.doc.copyWith(blocks: [for (final b in _s.doc.blocks) old[b.id] ?? b]));
  }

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

  /// Thêm liên kết `[[title]]` vào cuối ghi chú (SCR-NOTE-BACKLINK): nối vào đoạn chữ cuối nếu có, ngược lại tạo đoạn mới.
  /// Trả id khối được sửa, hoặc null khi không có quyền sửa / tiêu đề rỗng (không đổi gì).
  String? appendLink(String title) {
    final t = title.trim();
    if (t.isEmpty || !ref.read(currentRoleProvider).canEdit) return null;
    final token = linkToken(t);
    final last = _s.doc.blocks.isEmpty ? null : _s.doc.blocks.last;
    if (last != null && last.kind == DocBlockKind.paragraph && !last.isForeign) {
      setText(last.id, last.text.trim().isEmpty ? token : '${last.text.trimRight()} $token');
      return last.id;
    }
    final id = insertAfter(null, DocBlockKind.paragraph);
    setText(id, token);
    return id;
  }

  /// Mang các việc chưa xong của buổi trước sang buổi này (SCR-EVN-PREVIOUS): xếp dưới đề mục "Từ buổi trước", bỏ việc đã có. Trả số việc đã thêm (0 khi không có quyền sửa).
  int carryOver(NoteDocument previous) {
    if (!ref.read(currentRoleProvider).canEdit) return 0;
    final texts = carryOverCandidates(previous, _s.doc);
    if (texts.isEmpty) return 0;
    _change(applyCarryOver(_s.doc, texts, _newId));
    return texts.length;
  }

  /// Màu tô sáng cả khối (0 = bỏ, kẹp trong 0..[highlightColors]); bảng không có tô sáng.
  void setHighlight(String blockId, int color) => _editBlock(blockId, (b) => b.isTable ? b : b.copyWith(highlight: color.clamp(0, highlightColors)));

  /// Chèn bảng 3 × 3 trống sau [afterId] (hoặc cuối nếu null); trả id khối bảng.
  String insertTable(String? afterId) {
    final id = _newId();
    final list = [..._s.doc.blocks];
    final at = afterId == null ? list.length : list.indexWhere((b) => b.id == afterId) + 1;
    list.insert(at.clamp(0, list.length), DocBlock(id: id, kind: DocBlockKind.table, cells: newTable()));
    _change(_s.doc.copyWith(blocks: list));
    return id;
  }

  /// Thao tác bảng: trả false khi khối không phải bảng hoặc đã chạm giới hạn (không đổi gì, không lưu).
  bool tableAddRow(String blockId, int after) => _editTable(blockId, (b) => addRow(b.cells, after));
  bool tableAddCol(String blockId, int after) => _editTable(blockId, (b) => addCol(b.cells, after));
  bool tableDeleteRow(String blockId, int at) => _editTable(blockId, (b) => deleteRow(b.cells, at));
  bool tableDeleteCol(String blockId, int at) => _editTable(blockId, (b) => deleteCol(b.cells, at));

  void tableSetCell(String blockId, int row, int col, String value) => _editTable(blockId, (b) => setCell(b.cells, row, col, value));

  void tableSetHeader(String blockId, bool header) => _editBlock(blockId, (b) => b.isTable ? b.copyWith(headerRow: header) : b);

  bool _editTable(String blockId, TableCells? Function(DocBlock b) edit) {
    _requireEdit();
    final b = _s.doc.blocks.where((x) => x.id == blockId && x.isTable).firstOrNull;
    if (b == null) return false;
    final next = edit(b);
    if (next == null) return false;
    _change(_s.doc.copyWith(blocks: [for (final x in _s.doc.blocks) x.id == blockId ? x.copyWith(cells: next) : x]));
    return true;
  }

  void _editBlock(String blockId, DocBlock Function(DocBlock b) edit) => _change(_s.doc.copyWith(blocks: [for (final b in _s.doc.blocks) b.id == blockId && !b.isForeign ? edit(b) : b]));

  /// Xóa khối; luôn giữ lại ít nhất một khối (khối cuối cùng chỉ bị xóa chữ).
  void remove(String blockId) {
    final list = [..._s.doc.blocks];
    if (list.length <= 1) {
      _change(_s.doc.copyWith(blocks: [DocBlock(id: list.first.id, kind: list.first.isTable ? DocBlockKind.paragraph : list.first.kind)]));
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

  Future<void>? _inflight;
  NoteDocument? _remote;

  /// Bản đang có trên máy chủ khi `save == conflict`.
  NoteDocument? get remote => _remote;

  bool get _blocked => state.hasValue && (_s.save == SaveStatus.failed || _s.save == SaveStatus.conflict);

  /// Lưu mọi thay đổi còn chờ, KỂ CẢ khi đang có một lần lưu chạy dở: chờ nó xong rồi lặp tới khi không còn gì mới.
  /// Dừng sớm nếu lưu lỗi hoặc xung đột (chữ vẫn còn trên màn hình, người dùng quyết định).
  Future<void> flush() async {
    _timer?.cancel();
    while (state.hasValue && _version != _savedVersion && !_blocked) {
      await _saveNow();
    }
    _timer?.cancel();
  }

  Future<void> retrySave() => _saveNow();

  /// Chỉ một lần lưu chạy tại một thời điểm; gọi lúc đang lưu thì chờ chính lần đó.
  Future<void> _saveNow() => _inflight ??= _runSave().whenComplete(() => _inflight = null);

  Future<void> _runSave() async {
    if (!state.hasValue) return;
    _timer?.cancel();
    final startVersion = _version;
    var doc = _s.doc;
    // Ghi chú mới còn trống thì không tạo.
    if (!_s.persisted && doc.isEmpty) {
      _savedVersion = startVersion;
      state = AsyncData(_s.copyWith(save: SaveStatus.saved));
      return;
    }
    // Không gian đã mất quyền (bị đuổi/bị xóa): không ghi nữa (sẽ thành thao tác chờ mồ côi); chữ vẫn còn trên màn hình để sao chép, báo lưu lỗi.
    if (ref.read(lostWorkspaceIdsProvider).contains(_wid)) {
      state = AsyncData(_s.copyWith(save: SaveStatus.failed));
      return;
    }
    if (_s.fate != NoteFate.active) {
      state = AsyncData(_s.copyWith(save: SaveStatus.failed));
      return;
    }
    state = AsyncData(_s.copyWith(save: SaveStatus.saving));
    try {
      final NoteDocument result;
      if (!_s.persisted) {
        result = await _repo.create(doc);
        _createdHere = true;
      } else {
        result = await _repo.save(doc);
      }
      // Giữ nội dung người dùng vừa gõ trong lúc chờ; chỉ lấy id/revision mới.
      state = AsyncData(_s.copyWith(doc: _s.doc.copyWith(id: result.id, revision: result.revision), persisted: true));
      _savedVersion = startVersion;
      _base = result;
      _remote = null;
      state = AsyncData(_s.copyWith(save: _version == startVersion ? (ref.read(offlineProvider) ? SaveStatus.pending : SaveStatus.saved) : SaveStatus.saving));
    } on DocumentException catch (e) {
      if (e.isConflict) _remote = e.remote;
      // Bị đưa vào thùng rác đúng lúc đang lưu: báo ngay, không đợi lượt đọc lại.
      final fate = !e.isConflict && _s.persisted ? await _fates?.fate(_s.doc.id) : null;
      state = AsyncData(_s.copyWith(save: e.isConflict ? SaveStatus.conflict : SaveStatus.failed, fate: fate));
    } catch (e) {
      state = AsyncData(_s.copyWith(save: SaveStatus.failed));
      // Nhãn "Lưu lỗi" không nói vì sao. Tự lưu dừng sau lỗi nên mỗi lần thử chỉ báo một câu (Q361).
      if (isDiskFull(e)) ref.read(writeFailureProvider.notifier).report(e);
    }
    if (_version != startVersion && !_blocked && !(_timer?.isActive ?? false)) _timer = Timer(autosaveDelay, _saveNow);
  }

  /// Giải quyết xung đột: giữ bản của mình (ghi đè lên revision hiện có) hoặc dùng bản mới từ nơi khác.
  Future<void> resolveConflict({required bool keepMine}) async {
    final remote = _remote;
    if (remote == null || !state.hasValue) return;
    if (keepMine) {
      state = AsyncData(_s.copyWith(doc: _s.doc.copyWith(revision: remote.revision), save: SaveStatus.saving));
      _version++;
      _remote = null;
      await _saveNow();
    } else {
      _base = remote;
      state = AsyncData(EditorState(doc: remote));
      _savedVersion = _version;
      _remote = null;
    }
  }

  /// Thoát: lưu phần đang chờ. Trả `false` nếu còn chữ CHƯA lưu được (lỗi hoặc xung đột) để giao diện hỏi người dùng
  /// thay vì im lặng bỏ chữ. Ghi chú mới do phiên này tạo mà đã xóa hết chữ thì bỏ đi.
  Future<bool> close() async {
    await flush();
    if (!state.hasValue) return true;
    if (_blocked) return false;
    if (_createdHere && _s.doc.isEmpty && _s.doc.id.isNotEmpty) await _repo.discard(_s.doc.id);
    return true;
  }
}

final editorProvider = AsyncNotifierProvider.autoDispose.family<EditorNotifier, EditorState, EditorArgs>(EditorNotifier.new, retry: (_, _) => null);
