import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';
import '../../core/utils/note_collapse.dart';
import '../models/note_document.dart';
import '../errors/err_code.dart';
import '../repositories/note_documents_repository.dart';
import 'database_providers.dart';
import 'editor_providers.dart' show noteDocumentsRepositoryProvider;

/// Nội dung một ghi chú để xem/tìm/gập (chỉ đọc, không mở phiên soạn thảo).
final noteViewDocProvider = FutureProvider.autoDispose.family<NoteDocument, String>(
  (ref, noteId) async {
    // Kéo về từ máy khác hay ghi từ màn khác → đọc lại NGẦM (giữ dữ liệu đang hiện, không nháy khung xương) (Q285).
    ref.listen(localWriteTickProvider, (_, _) => ref.invalidateSelf());
    final repo = ref.watch(noteDocumentsRepositoryProvider);
    final doc = await repo.load(noteId);
    // Bị chuyển vào thùng rác ở nơi khác: màn đang xem coi như ghi chú không còn.
    if (await isTrashedNote(ref, noteId)) throw DocumentException(ErrCode.noteNotFoundDeleted.msg);
    return doc;
  },
  retry: (_, _) => null,
);

/// Ghi chú đang ở trong thùng rác (chỉ biết được khi dữ liệu thật nằm trong DB trên máy).
Future<bool> isTrashedNote(Ref ref, String noteId) async =>
    ref.read(useLocalDataProvider) && (await ref.read(appDatabaseProvider).notes.byId(noteId))?.isTrashed == true;

String collapsedPrefKey(String noteId) => 'note.collapsed.$noteId';

/// Các mục (mã tiêu đề) đang gập của một ghi chú. Nhớ RIÊNG trên máy này (shared_preferences), không đồng bộ,
/// không ảnh hưởng người khác trong ghi chú chung. Không lưu được thì vẫn dùng trong phiên.
class CollapsedSectionsNotifier extends Notifier<Set<String>> {
  CollapsedSectionsNotifier(this.noteId);
  final String noteId;

  @override
  Set<String> build() => {...?ref.read(sharedPreferencesProvider)?.getStringList(collapsedPrefKey(noteId))};

  void toggle(String headingId) => _set(toggleSection(state, headingId));
  void collapseEverything(CollapseModel m) => _set(collapseAll(m));
  void expandEverything() => _set(expandAll());

  /// Bỏ trạng thái của tiêu đề không còn trong ghi chú (đã xóa/đổi thành đoạn).
  void prune(CollapseModel m) {
    final next = pruneCollapsed(state, m);
    if (next.length != state.length) _set(next);
  }

  void _set(Set<String> next) {
    state = next;
    final p = ref.read(sharedPreferencesProvider);
    if (p == null) return;
    final key = collapsedPrefKey(noteId);
    // Lỗi ghi (đầy ổ đĩa...) không chặn thao tác gập.
    (next.isEmpty ? p.remove(key) : p.setStringList(key, next.toList())).catchError((_) => false);
  }
}

final collapsedSectionsProvider = NotifierProvider.autoDispose.family<CollapsedSectionsNotifier, Set<String>, String>(CollapsedSectionsNotifier.new);
