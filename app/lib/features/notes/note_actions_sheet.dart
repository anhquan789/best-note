import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../data/models/folder.dart';
import '../../data/models/note.dart';
import '../../data/models/tag.dart';
import '../../data/providers/folders_providers.dart';
import '../../data/providers/notes_providers.dart';
import '../../data/providers/tags_providers.dart';
import '../../data/providers/trash_providers.dart';
import '../../data/repositories/note_actions_repository.dart';
import '../../data/settings/gesture_prefs.dart' show SwipeAction;
import '../../l10n/l10n.dart';

enum _Act { pin, folder, tag, style, duplicate, delete }

/// SCR-NOTE-ACTIONS (Gói WP-01) — bảng thao tác một ghi chú: ghim (riêng bạn, tối đa 5), chuyển thư mục, gắn thẻ, nhân đôi, xóa vào thùng rác.
/// Quyền: ghim ai cũng dùng được; phần còn lại cần quyền sửa (bị khóa kèm giải thích cho người xem/bình luận).
Future<void> showNoteActionsSheet(BuildContext context, WidgetRef ref, NoteItem note) async {
  final perms = NoteActionPermissions(ref.read(currentRoleProvider));
  final folders = ref.read(foldersProvider).asData?.value ?? const <Folder>[];
  final folderName = folders.where((f) => f.id == note.folderId).firstOrNull?.name ?? '';
  final tags = ref.read(tagsProvider).asData?.value ?? const <Tag>[];
  final messenger = ScaffoldMessenger.of(context);
  final act = await showEventSheet<_Act>(context, (_) => _ActionsSheet(note: note, perms: perms, folderName: folderName, tagNames: [for (final t in tags) if (note.tagIds.contains(t.id)) t.name]));
  if (act == null || !context.mounted) return;
  await _perform(context, ref, note, act, messenger);
}

/// Vuốt dòng ghi chú (SCR-SET-GESTURES): cùng việc với mục tương ứng trong bảng thao tác (cùng thông báo, cùng Hoàn tác).
/// Người gọi đã lọc theo vai trò bằng `effectiveSwipe`; [SwipeAction.none] không làm gì.
Future<void> runSwipeAction(BuildContext context, WidgetRef ref, NoteItem note, SwipeAction a) async {
  final act = switch (a) {
    SwipeAction.trash => _Act.delete,
    SwipeAction.pin => _Act.pin,
    SwipeAction.move => _Act.folder,
    SwipeAction.none => null,
  };
  if (act == null) return;
  await _perform(context, ref, note, act, ScaffoldMessenger.of(context));
}

Future<void> _perform(BuildContext context, WidgetRef ref, NoteItem note, _Act act, ScaffoldMessengerState messenger) async {
  final l10n = context.l10n;
  final folders = ref.read(foldersProvider).asData?.value ?? const <Folder>[];
  final tags = ref.read(tagsProvider).asData?.value ?? const <Tag>[];
  void toast(String m, {SnackBarAction? action}) => messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(m), action: action));
  final repo = ref.read(noteActionsRepositoryProvider);
  Future<void> run(Future<void> Function() op, String ok, {SnackBarAction? action}) async {
    try {
      await op();
      ref.invalidate(notesProvider);
      toast(ok, action: action);
    } on NoteActionException catch (e) {
      toast(e.error == NoteActionError.pinLimit ? l10n.noteActToastPinLimit : l10n.noteActToastFailed);
    } catch (_) {
      toast(l10n.noteActToastFailed);
    }
  }

  switch (act) {
    case _Act.pin:
      await run(() => note.pinned ? repo.unpin(note.id) : repo.pin(note.id), note.pinned ? l10n.noteActToastUnpinned : l10n.noteActToastPinned);
    case _Act.folder:
      final picked = await showEventSheet<String>(context, (_) => _FolderPicker(folders: folders, current: note.folderId));
      if (picked == null || picked == note.folderId) return;
      final name = folders.where((f) => f.id == picked).firstOrNull?.name ?? '';
      await run(() => repo.moveToFolder(note.id, picked), picked.isEmpty ? l10n.noteActToastOutOfFolder : l10n.noteActToastMoved(name));
    case _Act.tag:
      if (!context.mounted) return;
      final picked = await showEventSheet<List<String>>(context, (_) => _TagPicker(tags: tags, selected: note.tagIds));
      if (picked == null) return;
      await run(() => repo.setTags(note.id, picked), l10n.noteActToastTags);
    case _Act.style:
      context.push('/notes/style/${note.id}');
    case _Act.duplicate:
      await run(() => repo.duplicate(note.id), l10n.noteActToastDuplicated);
    case _Act.delete:
      await run(
        () => repo.trash(note.id),
        l10n.noteActToastTrashed,
        action: SnackBarAction(
          label: l10n.noteActUndo,
          onPressed: () async {
            try {
              await ref.read(trashRepositoryProvider).restore(note.id);
              ref.invalidate(notesProvider);
              ref.invalidate(trashProvider);
            } catch (_) {
              messenger.showSnackBar(SnackBar(content: Text(l10n.noteActToastFailed)));
            }
          },
        ),
      );
  }
}

class _ActionsSheet extends StatelessWidget {
  const _ActionsSheet({required this.note, required this.perms, required this.folderName, required this.tagNames});
  final NoteItem note;
  final NoteActionPermissions perms;
  final String folderName;
  final List<String> tagNames;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SheetFrame(
      title: note.title,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _Item(k: 'act-pin', icon: 'pin', title: note.pinned ? context.l10n.noteActUnpin : context.l10n.noteActPin, sub: context.l10n.noteActPinSub, enabled: perms.canPin, onTap: () => Navigator.of(context).pop(_Act.pin)),
        _Item(k: 'act-folder', icon: 'folder', title: context.l10n.noteActMoveFolder, sub: folderName.isEmpty ? context.l10n.noteActNoFolder : folderName, enabled: perms.canMove, chevron: true, onTap: () => Navigator.of(context).pop(_Act.folder)),
        _Item(k: 'act-tag', icon: 'tag', title: context.l10n.noteActAddTags, sub: tagNames.isEmpty ? context.l10n.noteActNoTags : tagNames.map((n) => '#$n').join(' '), enabled: perms.canTag, chevron: true, onTap: () => Navigator.of(context).pop(_Act.tag)),
        _Item(k: 'act-style', icon: 'sparkle', title: context.l10n.noteActStyle, sub: context.l10n.noteActStyleSub, enabled: perms.canStyle, chevron: true, onTap: () => Navigator.of(context).pop(_Act.style)),
        _Item(k: 'act-dup', icon: 'copy', title: context.l10n.noteActDuplicate, sub: context.l10n.noteActDuplicateSub, enabled: perms.canDuplicate, onTap: () => Navigator.of(context).pop(_Act.duplicate)),
        _Item(k: 'act-del', icon: 'trash', title: context.l10n.noteActDelete, sub: context.l10n.noteActDeleteSub, enabled: perms.canDelete, danger: true, onTap: () => Navigator.of(context).pop(_Act.delete)),
        if (!perms.canDelete) Padding(padding: const EdgeInsets.only(top: AppTokens.s3), child: Text(context.l10n.noteActLockedHint, style: ts(t.ink3, AppTokens.tXs, h: 1.45))),
      ]),
      actions: const SizedBox.shrink(),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({required this.k, required this.icon, required this.title, required this.sub, required this.enabled, required this.onTap, this.chevron = false, this.danger = false});
  final String k, icon, title, sub;
  final bool enabled, chevron, danger;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final fg = !enabled ? t.ink3 : (danger ? t.danger : t.ink);
    return Semantics(
      button: true,
      enabled: enabled,
      label: enabled ? title : context.l10n.noteActSemanticsLocked(title),
      excludeSemantics: true,
      child: GestureDetector(
        key: Key(k),
        behavior: HitTestBehavior.opaque,
        onTap: enabled ? onTap : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.touch),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
            child: Row(children: [
              AppIcon(icon, color: fg),
              const SizedBox(width: AppTokens.s3),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(title, style: ts(fg, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
                  Text(sub, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink3, AppTokens.tSm, h: 1.35)),
                ]),
              ),
              if (!enabled) AppIcon.sm('lock', color: t.ink3) else if (chevron) AppIcon.sm('chevron_r', color: t.ink3),
            ]),
          ),
        ),
      ),
    );
  }
}

class _FolderPicker extends StatelessWidget {
  const _FolderPicker({required this.folders, required this.current});
  final List<Folder> folders;
  final String current;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget row(String key, String name, String id) => Semantics(
          button: true,
          selected: id == current,
          label: name,
          excludeSemantics: true,
          child: GestureDetector(
            key: Key(key),
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).pop(id),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              child: Row(children: [
                AppIcon('folder', color: t.ink2),
                const SizedBox(width: AppTokens.s3),
                Expanded(child: Text(name, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))),
                if (id == current) AppIcon.sm('check', color: t.primary),
              ]),
            ),
          ),
        );
    return SheetFrame(
      title: context.l10n.noteActFolderTitle,
      body: Column(children: [row('folder-none', context.l10n.noteActNoFolder, ''), for (final f in folders) row('folder-${f.id}', f.name, f.id)]),
      actions: const SizedBox.shrink(),
    );
  }
}

class _TagPicker extends StatefulWidget {
  const _TagPicker({required this.tags, required this.selected});
  final List<Tag> tags;
  final List<String> selected;

  @override
  State<_TagPicker> createState() => _TagPickerState();
}

class _TagPickerState extends State<_TagPicker> {
  late final Set<String> _sel = {...widget.selected};

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SheetFrame(
      title: context.l10n.noteActTagsTitle,
      body: Column(children: [
        for (final g in widget.tags)
          Semantics(
            button: true,
            selected: _sel.contains(g.id),
            label: '#${g.name}',
            excludeSemantics: true,
            child: GestureDetector(
              key: Key('tag-${g.id}'),
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() => _sel.contains(g.id) ? _sel.remove(g.id) : _sel.add(g.id)),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: AppTokens.touch),
                child: Row(children: [
                  AppIcon('tag', color: t.eventColors[g.colorIndex % t.eventColors.length]),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(child: Text('#${g.name}', style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))),
                  if (_sel.contains(g.id)) AppIcon.sm('check', color: t.primary),
                ]),
              ),
            ),
          ),
      ]),
      actions: KeyedSubtree(key: const Key('tags-done'), child: PillButton(label: context.l10n.noteActDone, leading: 'check', onTap: () => Navigator.of(context).pop(_sel.toList()))),
    );
  }
}
