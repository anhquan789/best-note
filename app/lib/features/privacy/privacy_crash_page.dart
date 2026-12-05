import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import '../../core/widgets/subpage_scaffold.dart';
import '../../data/privacy/crash_report.dart';
import '../../data/privacy/privacy_state.dart';
import '../../data/providers/privacy_center_providers.dart';
import '../../data/providers/privacy_providers.dart';
import 'privacy_strings.dart';
import 'privacy_widgets.dart';

/// SCR-PRIV-CRASH (Gói WP-15) — báo lỗi không lộ nội dung: gửi gì, không bao giờ gửi gì, chạy thử bộ lọc, xem/xóa báo lỗi trên máy.
class PrivacyCrashPage extends ConsumerStatefulWidget {
  const PrivacyCrashPage({super.key});

  @override
  ConsumerState<PrivacyCrashPage> createState() => _PrivacyCrashPageState();
}

class _PrivacyCrashPageState extends ConsumerState<PrivacyCrashPage> {
  CrashReport? _demo;

  void _runFilter() {
    final env = ref.read(crashEnvProvider);
    setState(
      () => _demo = buildCrashReport(
        id: 'demo',
        error: StateError(PrivacyStrings.sampleMessage),
        stack: PrivacyStrings.sampleStack,
        appVersion: env.appVersion,
        os: env.os,
        device: env.device,
        now: ref.read(clockProvider)(),
        anonId: env.anonId,
      ),
    );
  }

  void _viewSample(CrashReport r) {
    showEventSheet<void>(context, (ctx) {
      final t = ctx.tokens;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AppTokens.s5),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  PrivacyStrings.viewSample,
                  style: ts(t.ink, AppTokens.tXl, w: FontWeight.w800),
                ),
              ),
              const SizedBox(height: AppTokens.s3),
              Text(
                reportText(r),
                key: const Key('crash-sample'),
                style: ts(t.ink2, AppTokens.tSm, h: 1.5),
              ),
              const SizedBox(height: AppTokens.s4),
              KeyedSubtree(
                key: const Key('crash-sample-close'),
                child: PillButton(
                  label: PrivacyStrings.close,
                  kind: BtnKind.tonal,
                  onTap: () => Navigator.of(ctx).pop(),
                ),
              ),
            ],
          ),
        ),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final s = ref.watch(privacyProvider);
    final flags = ref.watch(remoteFlagsProvider);
    final queue = ref.watch(crashReportsProvider);
    final version = ref.watch(privacyPolicyVersionProvider);
    final can = canSendCrashReports(s, currentVersion: version, flags: flags);
    final (status, tone, icon) = flags.crashReportsKilled
        ? (PrivacyStrings.crashKilled, NoteTone.warn, 'alert')
        : can
        ? (PrivacyStrings.crashWillSend, NoteTone.ok, 'check')
        : (PrivacyStrings.crashNotConsented, NoteTone.info, 'info');
    return Scaffold(
      backgroundColor: t.bg,
      body: SubpageScaffold(
        title: PrivacyStrings.crashTitle,
        backLabel: PrivacyStrings.back,
        fallbackRoute: '/settings/privacy',
        children: [
          KeyedSubtree(
            key: const Key('crash-page'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    PrivacyStrings.crashHead,
                    style: ts(
                      t.ink,
                      AppTokens.tTitle,
                      w: FontWeight.w800,
                      h: 1.25,
                    ),
                  ),
                ),
                const SizedBox(height: AppTokens.s2),
                Text(
                  PrivacyStrings.crashLead,
                  style: ts(t.ink2, AppTokens.tBody, h: 1.5),
                ),
                const SizedBox(height: AppTokens.s4),
                KeyedSubtree(
                  key: const Key('crash-status'),
                  child: NoteBox(tone: tone, icon: icon, text: status),
                ),
                const PrivacyHead(PrivacyStrings.sendsHead),
                PrivacyCard(
                  children: [
                    PrivacyBullets(
                      items: PrivacyStrings.sends,
                      icon: 'check',
                      color: t.success,
                    ),
                  ],
                ),
                const PrivacyHead(PrivacyStrings.neverHead),
                PrivacyCard(
                  children: [
                    PrivacyBullets(
                      items: PrivacyStrings.never,
                      icon: 'x',
                      color: t.danger,
                    ),
                  ],
                ),
                const PrivacyHead(PrivacyStrings.filterHead),
                if (_demo == null)
                  KeyedSubtree(
                    key: const Key('crash-run-filter'),
                    child: PillButton(
                      label: PrivacyStrings.runFilter,
                      kind: BtnKind.tonal,
                      leading: 'refresh',
                      onTap: _runFilter,
                    ),
                  )
                else ...[
                  PrivacyCard(
                    children: [
                      Padding(
                        padding: const EdgeInsets.all(AppTokens.s4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              PrivacyStrings.beforeHead,
                              style: ts(
                                t.ink3,
                                AppTokens.tXs,
                                w: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: AppTokens.s1),
                            Text(
                              PrivacyStrings.sampleMessage,
                              key: const Key('crash-filter-before'),
                              style: ts(t.danger, AppTokens.tSm, h: 1.4),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(AppTokens.s4),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              PrivacyStrings.afterHead,
                              style: ts(
                                t.ink3,
                                AppTokens.tXs,
                                w: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: AppTokens.s1),
                            Text(
                              reportText(_demo!),
                              key: const Key('crash-filter-after'),
                              style: ts(t.success, AppTokens.tSm, h: 1.4),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.s2),
                  KeyedSubtree(
                    key: const Key('crash-filter-reset'),
                    child: PillButton(
                      label: PrivacyStrings.reset,
                      kind: BtnKind.text,
                      onTap: () => setState(() => _demo = null),
                    ),
                  ),
                ],
                const PrivacyHead(PrivacyStrings.mineHead),
                if (queue.isEmpty)
                  Text(PrivacyStrings.none, style: ts(t.ink3, AppTokens.tBody))
                else ...[
                  Text(
                    PrivacyStrings.count(queue.length),
                    key: const Key('crash-count'),
                    style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700),
                  ),
                  const SizedBox(height: AppTokens.s2),
                  KeyedSubtree(
                    key: const Key('crash-view-sample'),
                    child: PillButton(
                      label: PrivacyStrings.viewSample,
                      kind: BtnKind.tonal,
                      onTap: () => _viewSample(queue.last),
                    ),
                  ),
                  const SizedBox(height: AppTokens.s2),
                  KeyedSubtree(
                    key: const Key('crash-clear'),
                    child: PillButton(
                      label: PrivacyStrings.clear,
                      kind: BtnKind.dangerSoft,
                      onTap: () =>
                          ref.read(crashReportsProvider.notifier).clear(),
                    ),
                  ),
                ],
                const SizedBox(height: AppTokens.s4),
                PrivacyCard(
                  children: [
                    KeyedSubtree(
                      key: const Key('crash-open-usage'),
                      child: PrivacyRow(
                        icon: 'shield',
                        title: PrivacyStrings.openUsage,
                        onTap: () => context.push('/settings/usage'),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppTokens.s3),
                Text(
                  PrivacyStrings.crashFoot,
                  style: ts(t.ink3, AppTokens.tXs, h: 1.5),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
