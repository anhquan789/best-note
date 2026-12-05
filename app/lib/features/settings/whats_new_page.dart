import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/env/app_env.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import 'release_notes.dart';
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-WHATSNEW — ghi chú phát hành, mới nhất trước; bản đang chạy có nhãn.
class WhatsNewPage extends ConsumerWidget {
  const WhatsNewPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final current = ref.watch(appInfoProvider).version;
    Widget release(ReleaseNote r) => Container(
          key: Key('whatsnew-${r.version}'),
          margin: const EdgeInsets.only(bottom: AppTokens.s3),
          padding: const EdgeInsets.all(AppTokens.s4),
          decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Wrap(spacing: 8, runSpacing: 4, crossAxisAlignment: WrapCrossAlignment.center, children: [
              Text('${SettingsStrings.aboutVersion} ${r.version}', style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800)),
              if (r.version == current)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s2, vertical: AppTokens.sHalf),
                  decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rLg)),
                  child: Text(SettingsStrings.whatsNewCurrent, style: ts(t.primary, AppTokens.tXs, w: FontWeight.w800)),
                ),
            ]),
            Text('${r.date.day}/${r.date.month}/${r.date.year}', style: ts(t.ink3, AppTokens.tXs)),
            const SizedBox(height: AppTokens.s2),
            for (final item in r.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppTokens.sHalf),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('• ', style: ts(t.ink2, AppTokens.tSm)),
                  Expanded(child: Text(item, style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
                ]),
              ),
          ]),
        );
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(title: SettingsStrings.whatsNewTitle, children: [for (final r in releaseNotes) release(r)]),
    );
  }
}
