import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/providers/versions_providers.dart';
import '../../data/versions/version_history.dart';
import 'note_version_widgets.dart';
import 'note_versions_strings.dart';

/// SCR-VER-COMPARE (Gói WP-06, lát 2) — so sánh hai phiên bản bất kỳ (mặc định hai bản mới nhất): chọn "từ (cũ)" và "đến (mới)", xem hợp nhất theo dòng hoặc hai cột.
/// Chọn hai bản giống nhau → "Không có khác biệt". Mọi vai trò đều so sánh được.
class NoteVersionComparePage extends ConsumerStatefulWidget {
  const NoteVersionComparePage({super.key, required this.noteId, this.a, this.b});
  final String noteId;
  final String? a, b;

  @override
  ConsumerState<NoteVersionComparePage> createState() => _NoteVersionComparePageState();
}

class _NoteVersionComparePageState extends ConsumerState<NoteVersionComparePage> {
  String? _a, _b;
  bool _columns = false;

  void _back() => context.canPop() ? context.pop() : context.go('/notes/edit/${widget.noteId}/versions');

  Future<void> _pick(List<DocVersion> list, bool first) async {
    final tz = ref.read(viewerTzProvider), labels = ref.read(calendarLabelsProvider);
    final picked = await showEventSheet<String>(
      context,
      (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s4),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Semantics(header: true, child: Text(context.edVer.comparePick, style: ts(context.tokens.ink, AppTokens.tXl, w: FontWeight.w800))),
            const SizedBox(height: AppTokens.s2),
            Flexible(
              child: ListView(shrinkWrap: true, children: [
                for (final v in newestFirst(list))
                  Semantics(
                    button: true,
                    label: versionWhen(v.createdAt, tz, labels),
                    excludeSemantics: true, onTap: () => Navigator.of(context).pop(v.id),
                    child: GestureDetector(
                      key: Key('cmp-option-${v.id}'),
                      behavior: HitTestBehavior.opaque,
                      onTap: () => Navigator.of(context).pop(v.id),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(versionWhen(v.createdAt, tz, labels), style: ts(context.tokens.ink, AppTokens.tBody, w: FontWeight.w600)),
                            if (v.name != null) Text(v.name!, style: ts(context.tokens.ink2, AppTokens.tSm)),
                          ]),
                        ),
                      ),
                    ),
                  ),
              ]),
            ),
          ]),
        ),
      ),
    );
    if (picked != null && mounted) setState(() => first ? _a = picked : _b = picked);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final async = ref.watch(versionHistoryProvider(widget.noteId));
    final tz = ref.watch(viewerTzProvider);
    final labels = ref.watch(calendarLabelsProvider);
    final Widget body = async.when(
      skipLoadingOnRefresh: true,
      loading: () => const SingleChildScrollView(child: NotesSkeleton()),
      error: (_, _) => StateBlock(
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: context.edVer.loadError,
        text: context.edVer.loadErrorText,
        actions: [PillButton(label: context.edVer.retry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(versionHistoryProvider(widget.noteId)))],
      ),
      data: (list) {
        if (list.length < 2) return StateBlock(art: AppIcon('compare', size: AppTokens.s10, color: t.ink3), title: context.edVer.compareNeedTwo, text: '');
        final desc = newestFirst(list);
        final aId = _a ?? widget.a ?? desc[1].id, bId = _b ?? widget.b ?? desc[0].id;
        final va = list.where((v) => v.id == aId).firstOrNull ?? desc[1], vb = list.where((v) => v.id == bId).firstOrNull ?? desc[0];
        final diff = compareVersions(list, va.id, vb.id)!;
        Widget card(String key, String head, DocVersion v, bool first) => Expanded(
              child: Semantics(
                button: true,
                label: '$head: ${versionWhen(v.createdAt, tz, labels)}',
                excludeSemantics: true, onTap: () => _pick(list, first),
                child: GestureDetector(
                  key: Key(key),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _pick(list, first),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
                    padding: const EdgeInsets.all(AppTokens.s3),
                    decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line)),
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(head, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700)),
                      Text(versionWhen(v.createdAt, tz, labels), style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700)),
                      if (v.name != null) Text(v.name!, maxLines: 1, overflow: TextOverflow.ellipsis, style: ts(t.ink2, AppTokens.tXs)),
                    ]),
                  ),
                ),
              ),
            );
        final older = va.createdAt.isAfter(vb.createdAt) ? vb : va, newer = identical(older, va) ? vb : va;
        return ListView(
          padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s6),
          children: [
            IntrinsicHeight(child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              card('cmp-pick-a', context.edVer.compareFrom, older, true),
              const SizedBox(width: AppTokens.s2),
              card('cmp-pick-b', context.edVer.compareTo, newer, false),
            ])),
            const SizedBox(height: AppTokens.s3),
            if (diff.isEmpty)
              Container(
                key: const Key('cmp-same'),
                padding: const EdgeInsets.all(AppTokens.s5),
                child: Column(children: [
                  AppIcon('check', size: AppTokens.s10, color: t.success),
                  const SizedBox(height: AppTokens.s2),
                  Text(context.edVer.compareSame, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700)),
                  Text(context.edVer.compareSameText, style: ts(t.ink2, AppTokens.tSm)),
                ]),
              )
            else ...[
              Text(context.edVer.compareSummary(diff.added, diff.removed, diff.changed), key: const Key('cmp-summary'), style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
              const SizedBox(height: AppTokens.s2),
              Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
                _Mode(key: const Key('cmp-mode-unified'), label: context.edVer.compareModeUnified, on: !_columns, onTap: () => setState(() => _columns = false)),
                _Mode(key: const Key('cmp-mode-columns'), label: context.edVer.compareModeColumns, on: _columns, onTap: () => setState(() => _columns = true)),
              ]),
              const SizedBox(height: AppTokens.s3),
              Container(
                padding: const EdgeInsets.all(AppTokens.s3),
                decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
                child: _columns ? VersionColumnsView(key: const Key('cmp-columns'), diff: diff) : VersionDiffView(key: const Key('cmp-unified'), diff: diff, showSummary: false),
              ),
            ],
          ],
        );
      },
    );
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: context.edVer.compareTitle, backLabel: context.edVer.toHistory, onBack: _back),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

class _Mode extends StatelessWidget {
  const _Mode({super.key, required this.label, required this.on, required this.onTap});
  final String label;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Semantics(
      button: true,
      selected: on,
      label: label,
      excludeSemantics: true, onTap: onTap,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touch),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
          decoration: BoxDecoration(color: on ? t.primarySoft : t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill), border: on ? Border.all(color: t.primary) : null),
          child: Center(widthFactor: 1, child: Text(label, style: ts(on ? t.primary : t.ink2, AppTokens.tSm, w: FontWeight.w700))),
        ),
      ),
    );
  }
}
