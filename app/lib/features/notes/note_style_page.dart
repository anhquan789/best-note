import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/utils/note_style.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/models/note.dart';
import '../../data/providers/notes_providers.dart';
import '../../data/repositories/note_actions_repository.dart';
import '../../l10n/l10n.dart';
import 'notes_l10n.dart';

/// SCR-NOTE-STYLE (Gói WP-04, lát 2) — chọn màu (8 màu theo token) và biểu tượng (12) cho một ghi chú, xem trước ngay; "Đặt lại" về giá trị đang lưu,
/// "Áp dụng" lưu (tăng revision, xếp outbox). Người xem/bình luận mở được nhưng không đổi được.
/// Trạng thái: default, đang tải, lỗi, không tìm thấy ghi chú.
class NoteStylePage extends ConsumerStatefulWidget {
  const NoteStylePage({super.key, required this.noteId});
  final String noteId;

  @override
  ConsumerState<NoteStylePage> createState() => _NoteStylePageState();
}

class _NoteStylePageState extends ConsumerState<NoteStylePage> {
  int? _color;
  String? _icon;
  bool _saving = false;

  NoteStyle _initial(NoteItem n) => normalizeNoteStyle(n.colorIndex, n.icon);

  Future<void> _apply(NoteItem n) async {
    final l10n = context.l10n;
    final s = normalizeNoteStyle(_color ?? n.colorIndex, _icon ?? n.icon);
    if (s == _initial(n) && n.icon.isNotEmpty) return _close();
    setState(() => _saving = true);
    final messenger = ScaffoldMessenger.of(context);
    final container = ProviderScope.containerOf(context, listen: false);
    try {
      await ref.read(noteActionsRepositoryProvider).setStyle(n.id, colorIndex: s.colorIndex, icon: s.icon);
      container.invalidate(notesProvider);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(l10n.noteStyleApplied)));
      if (mounted) _close();
    } on NoteActionException {
      messenger.showSnackBar(SnackBar(content: Text(l10n.noteStyleFailed)));
      if (mounted) setState(() => _saving = false);
    } catch (_) {
      messenger.showSnackBar(SnackBar(content: Text(l10n.noteStyleFailed)));
      if (mounted) setState(() => _saving = false);
    }
  }

  void _close() => context.canPop() ? context.pop() : context.go('/notes');

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final notes = ref.watch(notesProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final Widget body = notes.when(
      skipLoadingOnRefresh: true,
      loading: () => const SingleChildScrollView(child: NotesSkeleton()),
      error: (_, _) => StateBlock(
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: context.l10n.noteStyleLoadError,
        text: '',
        actions: [PillButton(label: context.l10n.noteStyleRetry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(notesProvider))],
      ),
      data: (snap) {
        final n = snap.notes.where((x) => x.id == widget.noteId).firstOrNull;
        if (n == null) {
          return StateBlock(
            art: AppIcon('note', size: AppTokens.s10, color: t.ink3),
            title: context.l10n.noteStyleNotFoundTitle,
            text: context.l10n.noteStyleNotFoundText,
            actions: [PillButton(label: context.l10n.noteStyleBack, kind: BtnKind.tonal, expand: false, onTap: _close)],
          );
        }
        return _Body(
          note: n,
          color: _color ?? _initial(n).colorIndex,
          icon: _icon ?? _initial(n).icon,
          canEdit: canEdit,
          saving: _saving,
          onColor: (i) => setState(() => _color = i),
          onIcon: (s) => setState(() => _icon = s),
          onReset: () => setState(() {
            _color = null;
            _icon = null;
          }),
          onApply: () => _apply(n),
        );
      },
    );
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: context.l10n.noteStyleTitle, backLabel: context.l10n.noteStyleBack, onBack: _close),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({required this.note, required this.color, required this.icon, required this.canEdit, required this.saving, required this.onColor, required this.onIcon, required this.onReset, required this.onApply});
  final NoteItem note;
  final int color;
  final String icon;
  final bool canEdit, saving;
  final ValueChanged<int> onColor;
  final ValueChanged<String> onIcon;
  final VoidCallback onReset, onApply;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s6),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (!canEdit) ...[NoteBox(icon: 'lock', text: context.l10n.noteStyleNoPermission), const SizedBox(height: AppTokens.s4)],
        Container(
          key: const Key('st-preview'),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rXl), border: Border.all(color: t.line), boxShadow: t.elev1),
          child: Row(children: [
            Container(
              key: const Key('st-preview-icon'),
              width: AppTokens.touchLg,
              height: AppTokens.touchLg,
              decoration: BoxDecoration(color: palette[color % palette.length], borderRadius: BorderRadius.circular(AppTokens.rLg)),
              child: Center(child: AppIcon(icon, color: t.onColor)),
            ),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(note.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700)),
                if (note.preview.isNotEmpty) Text(note.preview, maxLines: 2, overflow: TextOverflow.ellipsis, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
              ]),
            ),
          ]),
        ),
        const SizedBox(height: AppTokens.s5),
        Text(context.l10n.noteStyleColorSection, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s2),
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
          for (var i = 0; i < noteColorCount; i++)
            Semantics(
              button: true,
              selected: i == color,
              enabled: canEdit,
              label: context.l10n.styleColorLabel(i),
              excludeSemantics: true, onTap: canEdit ? () => onColor(i) : null,
              child: GestureDetector(
                key: Key('st-c-$i'),
                behavior: HitTestBehavior.opaque,
                onTap: canEdit ? () => onColor(i) : null,
                child: Container(
                  width: AppTokens.touchLg,
                  height: AppTokens.touchLg,
                  decoration: BoxDecoration(
                    color: palette[i % palette.length],
                    borderRadius: BorderRadius.circular(AppTokens.rMd),
                    border: i == color ? Border.all(color: t.ink, width: AppTokens.sHalf) : null,
                  ),
                  child: i == color ? Center(child: AppIcon('check', color: t.onColor)) : null,
                ),
              ),
            ),
        ]),
        const SizedBox(height: AppTokens.s5),
        Text(context.l10n.noteStyleIconSection, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
        const SizedBox(height: AppTokens.s2),
        Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
          for (final name in noteIcons)
            Semantics(
              button: true,
              selected: name == icon,
              enabled: canEdit,
              label: context.l10n.styleIconLabel(name),
              excludeSemantics: true, onTap: canEdit ? () => onIcon(name) : null,
              child: GestureDetector(
                key: Key('st-i-$name'),
                behavior: HitTestBehavior.opaque,
                onTap: canEdit ? () => onIcon(name) : null,
                child: Container(
                  width: AppTokens.touchLg,
                  height: AppTokens.touchLg,
                  decoration: BoxDecoration(
                    color: name == icon ? t.primarySoft : t.surface2,
                    borderRadius: BorderRadius.circular(AppTokens.rMd),
                    border: name == icon ? Border.all(color: t.primary, width: AppTokens.sHalf) : null,
                  ),
                  child: Center(child: AppIcon(name, color: name == icon ? t.primary : t.ink2)),
                ),
              ),
            ),
        ]),
        const SizedBox(height: AppTokens.s5),
        Text(context.l10n.noteStyleHint, style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
        const SizedBox(height: AppTokens.s4),
        Row(children: [
          Expanded(child: PillButton(key: const Key('st-reset'), label: context.l10n.noteStyleReset, kind: BtnKind.tonal, onTap: canEdit && !saving ? onReset : null)),
          const SizedBox(width: AppTokens.s3),
          Expanded(child: PillButton(key: const Key('st-apply'), label: context.l10n.noteStyleApply, onTap: canEdit && !saving ? onApply : null)),
        ]),
      ]),
    );
  }
}
