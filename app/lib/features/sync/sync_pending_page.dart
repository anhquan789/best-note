import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/skeleton.dart';
import '../../core/widgets/state_block.dart';
import '../../data/db/outbox_op.dart';
import '../../data/providers/sync_providers.dart';
import '../../data/sync/sync_coordinator.dart';
import '../../core/widgets/sync_text.dart';
import 'sync_widgets.dart';

/// SCR-SYNC-PENDING — chi tiết hàng đợi chưa đồng bộ: số thay đổi, mạng, từng thay đổi (kèm số lần đã thử), gửi ngay.
/// Trạng thái: chờ gửi, đang gửi, ngoại tuyến, lỗi, trống (+ đang tải / không đọc được).
/// Bỏ khỏi prototype: công tắc "mô phỏng ngoại tuyến", nút "tắt hẳn app", banner bộ nhớ đầy (chưa đo dung lượng), cam kết "7 ngày ngoại tuyến" (chưa có chính sách giữ).
class SyncPendingPage extends ConsumerWidget {
  const SyncPendingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final status = ref.watch(syncStatusProvider);
    final queue = ref.watch(syncQueueProvider).asData?.value ?? const <OutboxOp>[];

    Widget content(SyncStatus s) {
      // Đồng bộ chưa chạy được thì không khẳng định gì về việc đã gửi (#626).
      final blocked = ref.watch(syncBlockProvider) != SyncBlock.none;
      final h = blocked && s.pending == 0 ? SyncHeadline(context.l10n.syncHeadDisabled, context.l10n.syncHeadDisabledText) : pendingHeadline(context.l10n, s);
      final off = s.mode == SyncMode.offline;
      final empty = s.pending == 0 && queue.isEmpty;
      if (empty) {
        return Column(children: [
          StateBlock(
            art: blocked ? const ToneArt(icon: 'cloud_off', tone: NoteTone.warn) : const ToneArt(icon: 'check', tone: NoteTone.ok),
            title: blocked ? h.title : context.l10n.syncPendingAllSentTitle,
            text: h.text,
            actions: [PillButton(label: context.l10n.syncBackToCenter, kind: BtnKind.tonal, expand: false, onTap: () => _back(context))],
          ),
          const _Foot(),
        ]);
      }
      final action = switch (s.mode) {
        SyncMode.offline => PillButton(label: context.l10n.syncWaitNetwork, kind: BtnKind.outline, leading: 'cloud_off'),
        SyncMode.syncing => PillButton(label: context.l10n.syncSending, kind: BtnKind.outline),
        SyncMode.error => PillButton(label: context.l10n.syncRetry, leading: 'refresh', onTap: ref.read(syncNowActionProvider)),
        SyncMode.disabled => PillButton(label: context.l10n.syncHeadDisabled, kind: BtnKind.outline, leading: 'cloud_off'),
        _ => PillButton(label: context.l10n.syncSyncNow, leading: 'refresh', onTap: ref.read(syncNowActionProvider)),
      };
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Container(
          margin: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, 0),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Semantics(
            liveRegion: true,
            container: true,
            child: Column(children: [
              Row(children: [
                Container(
                  key: const ValueKey('sp-count'),
                  constraints: const BoxConstraints(minWidth: 56),
                  alignment: Alignment.center,
                  child: Text('${s.pending}', style: ts(s.pending == 0 ? t.success : t.warn, AppTokens.tStat, w: FontWeight.w800, h: 1)),
                ),
                const SizedBox(width: AppTokens.s3),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(h.title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3)),
                    Text(h.text, style: ts(t.ink3, AppTokens.tSm)),
                  ]),
                ),
              ]),
              if (s.mode == SyncMode.syncing) ...[
                const SizedBox(height: AppTokens.s3),
                ClipRRect(borderRadius: BorderRadius.circular(AppTokens.rPill), child: LinearProgressIndicator(minHeight: 8, color: t.info, backgroundColor: t.surface3)),
              ],
            ]),
          ),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s3, AppTokens.s4, 0),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
          decoration: BoxDecoration(color: off ? t.warnSoft : t.successSoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
          child: Row(children: [
            AppIcon(off ? 'cloud_off' : 'cloud', color: off ? t.warn : t.success),
            const SizedBox(width: AppTokens.s3),
            Expanded(child: Text(off ? context.l10n.syncPendingOfflineBanner : context.l10n.syncPendingOnlineBanner, style: ts(off ? t.warn : t.success, AppTokens.tSm, w: FontWeight.w700))),
          ]),
        ),
        SyncSectionHeader(context.l10n.syncQueueTitle),
        SyncGroup(children: [
          for (final op in queue) SyncQueueRow(op: op, mode: s.mode, subtitleSuffixAttempts: true),
        ]),
        if (queue.length >= syncQueueShown && s.pending > queue.length)
          Padding(key: const Key('sync-queue-more'), padding: const EdgeInsets.all(AppTokens.s4), child: Text(context.l10n.syncQueueMore(s.pending - queue.length), style: ts(t.ink3, AppTokens.tSm))),
        Padding(padding: const EdgeInsets.all(AppTokens.s4), child: action),
        const _Foot(),
      ]);
    }

    final Widget body = status.when(
      skipLoadingOnRefresh: false,
      loading: () => const KeyedSubtree(key: ValueKey('sp-loading'), child: NotesSkeleton()),
      error: (_, _) => StateBlock(
        art: const ToneArt(icon: 'alert', tone: NoteTone.danger),
        title: context.l10n.syncQueueLoadFail,
        text: context.l10n.syncQueueLoadFailBody,
        actions: [PillButton(label: context.l10n.syncRetry, kind: BtnKind.tonal, leading: 'refresh', expand: false, onTap: () => ref.invalidate(syncStatusProvider))],
      ),
      data: content,
    );

    return ColoredBox(
      color: t.bg,
      child: SafeArea(
        bottom: false,
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(AppTokens.s1, AppTokens.s1, AppTokens.s2, AppTokens.s1),
            child: Row(children: [
              Semantics(
                button: true,
                label: context.l10n.syncBack,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _back(context),
                  child: SizedBox(width: AppTokens.touch, height: AppTokens.touch, child: Center(child: AppIcon('arrow_left', color: t.ink))),
                ),
              ),
              Expanded(child: Text(context.l10n.syncPendingTitle, style: ts(t.ink, AppTokens.tH, w: FontWeight.w700))),
            ]),
          ),
          Expanded(child: SingleChildScrollView(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 640), child: body)))),
        ]),
      ),
    );
  }
}

void _back(BuildContext context) {
  final nav = Navigator.of(context);
  if (nav.canPop()) {
    nav.pop();
  } else {
    context.go('/notes/sync');
  }
}

class _Foot extends StatelessWidget {
  const _Foot();
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s1, AppTokens.s5, AppTokens.s8),
        child: Text(context.l10n.syncPendingKeptNote, style: ts(context.tokens.ink3, AppTokens.tXs)),
      );
}
