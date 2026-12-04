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
import '../../data/repositories/versions_repository.dart';
import '../../data/versions/version_history.dart';
import 'note_version_widgets.dart';
import 'note_versions_strings.dart';

/// SCR-VER-RESTORE (Gói WP-06, lát 1) — xác nhận khôi phục: "Khôi phục = tạo một bản mới", lịch sử nguyên vẹn; cần mạng (D-48).
/// Trạng thái: xác nhận, đang khôi phục, đã khôi phục, đã là bản hiện tại, chỉ xem (khóa), ngoại tuyến (nút khóa), lỗi.
class NoteVersionRestorePage extends ConsumerStatefulWidget {
  const NoteVersionRestorePage({super.key, required this.noteId, required this.versionId});
  final String noteId, versionId;

  @override
  ConsumerState<NoteVersionRestorePage> createState() => _NoteVersionRestorePageState();
}

class _NoteVersionRestorePageState extends ConsumerState<NoteVersionRestorePage> {
  bool _busy = false;
  DocVersion? _done;
  DateTime? _previousCurrentAt;

  void _back() => context.canPop() ? context.pop() : context.go('/notes/edit/${widget.noteId}/versions');

  Future<void> _restore(DateTime currentAt) async {
    setState(() => _busy = true);
    try {
      final v = await ref.read(versionRestoreProvider)(widget.noteId, widget.versionId);
      if (mounted) {
        setState(() {
          _done = v;
          _previousCurrentAt = currentAt;
          _busy = false;
        });
      }
    } on VersionException catch (e) {
      if (!mounted) return;
      setState(() => _busy = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(e.error == VersionError.needsNetwork ? NoteVersionsStrings.needsNetwork : NoteVersionsStrings.failed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final async = ref.watch(versionHistoryProvider(widget.noteId));
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    final offline = ref.watch(offlineProvider);
    final tz = ref.watch(viewerTzProvider);
    final labels = ref.watch(calendarLabelsProvider);
    final done = _done;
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
        if (done != null) {
          final prev = versionWhen(_previousCurrentAt!, tz, labels);
          final src = list.where((x) => x.id == done.restoredFromId).firstOrNull;
          return _Layout(
            content: [
              Center(child: Container(key: const Key('rs-ok'), width: AppTokens.s10 * 2, height: AppTokens.s10 * 2, decoration: BoxDecoration(color: t.success, shape: BoxShape.circle), child: Center(child: AppIcon('check', size: AppTokens.s8, color: t.onColor)))),
              const SizedBox(height: AppTokens.s4),
              Text(NoteVersionsStrings.doneHeadline(src == null ? '' : versionWhen(src.createdAt, tz, labels)), textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tH, w: FontWeight.w800, h: 1.3)),
              const SizedBox(height: AppTokens.s2),
              Text(NoteVersionsStrings.doneText(prev), textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
            ],
            actions: [
              Expanded(child: PillButton(key: const Key('rs-note'), label: NoteVersionsStrings.toNote, kind: BtnKind.tonal, onTap: () => context.go('/notes/edit/${widget.noteId}'))),
              const SizedBox(width: AppTokens.s3),
              Expanded(child: PillButton(key: const Key('rs-history'), label: NoteVersionsStrings.seeHistory, onTap: () => context.go('/notes/edit/${widget.noteId}/versions'))),
            ],
          );
        }
        final src = list.where((x) => x.id == widget.versionId).firstOrNull;
        if (src == null) {
          return StateBlock(
            art: AppIcon('clock', size: AppTokens.s10, color: t.ink3),
            title: NoteVersionsStrings.notFoundTitle,
            text: NoteVersionsStrings.notFoundText,
            actions: [PillButton(label: NoteVersionsStrings.toHistory, kind: BtnKind.tonal, expand: false, onTap: _back)],
          );
        }
        final current = latestVersion(list)!;
        if (src.id == current.id || !canEdit) {
          return _Layout(
            content: [NoteBox(key: Key(src.id == current.id ? 'rs-current' : 'rs-forbidden'), icon: src.id == current.id ? 'info' : 'lock', text: src.id == current.id ? NoteVersionsStrings.alreadyCurrent : NoteVersionsStrings.forbidden)],
            actions: [Expanded(child: PillButton(key: const Key('rs-close'), label: NoteVersionsStrings.close, kind: BtnKind.tonal, onTap: _back))],
          );
        }
        Widget card(String key, String tag, String when, {required Color bg, required Color line}) => Container(
              key: Key(key),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
              decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: line)),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(tag, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800)),
                Text(when, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
              ]),
            );
        return _Layout(
          content: [
            const NoteBox(tone: NoteTone.ok, icon: 'shield', text: '${NoteVersionsStrings.restoreHeadline} ${NoteVersionsStrings.restoreSafe}'),
            const SizedBox(height: AppTokens.s4),
            card('rs-card-current', NoteVersionsStrings.cardCurrent, versionWhen(current.createdAt, tz, labels), bg: t.surface, line: t.line),
            const SizedBox(height: AppTokens.s2),
            card('rs-card-source', NoteVersionsStrings.cardSource, versionWhen(src.createdAt, tz, labels), bg: t.accentSoft, line: t.accent),
            const SizedBox(height: AppTokens.s2),
            card('rs-card-new', NoteVersionsStrings.cardNew, versionWhen(src.createdAt, tz, labels), bg: t.successSoft, line: t.success),
            if (offline) ...[const SizedBox(height: AppTokens.s4), const NoteBox(key: Key('rs-offline'), icon: 'cloud_off', text: NoteVersionsStrings.needsNetwork)],
          ],
          actions: [
            Expanded(child: PillButton(key: const Key('rs-cancel'), label: NoteVersionsStrings.cancel, kind: BtnKind.text, onTap: _busy ? null : _back)),
            const SizedBox(width: AppTokens.s3),
            Expanded(child: PillButton(key: const Key('rs-confirm'), label: _busy ? NoteVersionsStrings.busy : NoteVersionsStrings.confirm, leading: 'refresh', onTap: _busy || offline ? null : () => _restore(current.createdAt))),
          ],
        );
      },
    );
    return Scaffold(
      backgroundColor: t.bg,
      body: SafeArea(
        bottom: false,
        child: Column(children: [
          SubpageBar(title: done == null ? NoteVersionsStrings.restoreTitle : NoteVersionsStrings.doneTitle, backLabel: NoteVersionsStrings.back, onBack: _back),
          Expanded(child: body),
        ]),
      ),
    );
  }
}

class _Layout extends StatelessWidget {
  const _Layout({required this.content, required this.actions});
  final List<Widget> content, actions;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Column(children: [
      Expanded(child: ListView(padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s4, AppTokens.s4, AppTokens.s4), children: content)),
      Container(
        padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, AppTokens.s3),
        decoration: BoxDecoration(color: t.surface, border: Border(top: BorderSide(color: t.line))),
        child: Row(children: actions),
      ),
    ]);
  }
}
