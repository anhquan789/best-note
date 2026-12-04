import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/note_links.dart';
import 'editor_providers.dart';
import 'notes_providers.dart';

/// Chỉ mục liên kết giữa ghi chú (SCR-NOTE-BACKLINK): ghi chú nào có thể được liên kết tới, và nội dung từng ghi chú để tra ngược.
class NoteLinkIndex {
  const NoteLinkIndex({required this.targets, required this.sources});
  final List<LinkTarget> targets;
  final List<LinkSource> sources;

  String? titleOf(String noteId) => null;

  /// Các liên kết trong ghi chú [noteId] đã tra tới ghi chú đích; liên kết tới ghi chú không còn có noteId null. Không tính liên kết về chính nó.
  List<ResolvedLink> linksIn(String noteId) => const [];

  /// Các ghi chú nhắc tới [noteId].
  List<Backlink> backlinksTo(String noteId) => const [];
}

final noteLinkIndexProvider = FutureProvider.autoDispose<NoteLinkIndex>(
  (ref) async => const NoteLinkIndex(targets: [], sources: []),
  dependencies: [notesProvider, noteDocumentsRepositoryProvider],
);
