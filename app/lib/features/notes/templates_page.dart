import '../../core/widgets/late_toast.dart';
import '../../data/providers/with_loaded.dart';
import '../../core/widgets/min_height.dart';
import 'package:flutter/material.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/note_template.dart';
import '../../data/providers/templates_providers.dart';
import '../../data/repositories/templates_repository.dart';
import '../../core/theme/app_motion.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/sheet_parts.dart';

/// SCR-NOTE-TEMPLATES — duyệt mẫu bằng cách vuốt ngang, dùng mẫu, lưu mẫu của team, đổi tên, xóa (có Hoàn tác).
/// Trạng thái: default, empty, loading, error, ngoại tuyến (dùng mẫu đã tải), chỉ xem.
/// TODO(chờ chủ dự án): "Lưu thành mẫu" thẳng từ ghi chú đang mở (hiện lấy nội dung của mẫu đang xem).
class TemplatesPage extends ConsumerStatefulWidget {
  const TemplatesPage({super.key});

  @override
  ConsumerState<TemplatesPage> createState() => _TemplatesPageState();
}

class _TemplatesPageState extends ConsumerState<TemplatesPage> {
  final _pages = PageController(viewportFraction: .86);
  int _cur = 0;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _toast(String m, {SnackBarAction? action}) {
    final bar = ScaffoldMessenger.of(context);
    bar.hideCurrentSnackBar();
    showAppSnackBar(bar, m, action: action);
  }

  /// [late] dành cho nút trên thông báo: lấy sẵn lúc trang còn mở, vì bấm nút có thể là sau khi đã rời trang.
  Future<bool> _run(Future<void> Function() op, [LateToast? late]) async {
    final gone = late ?? LateToast(context);
    try {
      await op();
      return true;
    } on TemplateException catch (e) {
      mounted ? _toast(context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
      return false;
    }
  }

  void _go(int i) => _pages.goTo(context, i);

  Future<String?> _askName(String title, String hint, List<NoteTemplate> all, {NoteTemplate? editing, String? note}) {
    final t = context.tokens;
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
      builder: (_) => _NameSheet(
        title: title,
        hint: hint,
        existing: all,
        editing: editing,
        note: note,
        stillExists: () => editing == null || (ref.read(templatesProvider).asData?.value.any((x) => x.id == editing.id) ?? false),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final templates = ref.watch(templatesProvider);
    final offline = ref.watch(offlineProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final list = templates.asData?.value ?? const <NoteTemplate>[];
    final cur = list.isEmpty ? null : list[_cur.clamp(0, list.length - 1)];
    final notifier = ref.read(templatesProvider.notifier);

    Future<void> save() async {
      if (cur == null) return;
      final l10n = context.l10n;
      final name = await _askName(l10n.tplSaveAs, l10n.tplNameHint, list, note: l10n.tplSaveNote(cur.name));
      if (name == null || !mounted) return;
      if (await _run(() => notifier.create(name, cur.blocks)) && mounted) {
        _toast(l10n.tplSaved(name.trim()));
        final n = ref.read(templatesProvider).asData?.value.length ?? 1;
        _go(n - 1);
      }
    }

    Future<void> menu(NoteTemplate tp) async {
      final l10n = context.l10n;
      final choice = await showModalBottomSheet<String>(
        context: context,
        useRootNavigator: true,
        backgroundColor: t.surface,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
        builder: (_) => _MenuSheet(title: tp.name),
      );
      if (choice == null || !mounted) return;
      if (choice == 'rename') {
        final name = await _askName(l10n.tplRenameTitle, tp.name, list, editing: tp);
        if (name != null && mounted && await _run(() => notifier.rename(tp.id, name)) && mounted) _toast(l10n.tplRenamed);
      } else {
        ({NoteTemplate template, int index})? removed;
        final ok = await _run(() async => removed = await notifier.delete(tp.id));
        if (ok && mounted && removed != null) {
          final r = removed!;
          final container = ProviderScope.containerOf(this.context, listen: false);
          final gone = LateToast(this.context);
          _toast(l10n.tplDeleted(r.template.name), action: SnackBarAction(label: l10n.noteActUndo, onPressed: () => _run(() => withLoaded(container, templatesProvider, (n) => n.undoDelete(r.template, r.index)), gone)));
        }
      }
    }

    final Widget body = templates.when(
      skipLoadingOnRefresh: false,
      loading: () => const NotesSkeleton(),
      error: (e, _) => StateBlock(
        art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
        title: context.l10n.tplLoadError,
        text: e is TemplateException ? context.l10n.errMsg(e.message) : context.l10n.tplLoadErrorText,
        actions: [PillButton(label: context.l10n.noteViewsRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(templatesProvider))],
      ),
      data: (_) => list.isEmpty
          ? StateBlock(
              art: ToneArt(icon: 'template', tone: NoteTone.neutral),
              title: context.l10n.tplEmptyTitle,
              text: context.l10n.tplEmptyText,
            )
          : Column(children: [
              Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s3), child: Text(context.l10n.tplHint, style: ts(t.ink2, AppTokens.tSm, h: 1.5))),
              SizedBox(
                height: AppTokens.d360,
                child: PageView.builder(
                  controller: _pages,
                  itemCount: list.length,
                  onPageChanged: (i) => setState(() => _cur = i),
                  itemBuilder: (_, i) => Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppTokens.s1h),
                    child: _TemplateCard(template: list[i], active: i == _cur, canEdit: canEdit, onMenu: () => menu(list[i])),
                  ),
                ),
              ),
              const SizedBox(height: AppTokens.s2),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                _IconBtn(icon: 'chevron_l', label: context.l10n.tplPrev, onTap: _cur > 0 ? () => _go(_cur - 1) : null),
                Wrap(children: [
                  for (var i = 0; i < list.length; i++)
                    Semantics(
                      button: true,
                      label: list[i].name,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _go(i),
                        child: SizedBox(width: AppTokens.s6, height: AppTokens.touch, child: Center(child: AnimatedContainer(duration: context.motion.base, curve: AppMotion.standard, width: i == _cur ? 20 : 8, height: 8, decoration: BoxDecoration(color: i == _cur ? t.primary : t.surface3, borderRadius: BorderRadius.circular(AppTokens.d4))))),
                      ),
                    ),
                ]),
                _IconBtn(icon: 'chevron_r', label: context.l10n.tplNext, onTap: _cur < list.length - 1 ? () => _go(_cur + 1) : null),
              ]),
            ]),
    );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: MinHeightPage(child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s1, AppTokens.s1),
            child: Row(children: [
              _IconBtn(icon: 'arrow_left', label: context.l10n.pinnedBack, onTap: () => context.canPop() ? context.pop() : context.go('/notes/new')),
              Expanded(child: Text(context.l10n.tplTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
              if (canEdit && cur != null) _IconBtn(icon: 'plus', label: context.l10n.tplSaveAs, onTap: save),
            ]),
          ),
          if (offline)
            Container(
              margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s1, AppTokens.s4, 0),
              padding: const EdgeInsets.all(AppTokens.s3),
              decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                AppIcon.sm('cloud_off', color: t.warn),
                const SizedBox(width: AppTokens.s2),
                Expanded(child: Text(context.l10n.tplOffline, style: ts(t.warn, AppTokens.tSm, w: FontWeight.w600, h: 1.4))),
              ]),
            ),
          Expanded(child: SingleChildScrollView(child: body)),
          if (cur != null)
            Container(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3),
              decoration: BoxDecoration(color: t.bg, border: Border(top: BorderSide(color: t.line))),
              child: SafeArea(
                top: false,
                child: Row(children: [
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(cur.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                      Text(cur.description, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
                    ]),
                  ),
                  const SizedBox(width: AppTokens.s3),
                  PillButton(
                    label: context.l10n.tplUse,
                    expand: false,
                    onTap: canEdit ? () => context.pushReplacement(Uri(path: '/notes/editor', queryParameters: {'start': 'template', 'tpl': cur.id}).toString()) : null,
                  ),
                ]),
              ),
            ),
        ])),
      ),
    );
  }
}

class _IconBtn extends StatelessWidget {
  const _IconBtn({required this.icon, required this.label, required this.onTap});
  final String icon, label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      enabled: onTap != null,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon(icon, color: onTap == null ? t.ink3 : t.ink))),
      ),
    );
  }
}

/// Thẻ xem trước một mẫu: tiêu đề, loại (có sẵn / của team) và nội dung dạng tờ giấy.
class _TemplateCard extends StatelessWidget {
  const _TemplateCard({required this.template, required this.active, required this.canEdit, required this.onMenu});
  final NoteTemplate template;
  final bool active, canEdit;
  final VoidCallback onMenu;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    return AnimatedScale(
      scale: active ? 1 : .95,
      duration: context.motion.base,
      child: Container(
        padding: const EdgeInsets.all(AppTokens.s4),
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rXl), border: Border.all(color: active ? t.primary : t.line, width: active ? 1.5 : 1), boxShadow: active ? t.elev2 : t.elev1),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            Container(width: AppTokens.d36, height: AppTokens.d36, alignment: Alignment.center, decoration: BoxDecoration(color: palette[template.colorIndex % palette.length], shape: BoxShape.circle), child: AppIcon.sm(template.icon, color: t.onColor)),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(template.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                Text(template.custom ? context.l10n.tplTeam : context.l10n.tplBuiltin, style: ts(t.ink3, AppTokens.tXs)),
              ]),
            ),
            if (template.custom && canEdit)
              Semantics(
                button: true,
                label: context.l10n.tplActions(template.name),
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: onMenu,
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('more_v', color: t.ink))),
                ),
              ),
          ]),
          const SizedBox(height: AppTokens.s3),
          Expanded(
            child: ClipRect(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppTokens.s3),
                decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rMd)),
                child: SingleChildScrollView(
                  physics: const NeverScrollableScrollPhysics(),
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [for (final b in template.blocks) _Block(block: b)]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _Block extends StatelessWidget {
  const _Block({required this.block});
  final TemplateBlock block;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    switch (block.kind) {
      case TemplateBlockKind.title:
        return Padding(padding: const EdgeInsets.only(bottom: AppTokens.s2), child: Text(block.text, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800, h: 1.3)));
      case TemplateBlockKind.heading:
        return Padding(padding: const EdgeInsets.only(top: AppTokens.s2, bottom: AppTokens.sHalf), child: Text(block.text, style: ts(t.primary, AppTokens.tXs, w: FontWeight.w700, ls: .3)));
      case TemplateBlockKind.paragraph:
        return Text(block.text, style: ts(t.ink2, AppTokens.tSm, h: 1.4));
      case TemplateBlockKind.task:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: AppTokens.sHalf),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Container(width: AppTokens.s4, height: AppTokens.s4, margin: const EdgeInsets.only(top: AppTokens.sHalf), decoration: BoxDecoration(border: Border.all(color: t.ink3, width: AppTokens.d1p5), borderRadius: BorderRadius.circular(AppTokens.d4))),
            const SizedBox(width: AppTokens.s2),
            Expanded(child: Text(block.text, style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
          ]),
        );
    }
  }
}

class _MenuSheet extends StatelessWidget {
  const _MenuSheet({required this.title});
  final String title;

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
              child: Row(children: [AppIcon(icon, color: danger ? t.danger : t.ink), const SizedBox(width: AppTokens.s4), Expanded(child: Text(label, style: ts(danger ? t.danger : t.ink, AppTokens.tBody, w: FontWeight.w600)))]),
            ),
          ),
        );
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s3, AppTokens.s5, AppTokens.s3),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          const SheetGrabber(),
          const SizedBox(height: AppTokens.s3),
          Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tH, w: FontWeight.w800)),
          const SizedBox(height: AppTokens.s2),
          item('rename', 'edit', context.l10n.tplRename),
          item('delete', 'trash', context.l10n.tplDelete, danger: true),
        ]),
      ),
    );
  }
}

/// Sheet nhập tên mẫu (lưu mới hoặc đổi tên), kiểm tên ngay khi gõ.
class _NameSheet extends StatefulWidget {
  const _NameSheet({required this.title, required this.hint, required this.existing, required this.stillExists, this.editing, this.note});
  final bool Function() stillExists;
  final String title, hint;
  final List<NoteTemplate> existing;
  final NoteTemplate? editing;
  final String? note;

  @override
  State<_NameSheet> createState() => _NameSheetState();
}

class _NameSheetState extends State<_NameSheet> {
  late final _ctrl = TextEditingController(text: widget.editing?.name ?? '');
  bool _submitted = false, _gone = false;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String? get _error {
    final e = validateTemplateName(_ctrl.text, widget.existing, exceptId: widget.editing?.id);
    return (_ctrl.text.trim().isEmpty && !_submitted) ? null : e;
  }

  void _save() {
    setState(() => _submitted = true);
    // Máy khác đã xóa mẫu đang đổi tên: giữ bảng và chữ đã gõ, báo rõ (Q289).
    if (!widget.stillExists()) {
      setState(() => _gone = true);
      return;
    }
    if (validateTemplateName(_ctrl.text, widget.existing, exceptId: widget.editing?.id) == null) Navigator.of(context).pop(_ctrl.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final err = _error;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s3, AppTokens.s5, AppTokens.s4),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SheetGrabber(),
            const SizedBox(height: AppTokens.s3),
            Text(widget.title, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800)),
            const SizedBox(height: AppTokens.s4),
            Text(context.l10n.tplNameLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
            const SizedBox(height: AppTokens.s2),
            Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: err == null ? t.line : t.danger, width: AppTokens.d1p5)),
              child: TextField(controller: _ctrl, autofocus: true, onChanged: (_) => setState(() {}), onSubmitted: (_) => _save(), style: ts(t.ink, AppTokens.tBody), decoration: InputDecoration.collapsed(hintText: widget.hint, hintStyle: ts(t.ink3, AppTokens.tBody))),
            ),
            if (err != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(context.l10n.errMsg(err), style: ts(t.danger, AppTokens.tXs))),
            if (_gone) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(context.l10n.errItemDeletedElsewhere, style: ts(t.danger, AppTokens.tXs))),
            if (widget.note != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s3), child: Text(widget.note!, style: ts(t.ink3, AppTokens.tSm, h: 1.5))),
            const SizedBox(height: AppTokens.s5),
            Row(children: [
              Expanded(child: PillButton(label: context.l10n.noteViewsCancel, kind: BtnKind.text, onTap: () => Navigator.of(context).pop())),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: PillButton(label: context.l10n.tplSave, onTap: _save)),
            ]),
          ]),
        ),
      ),
    );
  }
}
