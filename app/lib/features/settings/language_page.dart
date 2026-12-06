import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import 'settings_strings.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-LANG — chọn ngôn ngữ giao diện; đổi ngay. Nội dung người dùng viết không bị dịch.
/// TODO(i18n): chuỗi còn lại của app đổi theo ngôn ngữ ở bước ARB.
class LanguagePage extends ConsumerWidget {
  const LanguagePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final choice = ref.watch(languageChoiceProvider);
    final offline = ref.watch(offlineProvider);

    const options = [
      (LanguageChoice.system, SettingsStrings.systemLanguage, ''),
      (LanguageChoice.vi, 'Tiếng Việt', 'Vietnamese'),
      (LanguageChoice.en, 'English', 'Tiếng Anh'),
      (LanguageChoice.ja, '日本語', 'Tiếng Nhật'),
    ];

    return SettingsSubpage(title: SettingsStrings.languageTitle, children: [
      if (offline) const Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(tone: NoteTone.warn, icon: 'cloud_off', text: SettingsStrings.languageOffline)),
      Text(SettingsStrings.languageLead, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
      const SizedBox(height: AppTokens.s3),
      const NoteBox(tone: NoteTone.info, icon: 'info', text: SettingsStrings.languageScope),
      const SizedBox(height: AppTokens.s4),
      Container(
        decoration: BoxDecoration(color: t.surface, borderRadius: BorderRadius.circular(AppTokens.rLg), border: Border.all(color: t.line)),
        child: Column(children: [
          for (var i = 0; i < options.length; i++) ...[
            if (i > 0) Divider(height: 1, thickness: 1, color: t.line),
            Semantics(
              inMutuallyExclusiveGroup: true,
              checked: choice == options[i].$1,
              label: options[i].$2,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => ref.read(languageChoiceProvider.notifier).set(options[i].$1),
                child: Container(
                  constraints: const BoxConstraints(minHeight: 56),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
                  child: Row(children: [
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(options[i].$2, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600)),
                        if (options[i].$3.isNotEmpty) Text(options[i].$3, style: ts(t.ink3, AppTokens.tXs)),
                      ]),
                    ),
                    if (choice == options[i].$1) AppIcon('check', color: t.primary),
                  ]),
                ),
              ),
            ),
          ],
        ]),
      ),
      const SizedBox(height: AppTokens.s5),
      Semantics(header: true, child: Text(SettingsStrings.preview, style: ts(t.ink3, AppTokens.tXs, w: FontWeight.w800))),
      const SizedBox(height: AppTokens.s2),
      Container(
        padding: const EdgeInsets.all(AppTokens.s4),
        decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rLg)),
        child: Row(children: [
          AppIcon('info', color: t.ink2),
          const SizedBox(width: AppTokens.s3),
          Expanded(child: Text(SettingsStrings.previewKept, style: ts(t.ink, AppTokens.tSm, h: 1.4))),
        ]),
      ),
      const SizedBox(height: AppTokens.s3),
      Text(SettingsStrings.languageTodo, style: ts(t.ink3, AppTokens.tXs, h: 1.45)),
    ]);
  }
}
