import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/env/app_env.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart' show ts;
import 'help_faq.dart';
import '../../l10n/l10n.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-HELP — câu hỏi thường gặp (mở một câu mỗi lần) và liên hệ hỗ trợ.
/// TODO(chờ chủ dự án): mở email/trang hỗ trợ thật (cần url_launcher), tìm trong câu hỏi.
class HelpPage extends ConsumerStatefulWidget {
  const HelpPage({super.key});

  @override
  ConsumerState<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends ConsumerState<HelpPage> {
  int? _open;

  Future<void> _copyMail(String email) async {
    final messenger = ScaffoldMessenger.of(context);
    final done = context.l10n.aboutCopiedMail;
    await Clipboard.setData(ClipboardData(text: email));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(done)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    final faq = helpFaqFor(l);
    final email = ref.watch(appEnvProvider).supportEmail;
    Widget head(String s) => Padding(padding: const EdgeInsets.only(top: AppTokens.s6, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(s, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))));
    Widget question(int i, FaqItem f) {
      final open = _open == i;
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(
          button: true,
          expanded: open,
          label: f.question,
          excludeSemantics: true, onTap: () => setState(() => _open = open ? null : i),
          child: GestureDetector(
            key: Key('help-q-$i'),
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _open = open ? null : i),
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
              child: Row(children: [
                Expanded(child: Text(f.question, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
                const SizedBox(width: AppTokens.s2),
                AppIcon(open ? 'chevron_u' : 'chevron_d', color: t.ink3),
              ]),
            ),
          ),
        ),
        if (open) Padding(padding: const EdgeInsets.fromLTRB(AppTokens.s4, 0, AppTokens.s4, AppTokens.s4), child: Text(f.answer, style: ts(t.ink2, AppTokens.tSm, h: 1.5))),
      ]);
    }

    Widget card(List<Widget> children) => Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(children: [for (var i = 0; i < children.length; i++) ...[if (i > 0) Divider(height: 1, color: t.line), children[i]]]),
        );

    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: l.helpTitle, children: [
        head(l.helpFaq),
        card([for (var i = 0; i < faq.length; i++) question(i, faq[i])]),
        if (email != null) ...[
        head(l.aboutSupport),
        card([
          Semantics(
            button: true,
            label: l.aboutMail,
            excludeSemantics: true, onTap: () => _copyMail(email),
            child: GestureDetector(
              key: const Key('help-mail'),
              behavior: HitTestBehavior.opaque,
              onTap: () => _copyMail(email),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
                child: Row(children: [
                  AppIcon('mail', color: t.ink2),
                  const SizedBox(width: AppTokens.s3),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(l.aboutMail, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                    Text(email, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
                  ])),
                  AppIcon('copy', color: t.ink3),
                ]),
              ),
            ),
          ),
        ]),
        ],
      ]),
    );
  }
}
