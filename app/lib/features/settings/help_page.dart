import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/env/app_env.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart' show ts;
import 'help_faq.dart';
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-HELP — câu hỏi thường gặp (mở một câu mỗi lần) và liên hệ hỗ trợ.
/// TODO: mở email/trang hỗ trợ thật (cần url_launcher), tìm trong câu hỏi.
class HelpPage extends ConsumerStatefulWidget {
  const HelpPage({super.key});

  @override
  ConsumerState<HelpPage> createState() => _HelpPageState();
}

class _HelpPageState extends ConsumerState<HelpPage> {
  int? _open;

  Future<void> _copyMail(String email) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: email));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(content: Text(SettingsStrings.aboutCopiedMail)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final email = ref.watch(appEnvProvider).supportEmail;
    Widget head(String s) => Padding(padding: const EdgeInsets.only(top: 24, bottom: 8), child: Semantics(header: true, child: Text(s, style: ts(t.ink3, 12, w: FontWeight.w800))));
    Widget question(int i, FaqItem f) {
      final open = _open == i;
      return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(
          button: true,
          expanded: open,
          label: f.question,
          excludeSemantics: true,
          child: GestureDetector(
            key: Key('help-q-$i'),
            behavior: HitTestBehavior.opaque,
            onTap: () => setState(() => _open = open ? null : i),
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(children: [
                Expanded(child: Text(f.question, style: ts(t.ink, 16, w: FontWeight.w700))),
                const SizedBox(width: 8),
                AppIcon(open ? 'chevron_u' : 'chevron_d', color: t.ink3),
              ]),
            ),
          ),
        ),
        if (open) Padding(padding: const EdgeInsets.fromLTRB(16, 0, 16, 16), child: Text(f.answer, style: ts(t.ink2, 14, h: 1.5))),
      ]);
    }

    Widget card(List<Widget> children) => Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(children: [for (var i = 0; i < children.length; i++) ...[if (i > 0) Divider(height: 1, color: t.line), children[i]]]),
        );

    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: SettingsStrings.helpTitle, children: [
        head(SettingsStrings.helpFaq),
        card([for (var i = 0; i < helpFaq.length; i++) question(i, helpFaq[i])]),
        if (email != null) ...[
        head(SettingsStrings.aboutSupport),
        card([
          Semantics(
            button: true,
            label: SettingsStrings.aboutMail,
            excludeSemantics: true,
            child: GestureDetector(
              key: const Key('help-mail'),
              behavior: HitTestBehavior.opaque,
              onTap: () => _copyMail(email),
              child: Container(
                constraints: const BoxConstraints(minHeight: 56),
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(children: [
                  AppIcon('mail', color: t.ink2),
                  const SizedBox(width: 12),
                  Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(SettingsStrings.aboutMail, style: ts(t.ink, 16, w: FontWeight.w700)),
                    Text(email, style: ts(t.ink3, 14, h: 1.4)),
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
