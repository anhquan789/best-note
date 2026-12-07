import 'package:flutter/material.dart';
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
import '../../core/widgets/skeleton.dart';

/// SCR-NOTE-FOLDERS — thư mục một cấp: tạo, đổi tên/màu, đưa lên/xuống (kèm Hoàn tác), xóa (chuyển ghi chú ra ngoài hoặc vào thùng rác).
/// Trạng thái: default, empty, loading, error, ngoại tuyến (vẫn sửa được, đồng bộ sau), chỉ xem.
/// TODO: kéo thả đổi thứ tự (prototype dùng tay cầm ≡) chưa dựng; hiện dùng "Đưa lên/Đưa xuống". Số ghi chú theo thư mục chờ M2.
class FoldersPage extends ConsumerWidget {
  const FoldersPage({super.key});

  /// Số ghi chú không thuộc thư mục (dữ liệu mẫu của prototype).
  static const _noFolderCount = 4;

  void _toast(BuildContext c, String m, {SnackBarAction? action}) {
    final bar = ScaffoldMessenger.of(c);
    bar.hideCurrentSnackBar();
    bar.showSnackBar(SnackBar(content: Text(m), action: action));
  }

  Future<bool> _run(BuildContext context, Future<void> Function() op) async {
    try {
      await op();
      return true;
    } on FolderException catch (e) {
      if (context.mounted) _toast(context, e.message);
      return false;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final folders = ref.watch(foldersProvider);
    final offline = ref.watch(offlineProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final list = folders.asData?.value ?? const <Folder>[];
    final notifier = ref.read(foldersProvider.notifier);

    final paletteSize = t.eventColors;
    Future<void> openForm({Folder? folder}) async {
      final result = await showModalBottomSheet<({String name, int color})>(
        context: context,
        isScrollControlled: true,
        useRootNavigator: true,
        backgroundColor: t.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
        builder: (_) => _FolderForm(folder: folder, existing: list, defaultColor: list.length % paletteSize.length),
      );
      if (result == null || !context.mounted) return;
      final ok = await _run(context, () => folder == null ? notifier.create(result.name, result.color) : notifier.edit(folder.id, result.name, result.color));
      if (ok && context.mounted) _toast(context, folder == null ? 'Đã tạo thư mục “${result.name.trim()}”' : 'Đã lưu thư mục');
    }

    Future<void> move(Folder f, int delta) async {
      final before = list.map((x) => x.id).toList();
      final moved = await _run(context, () async {
        final done = await notifier.move(f.id, delta);
        if (!done && context.mounted) _toast(context, 'Đã ở vị trí ${delta < 0 ? 'đầu' : 'cuối'}');
        if (done && context.mounted) {
          _toast(context, 'Đã đổi thứ tự thư mục', action: SnackBarAction(label: 'Hoàn tác', onPressed: () => _run(context, () => notifier.restoreOrder(before))));
        }
      });
      if (!moved) return;
    }

    Future<void> confirmDelete(Folder f) async {
      final choice = await showDialog<bool?>(context: context, builder: (_) => _DeleteDialog(folder: f));
      if (choice == null || !context.mounted) return;
      final ok = await _run(context, () => notifier.delete(f.id, notesToTrash: choice));
      if (ok && context.mounted) _toast(context, 'Đã xóa thư mục “${f.name}”');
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

    final Widget body = folders.when(
      skipLoadingOnRefresh: false,
      loading: () => const NotesSkeleton(),
      error: (e, _) => StateBlock(
        art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
        title: 'Chưa tải được thư mục',
        text: e is FolderException ? e.message : 'Thử lại khi có mạng.',
        actions: [PillButton(label: 'Thử lại', kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(foldersProvider))],
      ),
      data: (items) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const _Section('Mặc định'),
        _Group(children: [
          _FixedRow(icon: 'notes', title: 'Tất cả ghi chú', count: items.fold<int>(_noFolderCount, (a, f) => a + f.count), primary: true),
          const _FixedRow(icon: 'note', title: 'Không thư mục', count: _noFolderCount),
        ]),
        const _Section('Thư mục của không gian'),
        if (items.isEmpty)
          StateBlock(
            art: const ToneArt(icon: 'folder', tone: NoteTone.neutral),
            title: 'Chưa có thư mục nào',
            text: 'Gom ghi chú theo chủ đề hoặc khách hàng để cả team dễ tìm.',
            actions: [
              if (canEdit)
                PillButton(label: 'Tạo thư mục đầu tiên', leading: 'plus', expand: false, onTap: () => openForm())
              else
                Text('Bạn chỉ có quyền xem nên chưa thể tạo thư mục.', textAlign: TextAlign.center, style: ts(t.ink3, 14)),
            ],
          )
        else
          _Group(children: [
            for (final f in items) _FolderRow(folder: f, canEdit: canEdit, onMore: () => openActions(f)),
          ]),
        if (canEdit && items.length > 1)
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s3, AppTokens.s5, 0),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              AppIcon.sm('drag', color: t.ink3),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: Text('Mở ⋮ rồi chọn “Đưa lên” hoặc “Đưa xuống” để sắp xếp lại.', style: ts(t.ink3, 12, h: 1.5))),
            ]),
          ),
        Padding(
          padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s3, AppTokens.s5, 0),
          child: Text('Một cấp thư mục. Thư mục không có quyền riêng: quyền theo vai trò của bạn trong không gian.', style: ts(t.ink3, 12, h: 1.5)),
        ),
      ]),
    );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s1, AppTokens.s1),
            child: Row(children: [
              _IconBtn(icon: 'arrow_left', label: 'Quay lại', onTap: () => context.canPop() ? context.pop() : context.go('/notes')),
              Expanded(child: Text('Thư mục', style: ts(t.ink, 17, w: FontWeight.w700))),
              if (canEdit && folders.hasValue) _IconBtn(icon: 'plus', label: 'Tạo thư mục', onTap: () => openForm()),
            ]),
          ),
          if (offline) const _Banner(icon: 'cloud_off', text: 'Ngoại tuyến — thay đổi thư mục sẽ đồng bộ khi có mạng', warn: true),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: AppTokens.s8),
              child: Column(children: [
                if (!canEdit) const _Banner(icon: 'info', text: 'Bạn chỉ có quyền xem thư mục.'),
                body,
              ]),
            ),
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
        Expanded(child: Text(text, style: ts(fg, 14, w: FontWeight.w600, h: 1.4))),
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
        child: Text(text.toUpperCase(), style: ts(context.tokens.ink3, 12, w: FontWeight.w700, ls: .7)),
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

class _FixedRow extends StatelessWidget {
  const _FixedRow({required this.icon, required this.title, required this.count, this.primary = false});
  final String icon, title;
  final int count;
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
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: primary ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
            child: AppIcon(icon, color: primary ? t.primary : t.ink2),
          ),
          const SizedBox(width: AppTokens.s3),
          Expanded(child: Text(title, style: ts(t.ink, 17, w: FontWeight.w700))),
          Text('$count', style: ts(t.ink3, 14)),
        ]),
      ),
    );
  }
}

class _FolderRow extends StatelessWidget {
  const _FolderRow({required this.folder, required this.canEdit, required this.onMore});
  final Folder folder;
  final bool canEdit;
  final VoidCallback onMore;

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
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
            child: AppIcon('folder', color: palette[folder.colorIndex % palette.length]),
          ),
          const SizedBox(width: AppTokens.s3),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(folder.name, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, 17, w: FontWeight.w700)),
              Text('${folder.count} ghi chú', style: ts(t.ink3, 12)),
            ]),
          ),
          if (canEdit)
            Semantics(
              button: true,
              label: 'Thao tác thư mục ${folder.name}',
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: onMore,
                child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('more_v', color: t.ink))),
              ),
            )
          else
            AppIcon('chevron_r', color: t.ink3),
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
                Expanded(child: Text(label, style: ts(danger ? t.danger : t.ink, 16, w: FontWeight.w600))),
              ]),
            ),
          ),
        );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s3, AppTokens.s5, AppTokens.s3),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.rGrab)))),
          const SizedBox(height: AppTokens.s3),
          Text(folder.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, 17, w: FontWeight.w800)),
          const SizedBox(height: AppTokens.s2),
          item('edit', 'edit', 'Đổi tên và màu'),
          item('up', 'arrow_up', 'Đưa lên'),
          item('down', 'arrow_down', 'Đưa xuống'),
          item('delete', 'trash', 'Xóa thư mục', danger: true),
        ]),
      ),
    );
  }
}

/// Sheet tạo/sửa thư mục: tên (kiểm ngay khi gõ), màu.
class _FolderForm extends StatefulWidget {
  const _FolderForm({required this.folder, required this.existing, required this.defaultColor});
  final Folder? folder;
  final List<Folder> existing;
  final int defaultColor;

  @override
  State<_FolderForm> createState() => _FolderFormState();
}

class _FolderFormState extends State<_FolderForm> {
  late final _ctrl = TextEditingController(text: widget.folder?.name ?? '');
  late int _color = widget.folder?.colorIndex ?? widget.defaultColor;
  bool _submitted = false;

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
            Center(child: Container(width: 40, height: 4, decoration: BoxDecoration(color: t.surface3, borderRadius: BorderRadius.circular(AppTokens.rGrab)))),
            const SizedBox(height: AppTokens.s3),
            Text(widget.folder == null ? 'Thư mục mới' : 'Sửa thư mục', style: ts(t.ink, 22, w: FontWeight.w800)),
            const SizedBox(height: AppTokens.s4),
            Text('Tên thư mục', style: ts(t.ink2, 14, w: FontWeight.w700)),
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
                style: ts(t.ink, 16),
                decoration: InputDecoration.collapsed(hintText: 'Ví dụ: Khách hàng Nhật', hintStyle: ts(t.ink3, 16)),
              ),
            ),
            if (err != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(err, style: ts(t.danger, 12))),
            const SizedBox(height: AppTokens.s4),
            Text('Màu', style: ts(t.ink2, 14, w: FontWeight.w700)),
            const SizedBox(height: AppTokens.s2),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (var i = 0; i < palette.length; i++)
                Semantics(
                  button: true,
                  selected: i == _color,
                  label: 'Màu ${i + 1}',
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
              Expanded(child: PillButton(label: 'Hủy', kind: BtnKind.text, onTap: () => Navigator.of(context).pop())),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: PillButton(label: 'Lưu', onTap: _save)),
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
                Text(title, style: ts(t.ink, 16, w: FontWeight.w700)),
                Text(sub, style: ts(t.ink2, 14)),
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
          Text('Xóa thư mục “${widget.folder.name}”?', style: ts(t.ink, 20, w: FontWeight.w800, h: 1.25)),
          const SizedBox(height: AppTokens.s2),
          Text('Thư mục có ${widget.folder.count} ghi chú. Bạn muốn xử lý ghi chú bên trong thế nào?', style: ts(t.ink2, 16, h: 1.5)),
          opt(false, 'Chuyển ra ngoài', 'Ghi chú vẫn còn, ở mục “Không thư mục”.'),
          opt(true, 'Chuyển vào thùng rác', 'Giữ 30 ngày rồi tự xóa hẳn.'),
          const SizedBox(height: AppTokens.s4),
          PillButton(label: 'Xóa thư mục', kind: BtnKind.danger, onTap: () => Navigator.of(context).pop(_toTrash)),
          const SizedBox(height: AppTokens.s2),
          PillButton(label: 'Hủy', kind: BtnKind.text, onTap: () => Navigator.of(context).pop()),
        ]),
      ),
    );
  }
}
