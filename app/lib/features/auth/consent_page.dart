import 'package:best_note/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/env/app_env.dart';
import '../../core/router/guards.dart';
import '../../core/theme/tokens.dart';
import '../../data/providers/privacy_providers.dart';
import '../../core/widgets/app_icon.dart';
import 'widgets/auth_widgets.dart';

/// SCR-PRIV-CONSENT — đồng ý đo lường, sau Đăng nhập và trước Giới thiệu.
/// Lựa chọn lưu cục bộ (`privacyProvider`, kèm phiên bản chính sách + lịch sử). Đo lường đi qua `AnalyticsSink` (`canSendAnalytics`); TODO(chờ chủ dự án): đồng bộ theo tài khoản và nối Firebase Analytics.
class ConsentPage extends ConsumerStatefulWidget {
  const ConsentPage({super.key});

  @override
  ConsumerState<ConsentPage> createState() => _ConsentPageState();
}

class _ConsentPageState extends ConsumerState<ConsentPage> {
  bool _peek = false, _saved = false;

  List<(String, String)> get _rows => [
    ('event', '"note_created"'),
    ('screen', '"note_list"'),
    ('app_version', '"1.0.0 (42)"'),
    ('os', '"iOS 19.1"'),
    ('device', '"iPhone15,2"'),
    ('user_id', context.l10n.authConsentUserIdSample),
  ];
  List<(String, bool)> get _scan => [
    (context.l10n.authConsentNoteTitle, false),
    (context.l10n.authConsentNoteBody, false),
    (context.l10n.authConsentComments, false),
    (context.l10n.authConsentEmailName, false),
    (context.l10n.authConsentAnonId, true),
  ];

  void _pick(bool agree) {
    if (_saved) return;
    setState(() => _saved = true);
    // Ghi lựa chọn (kể cả "Không đồng ý" để không hỏi lại). Báo lỗi là lựa chọn riêng, mặc định tắt.
    ref.read(privacyProvider.notifier).choose(shareUsage: agree, crashReports: false);
    final session = ref.read(sessionProvider.notifier)..consent();
    Future<void>.delayed(const Duration(milliseconds: 800), () {
      if (mounted) context.go(session.takePending('/intro'));
    });
  }

  Widget _box(AppTokens t, {required bool yes, required String title, required List<String> items}) {
    final c = yes ? t.success : t.danger;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppTokens.s4),
      decoration: BoxDecoration(
        color: t.surface,
        borderRadius: BorderRadius.circular(AppTokens.rLg),
        border: Border.all(color: c, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            AppIcon(yes ? 'check' : 'x', color: c),
            const SizedBox(width: AppTokens.s2),
            Text(title, style: ts(c, AppTokens.tH, w: FontWeight.w700)),
          ]),
          const SizedBox(height: AppTokens.s2),
          for (final s in items)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppTokens.d5),
              child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Padding(padding: const EdgeInsets.only(top: AppTokens.sHalf), child: AppIcon.sm(yes ? 'check' : 'x', color: c)),
                const SizedBox(width: AppTokens.s2),
                Expanded(child: Text(s, style: ts(t.ink, AppTokens.tBody, h: 1.4))),
              ]),
            ),
        ],
      ),
    );
  }

  Widget _code(AppTokens t) {
    TextStyle m(Color c) => TextStyle(fontFamily: 'Menlo', fontSize: AppTokens.tCode, height: 1.7, color: c);
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: AppTokens.s3),
      padding: const EdgeInsets.all(AppTokens.s4),
      decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('{', style: m(t.ink)),
          for (var i = 0; i < _rows.length; i++)
            Text.rich(TextSpan(children: [
              TextSpan(text: '  ${_rows[i].$1}', style: m(t.info)),
              TextSpan(text: ': ', style: m(t.ink)),
              TextSpan(text: _rows[i].$2 + (i < _rows.length - 1 ? ',' : ''), style: m(t.success)),
            ])),
          Text('}', style: m(t.ink)),
        ]),
      ),
    );
  }

  Widget _chips(AppTokens t) => Padding(
        padding: const EdgeInsets.only(top: AppTokens.s3),
        child: Wrap(spacing: 8, runSpacing: 8, children: [
          for (final (label, inc) in _scan)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
              decoration: BoxDecoration(
                color: inc ? t.successSoft : t.dangerSoft,
                borderRadius: BorderRadius.circular(AppTokens.rPill),
              ),
              child: Row(mainAxisSize: MainAxisSize.min, children: [
                AppIcon.sm(inc ? 'check' : 'x', color: inc ? t.success : t.danger),
                const SizedBox(width: AppTokens.s1),
                Flexible(child: Text(inc ? context.l10n.authConsentIncluded(label) : context.l10n.authConsentNotIncluded(label), style: ts(inc ? t.success : t.danger, AppTokens.tXs, w: FontWeight.w700))),
              ]),
            ),
        ]),
      );

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return Scaffold(
      backgroundColor: t.bg,
      body: AuthStage(
        child: Column(
          children: [
            Expanded(
              child: SafeArea(
                bottom: false,
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(AppTokens.s4, AppTokens.s4, AppTokens.s4, AppTokens.s4),
                  child: Column(
                    children: [
                      Container(
                        width: AppTokens.d104,
                        height: AppTokens.d104,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: t.infoSoft, borderRadius: BorderRadius.circular(AppTokens.d32)),
                        child: AppIcon('shield', size: 40, color: t.info),
                      ),
                      const SizedBox(height: AppTokens.s3),
                      Text(context.l10n.authConsentTitle(ref.watch(appEnvProvider).appName),
                          textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25, ls: -0.2)),
                      const SizedBox(height: AppTokens.s2),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2),
                        child: Text(context.l10n.authConsentLead,
                            textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
                      ),
                      const SizedBox(height: AppTokens.s4),
                      _box(t, yes: true, title: context.l10n.authConsentOnlyMeasure, items: [
                        context.l10n.authConsentMeasure1,
                        context.l10n.authConsentMeasure2,
                        context.l10n.authConsentMeasure3,
                      ]),
                      const SizedBox(height: AppTokens.s3),
                      _box(t, yes: false, title: context.l10n.authConsentNeverCollect, items: [
                        context.l10n.authConsentNever1,
                        context.l10n.authConsentNever2,
                        context.l10n.authConsentNever3,
                      ]),
                      const SizedBox(height: AppTokens.s3),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(AppTokens.s4),
                        decoration: cardDecoration(t, radius: AppTokens.rLg),
                        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                          Text(context.l10n.authConsentWhyTitle, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                          const SizedBox(height: AppTokens.s2),
                          Text(context.l10n.authConsentWhyText,
                              style: ts(t.ink2, AppTokens.tSm, h: 1.5)),
                          const SizedBox(height: AppTokens.s4),
                          Text(context.l10n.authConsentWhoTitle, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                          const SizedBox(height: AppTokens.s2),
                          Text('Google Firebase Analytics', style: ts(t.ink2, AppTokens.tSm)),
                          GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onTap: () => context.push('/legal?tab=privacy'),
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 44),
                              child: Row(children: [
                                AppIcon.sm('note', color: t.primary),
                                const SizedBox(width: AppTokens.s2),
                                Expanded(child: Text(context.l10n.authConsentReadPolicy, style: ts(t.primary, AppTokens.tBody, w: FontWeight.w700))),
                              ]),
                            ),
                          ),
                        ]),
                      ),
                      const SizedBox(height: AppTokens.s3),
                      PillButton(
                        label: _peek ? context.l10n.authConsentHideSample : context.l10n.authConsentShowSample,
                        kind: BtnKind.tonal,
                        leading: 'info',
                        onTap: () => setState(() => _peek = !_peek),
                      ),
                      if (_peek) ...[_code(t), _chips(t)],
                      const SizedBox(height: AppTokens.s2),
                      Text(
                        context.l10n.authConsentFooter,
                        style: ts(t.ink3, AppTokens.tXs, h: 1.5),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            BottomBar(
              child: SafeArea(
                top: false,
                child: Row(children: [
                  Expanded(child: PillButton(label: context.l10n.authConsentDecline, kind: BtnKind.tonal, onTap: _saved ? null : () => _pick(false))),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(child: PillButton(label: context.l10n.authConsentAgree, kind: BtnKind.tonal, onTap: _saved ? null : () => _pick(true))),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
