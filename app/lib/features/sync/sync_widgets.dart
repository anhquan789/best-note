import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/db/outbox_op.dart';
import '../../data/sync/sync_coordinator.dart';
import '../../core/widgets/sync_text.dart';

/// Các thành phần dùng chung của nhóm màn SYNC-* (dòng, nhóm, tiêu đề mục, chip đếm, dòng thao tác chờ).
(Color, Color) syncToneColors(AppTokens t, NoteTone tone) => switch (tone) {
  NoteTone.neutral => (t.surface2, t.ink2),
  NoteTone.info => (t.infoSoft, t.info),
  NoteTone.warn => (t.warnSoft, t.warn),
  NoteTone.danger => (t.dangerSoft, t.danger),
  NoteTone.ok => (t.successSoft, t.success),
};

class SyncSectionHeader extends StatelessWidget {
  const SyncSectionHeader(this.text, {super.key});
  final String text;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppTokens.s5, AppTokens.s5, AppTokens.s5, AppTokens.s2),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          text.toUpperCase(),
          style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w700, ls: .72),
        ),
      ),
    );
  }
}

class SyncGroup extends StatelessWidget {
  const SyncGroup({super.key, required this.children});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: AppTokens.s4),
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(AppTokens.rLg),
        border: Border.all(color: t.line),
      ),
      child: Column(
        children: [
          for (var i = 0; i < children.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            children[i],
          ],
        ],
      ),
    );
  }
}

class SyncRow extends StatelessWidget {
  const SyncRow({
    super.key,
    this.rowKey,
    required this.icon,
    required this.tone,
    required this.title,
    required this.subtitle,
    required this.trailing,
    this.onTap,
  });
  final String? rowKey;
  final String icon, title, subtitle;
  final NoteTone tone;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (bg, fg) = syncToneColors(t, tone);
    final row = ConstrainedBox(
      key: rowKey == null ? null : ValueKey('sync-row-$rowKey'),
      constraints: const BoxConstraints(minHeight: 56),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
        child: Row(
          children: [
            Container(
              width: AppTokens.s10,
              height: AppTokens.s10,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: bg,
                borderRadius: BorderRadius.circular(AppTokens.rMd),
              ),
              child: AppIcon(icon, color: fg),
            ),
            const SizedBox(width: AppTokens.s3),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600),
                  ),
                  if (subtitle.isNotEmpty)
                    Text(
                      subtitle,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: ts(t.ink3, AppTokens.tSm),
                    ),
                ],
              ),
            ),
            if (trailing != null) ...[const SizedBox(width: AppTokens.s2), trailing!],
            if (onTap != null) ...[
              const SizedBox(width: AppTokens.s1),
              AppIcon('chevron_r', color: t.ink3),
            ],
          ],
        ),
      ),
    );
    return onTap == null
        ? row
        : GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: row,
          );
  }
}

class SyncCount extends StatelessWidget {
  const SyncCount(this.n, this.tone, {super.key});
  final int n;
  final NoteTone tone;
  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final (bg, fg) = n == 0 ? (t.surface2, t.ink2) : syncToneColors(t, tone);
    return Container(
      constraints: const BoxConstraints(minWidth: 24, minHeight: 24),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.d7),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(AppTokens.rMd),
      ),
      child: Text('$n', style: ts(fg, AppTokens.tXs, w: FontWeight.w800, h: 1)),
    );
  }
}

class SyncQueueRow extends StatelessWidget {
  const SyncQueueRow({super.key, required this.op, required this.mode, this.subtitleSuffixAttempts = false});
  final OutboxOp op;
  final SyncMode mode;

  /// Thêm "· đã thử N lần" vào mô tả khi thao tác đã được thử gửi.
  final bool subtitleSuffixAttempts;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final d = describeOp(context.l10n, op);
    final (label, tone, chipIcon) = switch (mode) {
      SyncMode.syncing => (context.l10n.syncChipSending, NoteTone.info, 'refresh'),
      SyncMode.error => (context.l10n.syncChipError, NoteTone.danger, 'alert'),
      SyncMode.disabled => (context.l10n.syncChipDisabled, NoteTone.neutral, 'cloud_off'),
      _ => (context.l10n.syncChipWaiting, NoteTone.warn, 'clock'),
    };
    final (bg, fg) = syncToneColors(t, tone);
    return SyncRow(
      icon: d.icon,
      tone: d.tone,
      title: d.title,
      subtitle: subtitleSuffixAttempts ? pendingItemSubtitle(context.l10n, d.subtitle, op.attempts) : d.subtitle,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(AppTokens.rPill),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon.sm(chipIcon, color: fg),
            const SizedBox(width: AppTokens.s1),
            Text(label, style: ts(fg, AppTokens.tXs, w: FontWeight.w700, h: 1.3)),
          ],
        ),
      ),
    );
  }
}
