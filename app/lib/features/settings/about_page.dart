import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/env/app_env.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-ABOUT — tên app, phiên bản, hỗ trợ, thông tin kèm khi báo lỗi (sao chép), pháp lý.
/// TODO: chế độ thử nghiệm ẩn (chạm phiên bản 7 lần), mở email/trang web thật (cần url_launcher), danh sách giấy phép tự sinh.
class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final info = ref.watch(appInfoProvider);
    final supportEmail = ref.watch(appEnvProvider).supportEmail;
    const name = SettingsStrings.aboutName;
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
          excludeSemantics: true,
          child: GestureDetector(
            key: Key('about-$id'),
            behavior: HitTestBehavior.opaque,
            onTap: onTap,
            child: Container(
              constraints: const BoxConstraints(minHeight: 56),
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Row(children: [
                AppIcon(icon, color: t.ink2),
                const SizedBox(width: 12),
                Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: ts(t.ink, 16, w: FontWeight.w700)), if (sub != null) Text(sub, style: ts(t.ink3, 14, h: 1.4))])),
                if (trailIcon != null && onTap != null) AppIcon(trailIcon, color: t.ink3),
              ]),
            ),
          ),
        );

    Widget card(List<Widget> children) => Container(
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(children: [for (var i = 0; i < children.length; i++) ...[if (i > 0) Divider(height: 1, color: t.line), children[i]]]),
        );

    Widget head(String s) => Padding(padding: const EdgeInsets.only(top: 24, bottom: 8), child: Semantics(header: true, child: Text(s, style: ts(t.ink3, 12, w: FontWeight.w800))));

    final report = '$name ${info.label}\nBản dựng: ${info.build}\nNền tảng: ${info.platform}';
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: SettingsStrings.aboutTitle, children: [
        if (offline) const Padding(padding: EdgeInsets.only(bottom: 12), child: NoteBox(key: Key('about-offline'), tone: NoteTone.warn, icon: 'cloud_off', text: SettingsStrings.aboutOffline)),
        Center(
          child: Column(children: [
            Container(width: 72, height: 72, alignment: Alignment.center, decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rXl)), child: AppIcon('calendar', size: 36, color: t.primary)),
            const SizedBox(height: 12),
            Text(name, textAlign: TextAlign.center, style: ts(t.ink, 22, w: FontWeight.w800)),
            const SizedBox(height: 4),
            Text('${SettingsStrings.aboutVersion} ${info.label}', textAlign: TextAlign.center, style: ts(t.ink2, 14, w: FontWeight.w700)),
          ]),
        ),
        head(SettingsStrings.aboutSupport),
        card([
          if (supportEmail != null) row(id: 'mail', icon: 'mail', title: SettingsStrings.aboutMail, sub: supportEmail, onTap: () => copy(supportEmail, SettingsStrings.aboutCopiedMail), trailIcon: 'copy'),
          row(id: 'langs', icon: 'globe', title: SettingsStrings.aboutLangs, sub: SettingsStrings.aboutLangsSub),
        ]),
        head(SettingsStrings.aboutInfoTitle),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            for (final (k, v) in [(SettingsStrings.aboutVersion, info.version), (SettingsStrings.aboutBuild, info.build), (SettingsStrings.aboutPlatform, info.platform)])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(children: [Expanded(child: Text(k, style: ts(t.ink3, 14))), Text(v, style: ts(t.ink, 14, w: FontWeight.w700))]),
              ),
            const SizedBox(height: 12),
            PillButton(key: const Key('about-copy-info'), label: SettingsStrings.aboutCopyInfo, kind: BtnKind.tonal, leading: 'copy', onTap: () => copy(report, SettingsStrings.aboutCopiedInfo)),
          ]),
        ),
        head(SettingsStrings.aboutLegal),
        card([
          row(id: 'privacy', icon: 'shield', title: SettingsStrings.aboutPrivacy, onTap: () => context.push('/legal?tab=privacy')),
          row(id: 'terms', icon: 'file', title: SettingsStrings.aboutTerms, onTap: () => context.push('/legal?tab=terms')),
        ]),
        const SizedBox(height: 16),
        Center(child: Text(SettingsStrings.aboutCopyright, style: ts(t.ink3, 12))),
      ]),
    );
  }
}
