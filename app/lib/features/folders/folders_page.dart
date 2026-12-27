import 'package:flutter/material.dart';
import '../../data/providers/with_loaded.dart';
import '../../core/widgets/late_toast.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/folder.dart';
import '../../data/repositories/folders_repository.dart';
import '../../data/providers/folders_providers.dart';
import '../../data/providers/notes_providers.dart';
import '../../core/widgets/skeleton.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-NOTE-FOLDERS — thư mục một cấp: tạo, đổi tên/màu, kéo tay cầm ≡ hoặc đưa lên/xuống (kèm Hoàn tác), xóa (chuyển ghi chú ra ngoài hoặc vào thùng rác).
/// Trạng thái: default, empty, loading, error, ngoại tuyến (vẫn sửa được, đồng bộ sau), chỉ xem.
class FoldersPage extends ConsumerWidget {
  const FoldersPage({super.key});

  void _toast(BuildContext c, String m, {SnackBarAction? action}) {
    final bar = ScaffoldMessenger.of(c);
    bar.hideCurrentSnackBar();
    showAppSnackBar(bar, m, action: action);
  }

  /// [late] dành cho nút trên thông báo: lấy sẵn lúc trang còn mở, vì bấm nút có thể là sau khi đã rời trang.
  Future<bool> _run(BuildContext context, Future<void> Function() op, [LateToast? late]) async {
    final gone = late ?? LateToast(context);
    try {
      await op();
      return true;
    } on FolderException catch (e) {
      context.mounted ? _toast(context, context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
      return false;
    }
  }

  SnackBarAction _undoOrder(BuildContext context, List<String> before) {
    final container = ProviderScope.containerOf(context, listen: false);
    final gone = LateToast(context);
    return SnackBarAction(label: context.l10n.foldersUndo, onPressed: () => _run(context, () => withLoaded(container, foldersProvider, (n) => n.restoreOrder(before)), gone));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final folders = ref.watch(foldersProvider);
    final offline = ref.watch(offlineProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final list = folders.asData?.value ?? const <Folder>[];
    // Đếm từ ghi chú thật (không gồm thùng rác); chưa tải xong hoặc lỗi thì không biết nên không ghi số (#624).
    final notesState = ref.watch(notesProvider);
    final notes = notesState.hasError ? null : notesState.value?.notes; // đang đọc lại thì giữ số cũ
    final notifier = ref.read(foldersProvider.notifier);

    final paletteSize = t.eventColors;
    Future<void> openForm({Folder? folder}) async {
      final result = await showModalBottomSheet<({String name, int color})>(
        context: context,
        isScrollControlled: true,
        useRootNavigator: true,
        backgroundColor: t.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
        builder: (_) => _FolderForm(
          folder: folder,
          existing: list,
          defaultColor: list.length % paletteSize.length,
          stillExists: () => folder == null || (ref.read(foldersProvider).asData?.value.any((f) => f.id == folder.id) ?? false),
        ),
      );
      if (result == null || !context.mounted) return;
      final ok = await _run(context, () => folder == null ? notifier.create(result.name, result.color) : notifier.edit(folder.id, result.name, result.color));
      if (ok && context.mounted) _toast(context, folder == null ? context.l10n.foldersCreated(result.name.trim()) : context.l10n.foldersSaved);
    }

    Future<void> move(Folder f, int delta) async {
      final before = list.map((x) => x.id).toList();
      final moved = await _run(context, () async {
        final done = await notifier.move(f.id, delta);
        if (!done && context.mounted) _toast(context, (delta < 0 ? context.l10n.foldersAtTop : context.l10n.foldersAtBottom));
        if (done && context.mounted) {
          _toast(context, context.l10n.foldersReordered, action: _undoOrder(context, before));
        }
      });
      if (!moved) return;
    }

    Future<void> drop(int from, int to) async {
      if (from == to) return;
      final before = list.map((x) => x.id).toList();
      await _run(context, () async {
        if (await notifier.moveTo(before[from], to) && context.mounted) {
          _toast(context, context.l10n.foldersReordered, action: _undoOrder(context, before));
        }
      });
    }

    Future<void> confirmDelete(Folder f) async {
      final choice = await showDialog<bool?>(context: context, builder: (_) => _DeleteDialog(folder: f));
      if (choice == null || !context.mounted) return;
      final ok = await _run(context, () => notifier.delete(f.id, notesToTrash: choice));
      if (ok && context.mounted) _toast(context, context.l10n.foldersDeleted(f.name));
    }

    Future<void> openActions(Folder f) async {
      final action = await showModalBottomSheet<String>(
        context: context,
        useRootNavigator: true,
        backgroundColor: t.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
        builder: (_) => _ActionsSheet(folder: f),
      );
      if (action == null || !context.mounted) return;
      switch (action) {
        case 'edit':
          await openForm(folder: f);
        case 'up':
          await move(f, -1);
        case 'down':
          await move(f, 1);
        case 'delete':
          await confirmDelete(f);
      }
    }

    Widget box(Widget child) => SliverToBoxAdapter(child: child);
    final List<Widget> body = folders.when(
      skipLoadingOnRefresh: false,
      loading: () => [box(const NotesSkeleton())],
      error: (e, _) => [box(StateBlock(
        art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
        title: context.l10n.foldersErrorTitle,
        text: e is FolderException ? context.l10n.errMsg(e.message) : context.l10n.foldersErrorText,
        actions: [PillButton(label: context.l10n.foldersRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(foldersProvider))],
      ))],
      data: (items) => [
        box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        _Section(context.l10n.foldersSectionDefault),
        _Group(children: [
          _FixedRow(key: const Key('folders-all'), countKey: const Key('folders-all-count'), icon: 'notes', title: context.l10n.foldersAllNotes, count: notes?.length, primary: true),
          _FixedRow(countKey: const Key('folders-none-count'), icon: 'note', title: context.l10n.foldersNoFolder, count: notes?.where((n) => n.folderId.isEmpty).length),
        ]),
        _Section(context.l10n.foldersSectionWorkspace),
        ])),
        if (items.isEmpty)
          box(StateBlock(
            art: const ToneArt(icon: 'folder', tone: NoteTone.neutral),
            title: context.l10n.foldersEmptyTitle,
            text: teamCopy(ref, context.l10n.foldersEmptyText, solo: context.l10n.foldersEmptyTextSolo),
            actions: [
              if (canEdit)
                PillButton(label: context.l10n.foldersCreateFirst, leading: 'plus', expand: false, onTap: () => openForm())
              else
                Text(context.l10n.foldersEmptyViewOnly, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tSm)),
            ],
          ))
        else if (canEdit && items.length > 1)
          _SortableGroup(folders: items, onDrop: drop, onMore: openActions)
        else
          box(_Group(children: [
            for (final f in items) _FolderRow(folder: f, canEdit: canEdit, onMore: () => openActions(f)),
          ])),
        box(Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (canEdit && items.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s3, AppTokens.s5, 0),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppIcon.sm('drag', color: t.ink3),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: Text(context.l10n.foldersReorderHint, style: ts(t.ink3, AppTokens.tXs, h: 1.5))),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s3, AppTokens.s5, 0),
          child: Text(context.l10n.foldersPermNote, style: ts(t.ink3, AppTokens.tXs, h: 1.5)),
        ),
        ])),
      ],
    );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s1, AppTokens.s1),
            child: Row(children: [
              _IconBtn(icon: 'arrow_left', label: context.l10n.foldersBack, onTap: () => context.canPop() ? context.pop() : context.go('/notes')),
              Expanded(child: Text(context.l10n.foldersTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
              if (canEdit && folders.hasValue) _IconBtn(icon: 'plus', label: context.l10n.foldersCreateLabel, onTap: () => openForm()),
            ]),
          ),
          if (offline) _Banner(icon: 'cloud_off', text: offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.foldersOffline), warn: true),
          Expanded(
            child: CustomScrollView(slivers: [
              if (!canEdit) box(_Banner(icon: 'info', text: context.l10n.foldersViewOnlyNote)),
              ...body,
              const SliverPadding(padding: EdgeInsets.only(bottom: AppTokens.s8)),
            ]),
          ),
        ]),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.label, required this.onTap});
  final String icon, label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        label: label,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: context.tokens.ink))),
        ),
      );
}

class _Banner extends StatelessWidget {
  const _Banner({required this.icon, required this.text, this.warn = false});
  final String icon, text;
  final bool warn;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final bg = warn ? t.warnSoft : t.infoSoft, fg = warn ? t.warn : t.info;
    return Container(
      margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, 0),
      padding: const EdgeInsets.all(AppTokens.s3),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rMd)),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        AppIcon.sm(icon, color: fg),
        const SizedBox(width: AppTokens.s2),
        Expanded(child: Text(text, style: ts(fg, AppTokens.tSm, w: FontWeight.w600, h: 1.4))),
      ]),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s5, AppTokens.s5, AppTokens.s2),
        child: Text(text.toUpperCase(), style: ts(context.tokens.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .7)),
      );
}

class _Group extends StatelessWidget {
  const _Group({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
      child: Column(children: [
        for (var i = 0; i < children.length; i++) ...[if (i > 0) Divider(height: 1, color: t.line), children[i]],
      ]),
    );
  }
}

/// Khung thư mục khi sắp xếp được: cùng dáng [_Group], mỗi dòng kéo được bằng tay cầm; kéo sát mép thì danh sách tự cuộn.
class _SortableGroup extends StatelessWidget {
  const _SortableGroup({required this.folders, required this.onDrop, required this.onMore});
  final List<Folder> folders;
  final void Function(int from, int to) onDrop;
  final void Function(Folder) onMore;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
      sliver: DecoratedSliver(
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
        sliver: SliverReorderableList(
          itemCount: folders.length,
          onReorderItem: onDrop,
          proxyDecorator: (child, _, _) => Material(
            type: MaterialType.transparency,
            child: DecoratedBox(decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), boxShadow: t.elev2), child: child),
          ),
          itemBuilder: (context, i) {
            final f = folders[i];
            return Column(key: ValueKey('folder-row-${f.id}'), mainAxisSize: MainAxisSize.min, children: [
              if (i > 0) Divider(height: 1, color: t.line),
              _FolderRow(folder: f, canEdit: true, onMore: () => onMore(f), dragIndex: i),
            ]);
          },
        ),
      ),
    );
  }
}

class _FixedRow extends StatelessWidget {
  const _FixedRow({super.key, required this.countKey, required this.icon, required this.title, required this.count, this.primary = false});
  final Key countKey;
  final String icon, title;
  final int? count;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
        child: Row(children: [
          Container(
            width: AppTokens.s10,
            height: AppTokens.s10,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: primary ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
            child: AppIcon(icon, color: primary ? t.primary : t.ink2),
          ),
          const SizedBox(width: AppTokens.s3),
          Expanded(child: Text(title, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
          if (count != null) Text(key: countKey, '$count', style: ts(t.ink3, AppTokens.tSm)),
        ]),
      ),
    );
  }
}

class _FolderRow extends StatelessWidget {
  const _FolderRow({required this.folder, required this.canEdit, required this.onMore, this.dragIndex});
  final Folder folder;
  final bool canEdit;
  final VoidCallback onMore;

  /// Vị trí trong danh sách kéo được; null = không có tay cầm.
  final int? dragIndex;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, canEdit ? AppTokens.s1 : AppTokens.s4, AppTokens.s2),
        child: Row(children: [
          Container(
            width: AppTokens.s10,
            height: AppTokens.s10,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
            child: AppIcon('folder', color: palette[folder.colorIndex % palette.length]),
          ),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(folder.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700)),
              Text(context.l10n.foldersNoteCount(folder.count), style: ts(t.ink3, AppTokens.tXs)),
            ]),
          ),
          if (canEdit)
            Semantics(
              button: true,
              label: context.l10n.foldersActionsLabel(folder.name),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onMore,
                child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('more_v', color: t.ink))),
              ),
            )
          else
            AppIcon('chevron_r', color: t.ink3),
          // Trình đọc màn hình dùng "Đưa lên/Đưa xuống" trong ⋮ nên tay cầm không vào cây trợ năng.
          if (dragIndex case final i?)
            ExcludeSemantics(
              child: ReorderableDragStartListener(
                key: Key('folder-drag-${folder.id}'),
                index: i,
                child: ColoredBox(color: Colors.transparent, child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('drag', color: t.ink3)))),
              ),
            ),
        ]),
      ),
    );
  }
}

class _ActionsSheet extends StatelessWidget {
  const _ActionsSheet({required this.folder});
  final Folder folder;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget item(String id, String icon, String label, {bool danger = false}) => Semantics(
          button: true,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => Navigator.of(context).pop(id),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              child: Row(children: [
                AppIcon(icon, color: danger ? t.danger : t.ink),
                const SizedBox(width: AppTokens.s4),
                Expanded(child: Text(label, style: ts(danger ? t.danger : t.ink, AppTokens.tBody, w: FontWeight.w600))),
              ]),
            ),
          ),
        );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s3, AppTokens.s5, AppTokens.s3),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SheetGrabber(),
          const SizedBox(height: AppTokens.s3),
          Text(folder.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tH, w: FontWeight.w800)),
          const SizedBox(height: AppTokens.s2),
          item('edit', 'edit', context.l10n.foldersActRename),
          item('up', 'arrow_up', context.l10n.foldersActUp),
          item('down', 'arrow_down', context.l10n.foldersActDown),
          item('delete', 'trash', context.l10n.foldersActDelete, danger: true),
        ]),
      ),
    );
  }
}

/// Sheet tạo/sửa thư mục: tên (kiểm ngay khi gõ), màu.
class _FolderForm extends StatefulWidget {
  const _FolderForm({required this.folder, required this.existing, required this.defaultColor, required this.stillExists});
  final bool Function() stillExists;
  final Folder? folder;
  final List<Folder> existing;
  final int defaultColor;

  @override
  State<_FolderForm> createState() => _FolderFormState();
}

class _FolderFormState extends State<_FolderForm> {
  late final _ctrl = TextEditingController(text: widget.folder?.name ?? '');
  late int _color = widget.folder?.colorIndex ?? widget.defaultColor;
  bool _submitted = false, _gone = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String? get _error {
    final e = validateFolderName(_ctrl.text, widget.existing, exceptId: widget.folder?.id);
    final empty = _ctrl.text.trim().isEmpty;
    return (empty && !_submitted) ? null : e;
  }

  void _save() {
    setState(() => _submitted = true);
    // Máy khác đã xóa thư mục đang sửa: giữ bảng và chữ đã gõ, báo rõ (Q289).
    if (!widget.stillExists()) {
      setState(() => _gone = true);
      return;
    }
    if (validateFolderName(_ctrl.text, widget.existing, exceptId: widget.folder?.id) == null) {
      Navigator.of(context).pop((name: _ctrl.text.trim(), color: _color));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    final err = _error;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s3, AppTokens.s5, AppTokens.s4),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SheetGrabber(),
            const SizedBox(height: AppTokens.s3),
            Text(widget.folder == null ? context.l10n.foldersFormNew : context.l10n.foldersFormEdit, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800)),
            const SizedBox(height: AppTokens.s4),
            Text(context.l10n.foldersNameLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
            const SizedBox(height: AppTokens.s2),
            Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: err == null ? t.line : t.danger, width: 1.5)),
              child: TextField(
                controller: _ctrl,
                autofocus: true,
                onChanged: (_) => setState(() {}),
                onSubmitted: (_) => _save(),
                style: ts(t.ink, AppTokens.tBody),
                decoration: InputDecoration.collapsed(hintText: context.l10n.foldersNameHint, hintStyle: ts(t.ink3, AppTokens.tBody)),
              ),
            ),
            if (err != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(context.l10n.errMsg(err), style: ts(t.danger, AppTokens.tXs))),
            if (_gone) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(context.l10n.errItemDeletedElsewhere, style: ts(t.danger, AppTokens.tXs))),
            const SizedBox(height: AppTokens.s4),
            Text(context.l10n.foldersColorLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
            const SizedBox(height: AppTokens.s2),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (var i = 0; i < palette.length; i++)
                Semantics(
                  button: true,
                  selected: i == _color,
                  label: context.l10n.foldersColorN(i + 1),
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => setState(() => _color = i),
                    child: Container(
                      width: AppTokens.touch,
                      height: AppTokens.touch,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: palette[i],
                        borderRadius: BorderRadius.circular(AppTokens.d14),
                        boxShadow: i == _color ? [BoxShadow(color: t.surface, spreadRadius: 3), BoxShadow(color: t.ink, spreadRadius: 5)] : null,
                      ),
                      child: i == _color ? AppIcon('check', color: t.onColor) : null,
                    ),
                  ),
                ),
            ]),
            const SizedBox(height: AppTokens.s5),
            Row(children: [
              Expanded(child: PillButton(label: context.l10n.foldersCancel, kind: BtnKind.text, onTap: () => Navigator.of(context).pop())),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: PillButton(label: context.l10n.foldersSave, onTap: _save)),
            ]),
          ]),
        ),
      ),
    );
  }
}

/// Hộp thoại xóa: chọn chuyển ghi chú ra "Không thư mục" (false) hoặc vào thùng rác (true). Trả null nếu hủy.
class _DeleteDialog extends StatefulWidget {
  const _DeleteDialog({required this.folder});
  final Folder folder;

  @override
  State<_DeleteDialog> createState() => _DeleteDialogState();
}

class _DeleteDialogState extends State<_DeleteDialog> {
  bool _toTrash = false;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget opt(bool value, String title, String sub) => Semantics(
          button: true,
          selected: _toTrash == value,
          label: title,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _toTrash = value),
            child: Container(
              margin: const EdgeInsets.only(top: AppTokens.s2),
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              padding: const EdgeInsets.all(AppTokens.s3),
              decoration: BoxDecoration(
                color: _toTrash == value ? t.primarySoft : t.surface2,
                borderRadius: BorderRadius.circular(AppTokens.rMd),
                border: _toTrash == value ? Border.all(color: t.primary, width: 1.5) : null,
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                Text(sub, style: ts(t.ink2, AppTokens.tSm)),
              ]),
            ),
          ),
        );
    return Dialog(
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.s5),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.l10n.foldersDeleteTitle(widget.folder.name), style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25)),
          const SizedBox(height: AppTokens.s2),
          Text(context.l10n.foldersDeleteText(widget.folder.count), style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          opt(false, context.l10n.foldersOptMoveOut, context.l10n.foldersOptMoveOutSub),
          opt(true, context.l10n.foldersOptTrash, context.l10n.foldersOptTrashSub),
          const SizedBox(height: AppTokens.s4),
          PillButton(label: context.l10n.foldersActDelete, kind: BtnKind.danger, onTap: () => Navigator.of(context).pop(_toTrash)),
          const SizedBox(height: AppTokens.s2),
          PillButton(label: context.l10n.foldersCancel, kind: BtnKind.text, onTap: () => Navigator.of(context).pop()),
        ]),
      ),
    );
  }
}
