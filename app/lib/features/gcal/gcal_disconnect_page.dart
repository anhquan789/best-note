import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/state_block.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/gcal/gcal.dart';
import '../../data/providers/gcal_providers.dart';
import 'gcal_strings.dart';
import 'gcal_widgets.dart';

/// SCR-GCAL-DISCONNECT (Gói WP-17) — ngắt kết nối: thu hồi quyền, xóa dữ liệu Google trên máy (và máy chủ), lịch của Google và của team không đổi.
/// Ngoại tuyến vẫn xóa dữ liệu trên máy ngay; việc thu hồi ở Google chờ có mạng.
class GcalDisconnectPage extends ConsumerWidget {
  const GcalDisconnectPage({super.key});

  Future<void> _confirm(BuildContext context, WidgetRef ref) async {
    final ok = await showEventSheet<bool>(context, (ctx) {
      final t = ctx.tokens;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s5),
          child: SingleChildScrollView(primary: false, child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  context.gs.confirmTitle,
                  style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800, h: 1.25),
                ),
              ),
              const SizedBox(height: AppTokens.s2),
              Text(
                context.gs.confirmText,
                style: ts(t.ink2, AppTokens.tSm, h: 1.45),
              ),
              const SizedBox(height: AppTokens.s4),
              KeyedSubtree(
                key: const Key('gcal-confirm-disconnect'),
                child: PillButton(
                  label: context.gs.confirmDisconnect,
                  kind: BtnKind.danger,
                  onTap: () => Navigator.of(ctx).pop(true),
                ),
              ),
              const SizedBox(height: AppTokens.s2),
              KeyedSubtree(
                key: const Key('gcal-cancel'),
                child: PillButton(
                  label: context.gs.cancel,
                  kind: BtnKind.text,
                  onTap: () => Navigator.of(ctx).pop(false),
                ),
              ),
            ],
          )),
        ),
      );
    });
    if (ok != true || !context.mounted) return;
    await ref.read(gcalProvider.notifier).disconnect();
    if (!context.mounted) return;
    final pending = ref.read(gcalProvider).revokePending;
    final messenger = ScaffoldMessenger.of(context);
    context.go('/settings/gcal');
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          pending
              ? context.gs.revokePendingToast
              : context.gs.disconnectedToast,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final s = ref.watch(gcalProvider);
    final offline = ref.watch(offlineProvider);
    final connected = s.status != GcalStatus.disconnected;
    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(
        title: context.gs.disconnectTitle,
        backLabel: context.gs.back,
        fallbackRoute: '/settings/gcal',
        children: [
          KeyedSubtree(
            key: const Key('gcal-disconnect-page'),
            child: !connected
                ? StateBlock(
                    art: ToneArt(icon: 'calendar', tone: NoteTone.neutral),
                    title: context.gs.notConnected,
                    text: context.gs.notConnectedText,
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (offline)
                        Padding(
                          padding: EdgeInsets.only(bottom: AppTokens.s3),
                          child: NoteBox(
                            tone: NoteTone.warn,
                            icon: 'cloud_off',
                            text: context.gs.offlineNote,
                          ),
                        ),
                      GcalCard(
                        child: Row(
                          children: [
                            const GBadge(size: AppTokens.touchLg),
                            const SizedBox(width: AppTokens.s3),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.account?.email ?? '',
                                    style: ts(
                                      t.ink,
                                      AppTokens.tBody,
                                      w: FontWeight.w800,
                                    ),
                                  ),
                                  if (s.account != null)
                                    Text(
                                      context.gs.connectedSince(
                                        s.account!.connectedAtUtc,
                                      ),
                                      style: ts(t.ink3, AppTokens.tXs),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      GcalHead(context.gs.whenHead),
                      GcalCard(
                        child: Column(
                          children: [
                            for (final c in context.gs.consequences)
                              GcalPoint(title: c.$1, text: c.$2),
                          ],
                        ),
                      ),
                      const SizedBox(height: AppTokens.s5),
                      KeyedSubtree(
                        key: const Key('gcal-disconnect'),
                        child: PillButton(
                          label: context.gs.disconnectTitle,
                          kind: BtnKind.danger,
                          onTap: () => _confirm(context, ref),
                        ),
                      ),
                      const SizedBox(height: AppTokens.s2),
                      KeyedSubtree(
                        key: const Key('gcal-keep'),
                        child: PillButton(
                          label: context.gs.keep,
                          kind: BtnKind.tonal,
                          onTap: () => context.canPop()
                              ? context.pop()
                              : context.go('/settings/gcal'),
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}
