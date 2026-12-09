import '../../l10n/note_text_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/providers/note_views_providers.dart';
import 'widgets/note_row.dart';
import '../../l10n/l10n.dart';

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
    List<Widget>? slivers;
    if (folder == null) {
      body = StateBlock(
        key: const Key('smart-result-missing'),
        art: const ToneArt(icon: 'filter', tone: NoteTone.neutral),
        title: context.l10n.noteViewsMissingTitle,
        text: context.l10n.noteViewsMissingText,
        actions: [PillButton(label: context.l10n.noteViewsBackToList, kind: BtnKind.tonal, expand: false, onTap: () => context.go('/notes/smart'))],
      );
    } else {
      body = result.when(
        loading: () => const NotesSkeleton(),
        error: (_, _) => StateBlock(art: const ToneArt(icon: 'alert', tone: NoteTone.danger), title: context.l10n.noteViewsErrorTitle, text: '', actions: [PillButton(label: context.l10n.noteViewsRetry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(smartFolderNotesProvider(folderId)))]),
        data: (notes) {
          if (notes.isNotEmpty) slivers = [NoteListSliver(notes: notes, onOpen: (n) => context.push('/notes/edit/${n.id}'))];
          return notes.isEmpty
            ? KeyedSubtree(key: Key('smart-result-empty'), child: StateBlock(art: ToneArt(icon: 'notes', tone: NoteTone.neutral), title: context.l10n.noteViewsResultEmptyTitle, text: context.l10n.noteViewsResultEmptyText))
            : const SizedBox.shrink();
        },
      );
    }
    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(title: (folder == null ? null : context.l10n.smartFolderName(folder)) ?? context.l10n.noteViewsSmartTitle, backLabel: context.l10n.noteViewsBack, fallbackRoute: '/notes/smart', slivers: slivers, children: slivers == null ? [body] : const []),
    );
  }
}
