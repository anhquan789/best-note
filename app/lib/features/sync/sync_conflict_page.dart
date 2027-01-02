import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/widgets/late_toast.dart';
import '../../l10n/l10n.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/models/note_document.dart';
import '../../data/providers/sync_providers.dart';
import '../../data/sync/conflict_resolver.dart';
import '../../data/sync/note_merge.dart';
import '../../data/errors/err_code.dart';
import '../../l10n/error_l10n.dart';

enum _Tab { mine, merge, theirs }

/// SCR-SYNC-CONFLICT — gộp thay đổi khi bạn và đồng đội cùng sửa một ghi chú. Gộp theo khối; mặc định giữ cả hai nên không mất chữ nào.
/// Lưu bản gộp: từ Người chỉnh sửa trở lên. TODO(chờ chủ dự án): gộp ở mức ký tự (cần bản gốc/CRDT) và xung đột cho việc/sự kiện.
class SyncConflictPage extends ConsumerStatefulWidget {
  const SyncConflictPage({super.key, required this.opId});
  final String opId;

  @override
  ConsumerState<SyncConflictPage> createState() => _SyncConflictPageState();
}

class _SyncConflictPageState extends ConsumerState<SyncConflictPage> {
  _Tab _tab = _Tab.merge;
  final _choices = <String, MergeChoice>{};
  MergeChoice _title = MergeChoice.both;
  bool _saving = false, _done = false, _failed = false;

  void _back() {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      context.go('/notes/sync');
    }
  }

  Future<void> _save(NoteConflict c) async {
    if (_saving || _done) return; // chạm đúp: lần chạm thứ hai có thể tới khi giao diện chưa kịp dựng lại
    final gone = LateToast(context);
    setState(() {
      _saving = true;
      _failed = false;
    });
    try {
      await ref.read(resolveConflictProvider)(widget.opId, {for (final e in _choices.entries) if (e.value != MergeChoice.both) e.key: e.value}, _title);
      if (mounted) setState(() => _done = true);
    } catch (_) {
      if (!mounted) return gone.show(gone.l10n.errMsg(ErrCode.actionFailed.msg));
      setState(() => _failed = true);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final conflict = ref.watch(noteConflictProvider(widget.opId));
    final canEdit = ref.watch(currentRoleProvider).canEdit;

    Widget bodyFor(NoteConflict? c) {
      if (_done) return _DoneView(onDone: _back);
      if (c == null) {
        return StateBlock(
          art: const ToneArt(icon: 'check', tone: NoteTone.ok),
          title: context.l10n.syncConflictDoneTitle,
          text: context.l10n.syncConflictDoneBody,
          actions: [PillButton(label: context.l10n.syncBack, kind: BtnKind.tonal, expand: false, onTap: _back)],
        );
      }
      return _MergeView(
        conflict: c,
        tab: _tab,
        choices: _choices,
        titleChoice: _title,
        failed: _failed,
        onTab: (v) => setState(() => _tab = v),
        onPick: (id, v) => setState(() => _choices[id] = v),
        onTitle: (v) => setState(() => _title = v),
      );
    }

    final loaded = conflict.asData?.value;
    final showBar = !_done && loaded != null;
    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s3, AppTokens.s1),
            child: Row(children: [
              Semantics(
                button: true,
                label: context.l10n.syncBack,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _back,
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Text(context.l10n.syncMergeTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
              if (!_done && loaded != null) _Pill(icon: 'repeat', label: context.l10n.syncConflictLabel, bg: t.warnSoft, fg: t.warn),
            ]),
          ),
          Expanded(
            child: conflict.when(
              skipLoadingOnRefresh: false,
              loading: () => const KeyedSubtree(key: ValueKey('cf-loading'), child: NotesSkeleton()),
              error: (_, _) => StateBlock(
                art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
                title: context.l10n.syncConflictLoadFail,
                text: context.l10n.syncYourChangesSafe,
                actions: [PillButton(label: context.l10n.syncRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(noteConflictProvider(widget.opId)))],
              ),
              data: (c) => SingleChildScrollView(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: bodyFor(c)))),
            ),
          ),
          if (showBar)
            BottomBar(
              child: Row(children: [
                Expanded(child: PillButton(label: context.l10n.syncLater, kind: BtnKind.outline, onTap: _back)),
                const SizedBox(width: AppTokens.s3),
                Expanded(child: PillButton(label: context.l10n.syncSaveMerge, leading: 'check', onTap: canEdit && !_saving ? () => _save(loaded) : null)),
              ]),
            ),
        ]),
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label, required this.bg, required this.fg});
  final String icon, label;
  final Color bg, fg;
  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rPill)),
        child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm(icon, color: fg), const SizedBox(width: AppTokens.s1), Text(label, style: ts(fg, AppTokens.tXs, w: FontWeight.w700, h: 1.3))]),
      );
}

class _DoneView extends StatelessWidget {
  const _DoneView({required this.onDone});
  final VoidCallback onDone;
  @override
  Widget build(BuildContext context) => StateBlock(
        art: const ToneArt(icon: 'check', tone: NoteTone.ok),
        title: context.l10n.syncMergedTitle,
        text: context.l10n.syncMergedBody,
        actions: [PillButton(label: 'Xong', expand: false, onTap: onDone)],
      );
}

/// (đã giữ, tổng) số chỉnh sửa của hai bên: mỗi chỗ trùng có 2 chỉnh sửa (giữ cả hai thì giữ 2, chọn một bên thì giữ 1), khối một bên có là 1.
(int, int) _counts(MergeResult r, Map<String, MergeChoice> choices, MergeChoice title) {
  var kept = r.autoMerged, total = r.autoMerged;
  for (final s in r.segments.whereType<ConflictBlock>()) {
    total += 2;
    kept += (choices[s.blockId] ?? MergeChoice.both) == MergeChoice.both ? 2 : 1;
  }
  if (r.titleConflict) {
    total += 2;
    kept += title == MergeChoice.both ? 2 : 1;
  }
  return (kept, total);
}

class _MergeView extends StatelessWidget {
  const _MergeView({required this.conflict, required this.tab, required this.choices, required this.titleChoice, required this.failed, required this.onTab, required this.onPick, required this.onTitle});
  final NoteConflict conflict;
  final _Tab tab;
  final Map<String, MergeChoice> choices;
  final MergeChoice titleChoice;
  final bool failed;
  final ValueChanged<_Tab> onTab;
  final void Function(String id, MergeChoice v) onPick;
  final ValueChanged<MergeChoice> onTitle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final r = conflict.merge;
    final (kept, total) = _counts(r, choices, titleChoice);
    final all = kept == total;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, 0),
        child: NoteBox(
          tone: NoteTone.info,
          icon: 'info',
          text: context.l10n.syncConflictIntro(r.theirsDoc.title.isEmpty ? r.mineDoc.title : r.theirsDoc.title, r.conflictCount),
        ),
      ),
      if (failed) Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, 0), child: NoteBox(tone: NoteTone.danger, icon: 'alert', text: context.l10n.syncMergeSaveFail)),
      Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, 0),
        child: Wrap(spacing: 8, runSpacing: 8, children: [
          _Pill(icon: 'user', label: context.l10n.syncPillMine, bg: t.primarySoft, fg: t.primary),
          _Pill(icon: 'user', label: context.l10n.syncPillTheirs, bg: _theirsBg(t), fg: t.ink),
          _Pill(icon: 'check', label: context.l10n.syncPillAuto, bg: t.successSoft, fg: t.success),
        ]),
      ),
      Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, 0), child: _Tabs(tab: tab, onTab: onTab)),
      Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, 0),
        child: switch (tab) {
          _Tab.mine => _DocPanel(title: context.l10n.syncPanelMineTitle, subtitle: context.l10n.syncPanelMineSub, doc: r.mineDoc, tone: _Who.mine),
          _Tab.theirs => _DocPanel(title: context.l10n.syncPanelTheirsTitle, subtitle: context.l10n.syncPanelTheirsSub, doc: r.theirsDoc, tone: _Who.theirs),
          _Tab.merge => _MergePanel(result: r, choices: choices, titleChoice: titleChoice, onPick: onPick, onTitle: onTitle),
        },
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s3, AppTokens.s5, 0),
        child: Semantics(
          liveRegion: true,
          child: Text.rich(
            TextSpan(children: [
              TextSpan(text: '$kept/$total ', style: ts(all ? t.success : t.warn, AppTokens.tBody, w: FontWeight.w800)),
              TextSpan(text: all ? context.l10n.syncKeptAll : context.l10n.syncKeptSome, style: ts(all ? t.success : t.warn, AppTokens.tSm, w: FontWeight.w600)),
            ]),
          ),
        ),
      ),
      Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s2, AppTokens.s5, AppTokens.s6), child: Text(context.l10n.syncReviewHint, style: ts(t.ink3, AppTokens.tXs))),
    ]);
  }
}

Color _theirsBg(AppTokens t) {
  final palette = t.eventColors;
  return palette[4 % palette.length].withValues(alpha: .18);
}

class _Tabs extends StatelessWidget {
  const _Tabs({required this.tab, required this.onTab});
  final _Tab tab;
  final ValueChanged<_Tab> onTab;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget one(_Tab v, String label) {
      final on = v == tab;
      return Expanded(
        child: GestureDetector(
          key: ValueKey('cf-tab-${v.name}'),
          behavior: HitTestBehavior.opaque,
          onTap: () => onTab(v),
          child: Container(
            constraints: const BoxConstraints(minHeight: 44),
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: AppTokens.s1),
            decoration: BoxDecoration(color: on ? t.surface : Colors.transparent, borderRadius: BorderRadius.circular(AppTokens.rMd), boxShadow: on ? t.elev1 : null),
            child: Text(label, textAlign: TextAlign.center, style: ts(on ? t.ink : t.ink2, AppTokens.tSm, w: on ? FontWeight.w700 : FontWeight.w600)),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(AppTokens.s1),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
      child: Row(children: [one(_Tab.mine, context.l10n.syncPillMine), one(_Tab.merge, context.l10n.syncTabMerge), one(_Tab.theirs, context.l10n.syncPillTheirs)]),
    );
  }
}

enum _Who { mine, theirs }

Widget _panelFrame(AppTokens t, {required String title, required String subtitle, required Widget icon, required List<Widget> body, bool final_ = false}) => Container(
      padding: const EdgeInsets.all(AppTokens.s4),
      decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: final_ ? t.success : t.line, width: final_ ? 1.5 : 1)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [
          icon,
          const SizedBox(width: AppTokens.s3),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700)), Text(subtitle, style: ts(t.ink3, AppTokens.tXs))])),
        ]),
        const SizedBox(height: AppTokens.s3),
        ...body,
      ]),
    );

Widget _dot(AppTokens t, Color bg, String letter) => Container(width: AppTokens.d28, height: AppTokens.d28, alignment: Alignment.center, decoration: BoxDecoration(color: bg, shape: BoxShape.circle), child: Text(letter, style: ts(t.onColor, AppTokens.tXs, w: FontWeight.w800, h: 1)));

class _DocPanel extends StatelessWidget {
  const _DocPanel({required this.title, required this.subtitle, required this.doc, required this.tone});
  final String title, subtitle;
  final NoteDocument doc;
  final _Who tone;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    return _panelFrame(
      t,
      title: title,
      subtitle: subtitle,
      icon: _dot(t, tone == _Who.mine ? t.primary : palette[4 % palette.length], tone == _Who.mine ? context.l10n.syncMineInitial : context.l10n.syncTheirsInitial),
      body: [
        Text(doc.title, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800, h: 1.3)),
        const SizedBox(height: AppTokens.s2),
        for (final b in doc.blocks) _Line(text: b.plainText, kind: b.kind, done: b.done),
      ],
    );
  }
}

class _Line extends StatelessWidget {
  const _Line({required this.text, this.kind = DocBlockKind.paragraph, this.done = false});
  final String text;
  final DocBlockKind kind;
  final bool done;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final style = kind == DocBlockKind.heading ? ts(t.ink, AppTokens.tBody, w: FontWeight.w800) : ts(done ? t.ink3 : t.ink, AppTokens.tLead, h: 1.5).copyWith(decoration: done ? TextDecoration.lineThrough : null);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.s1),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        if (kind == DocBlockKind.task) ...[AppIcon.sm('checklist', color: done ? t.success : t.ink3), const SizedBox(width: AppTokens.s2)],
        Expanded(child: Text(text, style: style)),
      ]),
    );
  }
}

class _MergePanel extends StatelessWidget {
  const _MergePanel({required this.result, required this.choices, required this.titleChoice, required this.onPick, required this.onTitle});
  final MergeResult result;
  final Map<String, MergeChoice> choices;
  final MergeChoice titleChoice;
  final void Function(String id, MergeChoice v) onPick;
  final ValueChanged<MergeChoice> onTitle;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final palette = t.eventColors;
    final mineBg = t.primarySoft, theirsBg = palette[4 % palette.length].withValues(alpha: .18);

    Widget conflictBox({required String key, required List<Widget> lines, required MergeChoice value, required ValueChanged<MergeChoice> onChange}) => Container(
          margin: const EdgeInsets.symmetric(vertical: AppTokens.s1h),
          padding: const EdgeInsets.all(AppTokens.s3),
          decoration: BoxDecoration(color: t.warnSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [AppIcon.sm('repeat', color: t.warn), const SizedBox(width: AppTokens.s1), Text(context.l10n.syncOverlapChip, style: ts(t.warn, AppTokens.tXs, w: FontWeight.w700))]),
            const SizedBox(height: AppTokens.s1),
            ...lines,
            const SizedBox(height: AppTokens.s2),
            _Pick(idKey: key, value: value, onChange: onChange),
          ]),
        );

    Widget tinted(Color bg, Widget child) => Container(width: double.infinity, margin: const EdgeInsets.symmetric(vertical: AppTokens.sHalf), padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.s1), decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rSm)), child: child);

    final mineTitle = result.mineDoc.title, theirsTitle = result.theirsDoc.title;
    final titleLines = switch (titleChoice) {
      MergeChoice.mine => [tinted(mineBg, _Line(text: mineTitle))],
      MergeChoice.theirs => [tinted(theirsBg, _Line(text: theirsTitle))],
      MergeChoice.both => [tinted(mineBg, _Line(text: mineTitle)), tinted(theirsBg, _Line(text: theirsTitle))],
    };

    return _panelFrame(
      t,
      final_: true,
      title: context.l10n.syncMergePanelTitle,
      subtitle: context.l10n.syncMergePanelSub,
      icon: Container(width: AppTokens.d28, height: AppTokens.d28, decoration: BoxDecoration(color: t.successSoft, shape: BoxShape.circle), child: Center(child: AppIcon.sm('repeat', color: t.success))),
      body: [
        if (result.titleConflict)
          conflictBox(key: 'title', lines: titleLines, value: titleChoice, onChange: onTitle)
        else
          Text(result.theirsDoc.title, style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800, h: 1.3)),
        const SizedBox(height: AppTokens.s1),
        for (final s in result.segments)
          switch (s) {
            AutoBlock(:final block, :final fromOneSide) => fromOneSide
                ? tinted(t.successSoft, Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: _Line(text: block.plainText, kind: block.kind, done: block.done)), const SizedBox(width: AppTokens.s2), _Pill(icon: 'check', label: context.l10n.syncPillAuto, bg: t.surface, fg: t.success)]))
                : _Line(text: block.plainText, kind: block.kind, done: block.done),
            ConflictBlock(:final blockId, :final mine, :final theirs) => conflictBox(
                key: blockId,
                value: choices[blockId] ?? MergeChoice.both,
                onChange: (v) => onPick(blockId, v),
                lines: switch (choices[blockId] ?? MergeChoice.both) {
                  MergeChoice.mine => [tinted(mineBg, _Line(text: mine.text, kind: mine.kind, done: mine.done))],
                  MergeChoice.theirs => [tinted(theirsBg, _Line(text: theirs.text, kind: theirs.kind, done: theirs.done))],
                  MergeChoice.both when mine.text == theirs.text => [tinted(mineBg, _Line(text: mine.text, kind: mine.kind, done: mine.done || theirs.done))],
                  MergeChoice.both => [tinted(mineBg, _Line(text: mine.text, kind: mine.kind, done: mine.done)), tinted(theirsBg, _Line(text: theirs.text, kind: theirs.kind, done: theirs.done))],
                },
              ),
          },
      ],
    );
  }
}

class _Pick extends StatelessWidget {
  const _Pick({required this.idKey, required this.value, required this.onChange});
  final String idKey;
  final MergeChoice value;
  final ValueChanged<MergeChoice> onChange;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget one(MergeChoice v, String label) {
      final on = v == value;
      return Expanded(
        child: Semantics(
          button: true,
          selected: on,
          label: label,
          child: GestureDetector(
            key: ValueKey('cf-pick-$idKey-${v.name}'),
            behavior: HitTestBehavior.opaque,
            onTap: () => onChange(v),
            child: Container(
              constraints: const BoxConstraints(minHeight: 44),
              alignment: Alignment.center,
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s1),
              decoration: BoxDecoration(color: on ? t.primary : t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: on ? t.primary : t.line)),
              child: Text(label, textAlign: TextAlign.center, style: ts(on ? t.primaryInk : t.ink, AppTokens.tCaption, w: FontWeight.w700, h: 1.2)),
            ),
          ),
        ),
      );
    }

    return Row(children: [one(MergeChoice.both, context.l10n.syncKeepBoth), const SizedBox(width: AppTokens.s1h), one(MergeChoice.mine, context.l10n.syncPillMine), const SizedBox(width: AppTokens.s1h), one(MergeChoice.theirs, context.l10n.syncPillTheirs)]);
  }
}
