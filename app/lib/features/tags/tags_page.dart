import 'dart:async';

import '../../core/widgets/late_toast.dart';
import '../../core/widgets/min_height.dart';
import '../../core/widgets/app_snack_bar.dart';
import '../../core/widgets/note_time_text.dart';
import 'package:flutter/material.dart';
import '../../l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/note.dart';
import '../../data/models/tag.dart';
import '../../data/providers/notes_providers.dart';
import '../../data/providers/tags_providers.dart';
import '../../data/repositories/tags_repository.dart';
import '../../core/theme/app_motion.dart';
import '../../l10n/l10n.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

/// SCR-NOTE-TAGS — tìm hoặc tạo thẻ, danh sách (mở rộng xem ghi chú) hoặc đám mây, sửa màu/tên, xóa.
/// Trạng thái: default, empty, không khớp, loading, error, ngoại tuyến (vẫn sửa được), chỉ xem.
class TagsPage extends ConsumerStatefulWidget {
  const TagsPage({super.key});

  @override
  ConsumerState<TagsPage> createState() => _TagsPageState();
}

class _TagsPageState extends ConsumerState<TagsPage> {
  ScaffoldMessengerState? _pickColorAt; // nơi đang hiện thông báo mang nút "Chọn màu"; null khi không hiện
  Object? _pickColorBar;
  final _q = TextEditingController();
  bool _cloud = false;
  String _open = '';

  @override
  void initState() {
    super.initState();
    _q.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _q.dispose();
    // Nút "Chọn màu" mở bảng ngay trên trang này: rời trang thì cất thông báo, không để lại nút bấm không làm gì.
    final at = _pickColorAt;
    if (at != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (at.mounted) at.hideCurrentSnackBar();
      });
    }
    super.dispose();
  }

  ScaffoldFeatureController<SnackBar, SnackBarClosedReason> _toast(String m, {SnackBarAction? action}) {
    final bar = ScaffoldMessenger.of(context);
    bar.hideCurrentSnackBar();
    return showAppSnackBar(bar, m, action: action);
  }

  Future<bool> _run(Future<void> Function() op) async {
    final gone = LateToast(context);
    try {
      await op();
      return true;
    } on TagException catch (e) {
      mounted ? _toast(context.l10n.errMsg(e.message)) : gone.show(gone.l10n.errMsg(e.message));
      return false;
    }
  }

  Future<void> _create(String raw) async {
    final notifier = ref.read(tagsProvider.notifier);
    Tag? created;
    final ok = await _run(() async => created = await notifier.create(raw));
    if (!ok || !mounted || created == null) return;
    _q.clear();
    final tag = created!;
    final bar = _toast(context.l10n.tagsCreated(tag.name), action: SnackBarAction(label: context.l10n.tagsPickColor, onPressed: () {
      if (mounted) _edit(tag);
    }));
    _pickColorAt = ScaffoldMessenger.of(context);
    _pickColorBar = bar;
    unawaited(bar.closed.then((_) {
      if (identical(_pickColorBar, bar)) _pickColorAt = null;
    }));
  }

  Future<void> _edit(Tag tag) async {
    final t = context.tokens;
    final tags = ref.read(tagsProvider).asData?.value ?? const <Tag>[];
    final result = await showModalBottomSheet<({String? name, int color, bool delete, String? mergeInto})>(
      context: context,
      isScrollControlled: true,
      useRootNavigator: true,
      backgroundColor: t.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(AppTokens.rXl))),
      builder: (_) => _TagForm(tag: tag, existing: tags, stillExists: () => ref.read(tagsProvider).asData?.value.any((g) => g.id == tag.id) ?? false),
    );
    if (result == null || !mounted) return;
    final notifier = ref.read(tagsProvider.notifier);
    final target = result.mergeInto == null ? null : tags.where((g) => g.id == result.mergeInto).firstOrNull;
    if (target != null) {
      final sure = await showDialog<bool>(context: context, builder: (_) => _ConfirmMerge(from: tag, into: target));
      if (sure != true || !mounted) return;
      if (await _run(() => notifier.merge(tag.id, target.id)) && mounted) _toast(context.l10n.tagsMerged(tag.name, target.name));
      return;
    }
    if (result.delete) {
      final sure = await showDialog<bool>(context: context, builder: (_) => _ConfirmDelete(tag: tag));
      if (sure != true || !mounted) return;
      if (await _run(() => notifier.delete(tag.id)) && mounted) _toast(context.l10n.tagsDeleted(tag.name));
      return;
    }
    if (await _run(() => notifier.edit(tag.id, result.name ?? tag.name, result.color)) && mounted) _toast(context.l10n.tagsSaved);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final tags = ref.watch(tagsProvider);
    final notes = ref.watch(notesProvider).asData?.value.notes ?? const <NoteItem>[];
    final offline = ref.watch(offlineProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final all = tags.asData?.value ?? const <Tag>[];
    final q = normalizeTagName(_q.text);
    final shown = [for (final g in all) if (q.isEmpty || _fold(g.name).contains(_fold(q))) g];
    final canCreate = canEdit && q.isNotEmpty && !all.any((g) => g.name == q);

    final Widget body = tags.when(
      skipLoadingOnRefresh: false,
      loading: () => const NotesSkeleton(),
      error: (e, _) => StateBlock(
        art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
        title: context.l10n.tagsErrorTitle,
        text: e is TagException ? context.l10n.errMsg(e.message) : context.l10n.tagsErrorText,
        actions: [PillButton(label: context.l10n.tagsRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(tagsProvider))],
      ),
      data: (_) {
        if (all.isEmpty) {
          return StateBlock(
            art: ToneArt(icon: 'tag', tone: NoteTone.neutral),
            title: context.l10n.tagsEmptyTitle,
            text: context.l10n.tagsEmptyText,
          );
        }
        if (shown.isEmpty) {
          return StateBlock(
            art: const ToneArt(icon: 'search', tone: NoteTone.neutral),
            title: context.l10n.tagsNoMatchTitle,
            text: canEdit ? context.l10n.tagsNoMatchCreate : context.l10n.tagsNoMatchOther,
          );
        }
        return _cloud ? _CloudView(tags: shown) : _ListView(tags: shown, notes: notes, open: _open, canEdit: canEdit, onToggle: (id) => setState(() => _open = _open == id ? '' : id), onEdit: _edit);
      },
    );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: MinHeightPage(child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s4, AppTokens.s1),
            child: Row(children: [
              Semantics(
                button: true,
                label: context.l10n.tagsBack,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => context.canPop() ? context.pop() : context.go('/notes'),
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Text(context.l10n.tagsTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
            ]),
          ),
          if (offline) _Banner(icon: 'cloud_off', text: offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.tagsOffline), warn: true),
          if (tags.hasValue)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s2),
              child: Row(children: [
                Expanded(
                  child: Container(
                    constraints: const BoxConstraints(minHeight: AppTokens.touch),
                    padding: const EdgeInsets.only(left: AppTokens.s4, right: AppTokens.s3),
                    decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                    child: Row(children: [
                      AppIcon.sm('tag', color: t.ink3),
                      const SizedBox(width: AppTokens.s2),
                      Expanded(
                        child: TextField(
                          controller: _q,
                          autocorrect: false,
                          textInputAction: TextInputAction.done,
                          onSubmitted: (_) => canCreate ? _create(_q.text) : null,
                          style: ts(t.ink, AppTokens.tBody),
                          decoration: InputDecoration.collapsed(hintText: context.l10n.tagsSearchHint, hintStyle: ts(t.ink3, AppTokens.tBody)),
                        ),
                      ),
                    ]),
                  ),
                ),
                const SizedBox(width: AppTokens.s2),
                _Seg(cloud: _cloud, onChanged: (v) => setState(() => _cloud = v)),
              ]),
            ),
          if (canCreate && tags.hasValue)
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
              child: PillButton(label: context.l10n.tagsCreateTag(q), kind: BtnKind.tonal, leading: 'plus', onTap: () => _create(_q.text)),
            ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: AppTokens.s8),
              child: Column(children: [
                body,
                if (!canEdit && tags.hasValue) _Banner(icon: 'info', text: context.l10n.tagsViewOnlyNote),
              ]),
            ),
          ),
        ])),
      ),
    );
  }

  /// Bỏ dấu đơn giản cho ô tìm thẻ (giống `fold` của prototype); chi tiết tìm kiếm đầy đủ ở màn Tìm kiếm.
  static String _fold(String s) => s.toLowerCase().replaceAll('đ', 'd');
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

class _Seg extends StatelessWidget {
  const _Seg({required this.cloud, required this.onChanged});
  final bool cloud;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget btn(String icon, String label, bool on, VoidCallback tap) => Semantics(
          button: true,
          selected: on,
          label: label,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: tap,
            child: Container(
              width: AppTokens.touch,
              height: AppTokens.touch,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: on ? t.surface : Colors.transparent, shape: BoxShape.circle, boxShadow: on ? t.elev1 : null),
              child: AppIcon.sm(icon, color: on ? t.ink : t.ink2),
            ),
          ),
        );
    return Container(
      padding: const EdgeInsets.all(AppTokens.sHalf),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
      child: Row(children: [btn('list', context.l10n.tagsViewList, !cloud, () => onChanged(false)), btn('sparkle', context.l10n.tagsViewCloud, cloud, () => onChanged(true))]),
    );
  }
}

class _ListView extends StatelessWidget {
  const _ListView({required this.tags, required this.notes, required this.open, required this.canEdit, required this.onToggle, required this.onEdit});
  final List<Tag> tags;
  final List<NoteItem> notes;
  final String open;
  final bool canEdit;
  final ValueChanged<String> onToggle;
  final ValueChanged<Tag> onEdit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
      child: Column(children: [
        for (var i = 0; i < tags.length; i++) ...[
          if (i > 0) Divider(height: 1, color: t.line),
          _TagRow(
            tag: tags[i],
            color: palette[tags[i].colorIndex % palette.length],
            notes: [for (final n in notes) if (n.tagIds.contains(tags[i].id)) n],
            open: open == tags[i].id,
            canEdit: canEdit,
            onToggle: () => onToggle(tags[i].id),
            onEdit: () => onEdit(tags[i]),
          ),
        ],
      ]),
    );
  }
}

class _TagRow extends StatelessWidget {
  const _TagRow({required this.tag, required this.color, required this.notes, required this.open, required this.canEdit, required this.onToggle, required this.onEdit});
  final Tag tag;
  final Color color;
  final List<NoteItem> notes;
  final bool open, canEdit;
  final VoidCallback onToggle, onEdit;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final more = tag.count - notes.length;
    final palette = t.eventColors;
    return Column(children: [
      Row(children: [
        Expanded(
          child: Semantics(
            button: true,
            expanded: open,
            label: context.l10n.tagsCountLabel(tag.name, tag.count),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onToggle,
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 56),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s2, AppTokens.s2),
                  child: Row(children: [
                    Container(width: AppTokens.s4, height: AppTokens.s4, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                    const SizedBox(width: AppTokens.s3),
                    Expanded(child: Text('#${tag.name}', maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
                      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                      child: Text('${tag.count}', style: ts(t.ink2, AppTokens.tXs, w: FontWeight.w700)),
                    ),
                    const SizedBox(width: AppTokens.s2),
                    AnimatedRotation(turns: open ? .25 : 0, duration: context.motion.base, curve: AppMotion.standard, child: AppIcon.sm('chevron_r', color: t.ink3)),
                  ]),
                ),
              ),
            ),
          ),
        ),
        if (canEdit)
          Semantics(
            button: true,
            label: context.l10n.tagsEditLabel(tag.name),
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: onEdit,
              child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon.sm('edit', color: t.ink2))),
            ),
          )
        else
          const SizedBox(width: AppTokens.s2),
      ]),
      AnimatedSize(
        duration: context.motion.base,
        alignment: Alignment.topCenter,
        child: !open
            ? const SizedBox(width: double.infinity)
            : Padding(
                padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s2),
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  for (final n in notes.take(3))
                    ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: AppTokens.touch),
                      child: Row(children: [
                        Container(width: AppTokens.d4, height: AppTokens.d20, decoration: BoxDecoration(color: palette[n.colorIndex % palette.length], borderRadius: BorderRadius.circular(AppTokens.rGrab))),
                        const SizedBox(width: AppTokens.s3),
                        Expanded(child: Text(n.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tBody))),
                        const SizedBox(width: AppTokens.s2),
                        NoteTimeLabel(note: n, builder: (context, label) => Text(label, style: ts(t.ink3, AppTokens.tXs))),
                      ]),
                    ),
                  if (more > 0)
                    ConstrainedBox(constraints: const BoxConstraints(minHeight: AppTokens.touch), child: Align(alignment: Alignment.centerLeft, child: Text(context.l10n.tagsMore(more), style: ts(t.ink3, AppTokens.tXs)))),
                  Semantics(
                    button: true,
                    label: context.l10n.tagsFilterBy(tag.name),
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => context.go('/notes?filter=${Uri.encodeQueryComponent('t:${tag.id}')}'),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppTokens.touch),
                        child: Row(children: [
                          AppIcon.sm('filter', color: t.primary),
                          const SizedBox(width: AppTokens.s2),
                          Expanded(child: Text(context.l10n.tagsFilterBy(tag.name), style: ts(t.primary, AppTokens.tBody, w: FontWeight.w700))),
                        ]),
                      ),
                    ),
                  ),
                ]),
              ),
      ),
    ]);
  }
}

class _CloudView extends StatelessWidget {
  const _CloudView({required this.tags});
  final List<Tag> tags;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    final mx = tags.fold<int>(1, (m, g) => g.count > m ? g.count : m);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
      child: Column(children: [
        Wrap(spacing: 8, runSpacing: 8, alignment: WrapAlignment.center, children: [
          for (final g in tags)
            Semantics(
              button: true,
              label: context.l10n.tagsCountLabel(g.name, g.count),
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => context.go('/notes?filter=${Uri.encodeQueryComponent('t:${g.id}')}'),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: AppTokens.touch),
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppTokens.d14, vertical: AppTokens.s2),
                      decoration: BoxDecoration(color: palette[g.colorIndex % palette.length], borderRadius: BorderRadius.circular(AppTokens.rPill)),
                      child: Text('#${g.name} ${g.count}', style: ts(t.onColor, AppTokens.tSm * (.9 + .55 * g.count / mx), w: FontWeight.w700)),
                    ),
                  ),
                ),
              ),
            ),
        ]),
        const SizedBox(height: AppTokens.s4),
        Text(context.l10n.tagsCloudHint, textAlign: TextAlign.center, style: ts(t.ink3, AppTokens.tXs)),
      ]),
    );
  }
}

/// Sheet sửa thẻ: tên, màu, xem trước, Xóa / Lưu.
class _TagForm extends StatefulWidget {
  const _TagForm({required this.tag, required this.existing, required this.stillExists});
  final bool Function() stillExists;
  final Tag tag;
  final List<Tag> existing;

  @override
  State<_TagForm> createState() => _TagFormState();
}

class _TagFormState extends State<_TagForm> {
  late final _ctrl = TextEditingController(text: widget.tag.name);
  late int _color = widget.tag.colorIndex;
  bool _gone = false;

  void _save() {
    // Máy khác đã xóa thẻ đang sửa: giữ bảng và chữ đã gõ, báo rõ (Q289).
    if (!widget.stillExists()) {
      setState(() => _gone = true);
      return;
    }
    Navigator.of(context).pop((name: _ctrl.text, color: _color, delete: false, mergeInto: null));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  String? get _error => validateTagName(_ctrl.text, widget.existing, exceptId: widget.tag.id);

  /// Thẻ khác đang dùng đúng tên đã gõ: đề nghị gộp thay vì chỉ báo trùng.
  Tag? get _conflict {
    final n = normalizeTagName(_ctrl.text);
    if (n.isEmpty) return null;
    for (final g in widget.existing) {
      if (g.id != widget.tag.id && g.name == n) return g;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    final err = _error;
    final name = normalizeTagName(_ctrl.text);
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s3, AppTokens.s5, AppTokens.s4),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            const SheetGrabber(),
            const SizedBox(height: AppTokens.s3),
            Text(context.l10n.tagsEditTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800)),
            const SizedBox(height: AppTokens.s4),
            Text(context.l10n.tagsNameLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
            const SizedBox(height: AppTokens.s2),
            Container(
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
              alignment: Alignment.centerLeft,
              decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: err == null ? t.line : t.danger, width: 1.5)),
              child: TextField(controller: _ctrl, autocorrect: false, onChanged: (_) => setState(() {}), style: ts(t.ink, AppTokens.tBody), decoration: const InputDecoration.collapsed(hintText: '')),
            ),
            if (err != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(context.l10n.errMsg(err), style: ts(t.danger, AppTokens.tXs))),
            if (_gone) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(context.l10n.errItemDeletedElsewhere, style: ts(t.danger, AppTokens.tXs))),
            if (_conflict != null) ...[
              const SizedBox(height: AppTokens.s2),
              PillButton(
                label: context.l10n.tagsMergeInto(widget.tag.name, _conflict!.name),
                kind: BtnKind.tonal,
                leading: 'link',
                onTap: () => Navigator.of(context).pop((name: null, color: _color, delete: false, mergeInto: _conflict!.id)),
              ),
            ],
            const SizedBox(height: AppTokens.s4),
            Text(context.l10n.tagsColorLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
            const SizedBox(height: AppTokens.s2),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (var i = 0; i < palette.length; i++)
                Semantics(
                  button: true,
                  selected: i == _color,
                  label: context.l10n.tagsColorN(i + 1),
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
            const SizedBox(height: AppTokens.s4),
            Row(children: [
              Text(context.l10n.tagsPreview, style: ts(t.ink3, AppTokens.tXs)),
              const SizedBox(width: AppTokens.s3),
              Flexible(
                child: Container(
                  constraints: const BoxConstraints(minHeight: 36),
                  alignment: Alignment.center,
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.d14, vertical: AppTokens.s1h),
                  decoration: BoxDecoration(color: palette[_color], borderRadius: BorderRadius.circular(AppTokens.rPill)),
                  child: Text(name.isEmpty ? '…' : '#$name', maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.onColor, AppTokens.tSm, w: FontWeight.w700)),
                ),
              ),
            ]),
            const SizedBox(height: AppTokens.s5),
            Row(children: [
              Expanded(child: PillButton(label: context.l10n.tagsDeleteTag, kind: BtnKind.dangerSoft, onTap: () => Navigator.of(context).pop((name: null, color: _color, delete: true, mergeInto: null)))),
              const SizedBox(width: AppTokens.s2),
              Expanded(child: PillButton(label: context.l10n.tagsSave, onTap: err == null ? _save : null)),
            ]),
          ]),
        ),
      ),
    );
  }
}

class _ConfirmMerge extends StatelessWidget {
  const _ConfirmMerge({required this.from, required this.into});
  final Tag from, into;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Dialog(
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.s5),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.l10n.tagsMergeTitle(from.name, into.name), style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25)),
          const SizedBox(height: AppTokens.s2),
          Text(context.l10n.tagsMergeText(from.count, from.name, into.name), style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          const SizedBox(height: AppTokens.s5),
          PillButton(label: context.l10n.tagsMergeAction, onTap: () => Navigator.of(context).pop(true)),
          const SizedBox(height: AppTokens.s2),
          PillButton(label: context.l10n.tagsCancel, kind: BtnKind.text, onTap: () => Navigator.of(context).pop(false)),
        ]),
      ),
    );
  }
}

class _ConfirmDelete extends StatelessWidget {
  const _ConfirmDelete({required this.tag});
  final Tag tag;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Dialog(
      backgroundColor: t.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(AppTokens.rXl)),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTokens.s5),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(context.l10n.tagsDeleteTitle(tag.name), style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25)),
          const SizedBox(height: AppTokens.s2),
          Text(context.l10n.tagsDeleteText(tag.count), style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          const SizedBox(height: AppTokens.s5),
          PillButton(label: context.l10n.tagsDeleteTag, kind: BtnKind.danger, onTap: () => Navigator.of(context).pop(true)),
          const SizedBox(height: AppTokens.s2),
          PillButton(label: context.l10n.tagsCancel, kind: BtnKind.text, onTap: () => Navigator.of(context).pop(false)),
        ]),
      ),
    );
  }
}
