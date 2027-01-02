import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/env/app_env.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../l10n/l10n.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-ABOUT — tên app, phiên bản, hỗ trợ, thông tin kèm khi báo lỗi (sao chép), pháp lý.
/// TODO(chờ chủ dự án): chế độ thử nghiệm ẩn (chạm phiên bản 7 lần), mở email/trang web thật (cần url_launcher), danh sách giấy phép tự sinh.
class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final l = context.l10n;
    final info = ref.watch(appInfoProvider);
    final supportEmail = ref.watch(appEnvProvider).supportEmail;
    final name = l.settingsAboutName(ref.watch(appEnvProvider).appName);
    final offline = ref.watch(offlineProvider);
    final messenger = ScaffoldMessenger.of(context);

    Future<void> copy(String text, String done) async {
      await Clipboard.setData(ClipboardData(text: text));
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(done)));
    }

    Widget row({required String id, required String icon, required String title, String? sub, VoidCallback? onTap, String? trailIcon = 'chevron_r'}) => Semantics(
          button: onTap != null,
          label: title,
          excludeSemantics: true, onTap: onTap,
          child: GestureDetector(
            key: Key('about-$id'),
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
              child: Row(children: [
                AppIcon(icon, color: t.ink2),
                const SizedBox(width: AppTokens.s3),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)), if (sub != null) Text(sub, style: ts(t.ink3, AppTokens.tSm, h: 1.4))])),
                if (trailIcon != null && onTap != null) AppIcon(trailIcon, color: t.ink3),
              ]),
            ),
          ),
        );

    Widget card(List<Widget> children) => Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(children: [for (var i = 0; i < children.length; i++) ...[if (i > 0) Divider(height: 1, color: t.line), children[i]]]),
        );

    Widget head(String s) => Padding(padding: const EdgeInsets.only(top: AppTokens.s6, bottom: AppTokens.s2), child: Semantics(header: true, child: Text(s, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))));

    final report = l.settingsAboutReport(name, info.label, info.build, info.platform);
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: l.aboutTitle, children: [
        if (offline) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: const Key('about-offline'), tone: NoteTone.warn, icon: 'cloud_off', text: l.aboutOffline)),
        Center(
          child: Column(children: [
            Container(width: AppTokens.d72, height: AppTokens.d72, alignment: Alignment.center, decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rXl)), child: AppIcon('calendar', size: 36, color: t.primary)),
            const SizedBox(height: AppTokens.s3),
            Text(name, textAlign: TextAlign.center, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800)),
            const SizedBox(height: AppTokens.s1),
            Text('${l.aboutVersion} ${info.label}', textAlign: TextAlign.center, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
          ]),
        ),
        head(l.aboutSupport),
        card([
          if (supportEmail != null) row(id: 'mail', icon: 'mail', title: l.aboutMail, sub: supportEmail, onTap: () => copy(supportEmail, l.aboutCopiedMail), trailIcon: 'copy'),
          row(id: 'langs', icon: 'globe', title: l.aboutLangs, sub: l.aboutLangsSub),
        ]),
        head(l.aboutInfoTitle),
        Container(
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final (k, v) in [(l.aboutVersion, info.version), (l.aboutBuild, info.build), (l.aboutPlatform, info.platform)])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppTokens.s1),
                child: Row(children: [Expanded(child: Text(k, style: ts(t.ink3, AppTokens.tSm))), Text(v, style: ts(t.ink, AppTokens.tSm, w: FontWeight.w700))]),
              ),
            const SizedBox(height: AppTokens.s3),
            PillButton(key: const Key('about-copy-info'), label: l.aboutCopyInfo, kind: BtnKind.tonal, leading: 'copy', onTap: () => copy(report, l.aboutCopiedInfo)),
          ]),
        ),
        head(l.aboutLegal),
        card([
          row(id: 'privacy', icon: 'shield', title: l.aboutPrivacy, onTap: () => context.push('/legal?tab=privacy')),
          row(id: 'terms', icon: 'file', title: l.aboutTerms, onTap: () => context.push('/legal?tab=terms')),
        ]),
        const SizedBox(height: AppTokens.s4),
        Center(child: Text(l.aboutCopyright(ref.watch(appEnvProvider).appName), style: ts(t.ink3, AppTokens.tXs))),
      ]),
    );
  }
}
