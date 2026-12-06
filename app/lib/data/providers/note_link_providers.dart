import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/note_links.dart';
import 'editor_providers.dart';
import 'note_lock_providers.dart';
import 'notes_providers.dart';

/// Chỉ mục liên kết giữa ghi chú (SCR-NOTE-BACKLINK): ghi chú nào có thể được liên kết tới, và nội dung từng ghi chú để tra ngược.
class NoteLinkIndex {
  const NoteLinkIndex({required this.targets, required this.sources});
  final List<LinkTarget> targets;
  final List<LinkSource> sources;

  String? titleOf(String noteId) => targets.where((t) => t.id == noteId).firstOrNull?.title;

  /// Các liên kết trong ghi chú [noteId] đã tra tới ghi chú đích; liên kết tới ghi chú không còn có noteId null. Không tính liên kết về chính nó.
  List<ResolvedLink> linksIn(String noteId) {
    final src = sources.where((s) => s.id == noteId).firstOrNull;
    if (src == null) return const [];
    return [for (final l in resolveLinks(src.blocks, targets)) if (l.noteId != noteId) l];
  }

  /// Các ghi chú nhắc tới [noteId].
  List<Backlink> backlinksTo(String noteId) {
    final title = titleOf(noteId);
    return title == null ? const [] : backlinksOf(noteId, title, sources);
  }
}

/// Đọc mọi ghi chú còn hoạt động (ghi chú trong thùng rác không có trong danh sách nên liên kết tới chúng báo "không còn"); ghi chú không đọc được thì bỏ qua.
final noteLinkIndexProvider = FutureProvider.autoDispose<NoteLinkIndex>(
  (ref) async {
    final notes = (await ref.watch(notesProvider.future)).notes;
    final locks = ref.watch(noteLockSettingsProvider);
    final repo = ref.read(noteDocumentsRepositoryProvider);
    final targets = <LinkTarget>[], sources = <LinkSource>[];
    for (final n in notes) {
      try {
        final doc = await repo.load(n.id);
        targets.add(LinkTarget(n.id, doc.title));
        sources.add(LinkSource(id: n.id, title: doc.title, blocks: locks[n.id]?.hidesContent == true ? const [] : [for (final b in doc.blocks) b.plainText]));
      } catch (_) {
        continue;
      }
    }
    return NoteLinkIndex(targets: targets, sources: sources);
  },
  dependencies: [notesProvider, noteDocumentsRepositoryProvider, noteLockSettingsProvider],
);
