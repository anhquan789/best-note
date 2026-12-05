import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/providers/note_views_providers.dart';
import 'note_views_strings.dart';
import 'widgets/note_row.dart';

/// Kết quả của một thư mục thông minh (SCR-NOTE-SMART): các ghi chú khớp, mới sửa trước. Ghi chú khóa vẫn che xem trước như ở danh sách.
class SmartFolderResultPage extends ConsumerWidget {
  const SmartFolderResultPage({super.key, required this.folderId});
  final String folderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final folder = ref.watch(smartFoldersProvider).where((f) => f.id == folderId).firstOrNull;
    final result = ref.watch(smartFolderNotesProvider(folderId));
    final Widget body;
    if (folder == null) {
      body = StateBlock(
        key: const Key('smart-result-missing'),
        art: const ToneArt(icon: 'filter', tone: NoteTone.neutral),
        title: NoteViewsStrings.missingTitle,
        text: NoteViewsStrings.missingText,
        actions: [PillButton(label: NoteViewsStrings.backToList, kind: BtnKind.tonal, expand: false, onTap: () => context.go('/notes/smart'))],
      );
    } else {
      body = result.when(
        loading: () => const NotesSkeleton(),
        error: (_, _) => StateBlock(art: const ToneArt(icon: 'alert', tone: NoteTone.danger), title: NoteViewsStrings.errorTitle, text: '', actions: [PillButton(label: NoteViewsStrings.retry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(smartFolderNotesProvider(folderId)))]),
        data: (notes) => notes.isEmpty
            ? const KeyedSubtree(key: Key('smart-result-empty'), child: StateBlock(art: ToneArt(icon: 'notes', tone: NoteTone.neutral), title: NoteViewsStrings.resultEmptyTitle, text: NoteViewsStrings.resultEmptyText))
            : NoteList(notes: notes, onOpen: (n) => context.push('/notes/edit/${n.id}')),
      );
    }
    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(title: folder?.name ?? NoteViewsStrings.smartTitle, backLabel: NoteViewsStrings.back, fallbackRoute: '/notes/smart', children: [body]),
    );
  }
}
