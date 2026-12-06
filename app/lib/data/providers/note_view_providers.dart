import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';
import '../../core/utils/note_collapse.dart';
import '../models/note_document.dart';
import 'editor_providers.dart' show noteDocumentsRepositoryProvider;

/// Nội dung một ghi chú để xem/tìm/gập (chỉ đọc, không mở phiên soạn thảo).
final noteViewDocProvider = FutureProvider.autoDispose.family<NoteDocument, String>(
  (ref, noteId) => ref.watch(noteDocumentsRepositoryProvider).load(noteId),
  retry: (_, _) => null,
);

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
