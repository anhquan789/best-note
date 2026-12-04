import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_bar.dart';
import '../../data/providers/versions_providers.dart';
import '../../data/versions/version_history.dart';
import 'note_version_name_sheet.dart';
import 'note_version_widgets.dart';
import 'note_versions_strings.dart';

/// SCR-VER-VIEW (Gói WP-06, lát 1) — xem nội dung một phiên bản cũ (chỉ đọc) và so sánh với bản hiện tại (SCR-VER-COMPARE gộp vào đây).
/// Nút "Khôi phục bản này" chỉ có với người chỉnh sửa trở lên và khi không phải bản hiện tại.
/// Trạng thái: nội dung, so sánh, đang tải, lỗi, không tìm thấy phiên bản.
class NoteVersionViewPage extends ConsumerStatefulWidget {
  const NoteVersionViewPage({super.key, required this.noteId, required this.versionId});
  final String noteId, versionId;

  @override
  ConsumerState<NoteVersionViewPage> createState() => _NoteVersionViewPageState();
}

class _NoteVersionViewPageState extends ConsumerState<NoteVersionViewPage> {
  bool _diff = false;

  void _back() => context.canPop() ? context.pop() : context.go('/notes/edit/${widget.noteId}/versions');

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final async = ref.watch(versionHistoryProvider(widget.noteId));
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final tz = ref.watch(viewerTzProvider);
    final labels = ref.watch(calendarLabelsProvider);
    final Widget body = async.when(
      skipLoadingOnRefresh: true,
      loading: () => const SingleChildScrollView(child: NotesSkeleton()),
      error: (_, _) => StateBlock(
        art: AppIcon('alert', size: AppTokens.s10, color: t.danger),
        title: NoteVersionsStrings.loadError,
        text: NoteVersionsStrings.loadErrorText,
        actions: [PillButton(label: NoteVersionsStrings.retry, kind: BtnKind.tonal, expand: false, onTap: () => ref.invalidate(versionHistoryProvider(widget.noteId)))],
      ),
      data: (list) {
        final v = list.where((x) => x.id == widget.versionId).firstOrNull;
        if (v == null) {
          return StateBlock(
            art: AppIcon('clock', size: AppTokens.s10, color: t.ink3),
            title: NoteVersionsStrings.notFoundTitle,
            text: NoteVersionsStrings.notFoundText,
            actions: [PillButton(label: NoteVersionsStrings.toHistory, kind: BtnKind.tonal, expand: false, onTap: _back)],
          );
        }
        final current = latestVersion(list)!;
        final isCurrent = v.id == current.id;
        final diff = isCurrent ? null : compareVersions(list, v.id, current.id);
        return Column(children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s2, AppTokens.s4, AppTokens.s4),
              children: [
                NoteBox(icon: isCurrent ? 'info' : 'lock', text: isCurrent ? NoteVersionsStrings.currentBanner : NoteVersionsStrings.oldBanner),
                const SizedBox(height: AppTokens.s3),
                Row(children: [
                  Expanded(child: versionNameChip(context, v, key: const Key('vv-name')) ?? const SizedBox.shrink()),
                  if (canEdit || v.name != null)
                    PillButton(key: const Key('vv-name-edit'), label: !canEdit ? NoteVersionsStrings.nameTitleView : (v.name == null ? NoteVersionsStrings.nameAdd : NoteVersionsStrings.nameEdit), kind: BtnKind.outline, leading: 'star', small: true, height: AppTokens.touchMin, expand: false, onTap: () => showVersionNameSheet(context, noteId: widget.noteId, version: v)),
                ]),
                const SizedBox(height: AppTokens.s3),
                if (!isCurrent) ...[
                  Row(children: [
                    _Tab(key: const Key('vv-tab-content'), label: NoteVersionsStrings.tabContent, on: !_diff, onTap: () => setState(() => _diff = false)),
                    const SizedBox(width: AppTokens.s2),
                    _Tab(key: const Key('vv-tab-diff'), label: NoteVersionsStrings.tabDiff, on: _diff, onTap: () => setState(() => _diff = true)),
                  ]),
                  const SizedBox(height: AppTokens.s3),
                ],
                Container(
                  padding: const EdgeInsets.all(AppTokens.s4),
                  decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
                  child: _diff && diff != null ? VersionDiffView(diff: diff) : VersionDocView(doc: v.doc),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3),
            decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line))),
            child: isCurrent
                ? const SizedBox.shrink()
                : canEdit
                    ? PillButton(key: const Key('vv-restore'), label: NoteVersionsStrings.restore, leading: 'refresh', onTap: () => context.push('/notes/edit/${widget.noteId}/versions/${v.id}/restore'))
                    : Text(NoteVersionsStrings.viewerNote, key: const Key('vv-viewer-note'), style: ts(t.ink3, AppTokens.tSm, h: 1.45)),
          ),
        ]);
      },
    );
    final title = async.asData?.value.where((x) => x.id == widget.versionId).firstOrNull;
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: title == null ? NoteVersionsStrings.viewTitle : versionWhen(title.createdAt, tz, labels), backLabel: NoteVersionsStrings.toHistory, onBack: _back),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

class _Tab extends StatelessWidget {
  const _Tab({super.key, required this.label, required this.on, required this.onTap});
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
      excludeSemantics: true,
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
