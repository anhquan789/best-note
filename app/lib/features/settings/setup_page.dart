import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/settings/setup_flow.dart';
import 'prefs_widgets.dart';
import 'settings_more2_strings.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';

const _textChoices = [100, 115, 130, 150];

/// SCR-SET-SETUP (Gói WP-15, lát 5): tùy chỉnh lần đầu — ngôn ngữ, giao diện, cỡ chữ. Bỏ qua được từng bước hoặc tất cả; đặt lại được.
/// Mỗi lựa chọn áp dụng ngay (cùng nơi lưu với màn Cài đặt tương ứng).
class SetupPage extends ConsumerStatefulWidget {
  const SetupPage({super.key});

  @override
  ConsumerState<SetupPage> createState() => _SetupPageState();
}

class _SetupPageState extends ConsumerState<SetupPage> {
  SetupStep? _step = SetupStep.language; // null = tóm tắt

  void _finish() {
    ref.read(scopedSettingsProvider.notifier).finishSetup();
    setState(() => _step = null);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final lang = ref.watch(languageChoiceProvider);
    final theme = ref.watch(themeModeProvider);
    final text = ref.watch(textScaleProvider);
    final n = ref.read(scopedSettingsProvider.notifier);
    final step = _step;

    String langName(LanguageChoice c) => switch (c) { LanguageChoice.system => context.l10n.settingsSystemLanguage, LanguageChoice.vi => 'Tiếng Việt', LanguageChoice.en => 'English', LanguageChoice.ja => '日本語' };
    String themeName(ThemeMode m) => switch (m) { ThemeMode.system => More2Strings.themeSystem, ThemeMode.light => More2Strings.themeLight, ThemeMode.dark => More2Strings.themeDark };

    Widget stepBody(SetupStep s) => switch (s) {
          SetupStep.language => SmCard(children: [
              for (final c in LanguageChoice.values) PrefOption(key: Key('setup-lang-${c.name}'), title: langName(c), selected: lang == c, onTap: () => ref.read(languageChoiceProvider.notifier).set(c)),
            ]),
          SetupStep.theme => SmCard(children: [
              for (final m in ThemeMode.values) PrefOption(key: Key('setup-theme-${m.name}'), title: themeName(m), selected: theme == m, onTap: () => ref.read(themeModeProvider.notifier).set(m)),
            ]),
          SetupStep.textSize => SmCard(children: [
              PrefOption(key: const Key('setup-text-system'), title: More2Strings.textSystem, selected: text == null, onTap: () => ref.read(textScaleProvider.notifier).useSystem()),
              for (final p in _textChoices) PrefOption(key: Key('setup-text-$p'), title: More2Strings.textPercent(p), selected: text == p, onTap: () => ref.read(textScaleProvider.notifier).set(p)),
            ]),
        };

    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: More2Strings.setupTitle,
        children: [
          Text(More2Strings.setupProposal, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SizedBox(height: AppTokens.s3),
          if (step != null) ...[
            Semantics(liveRegion: true, child: Text(More2Strings.stepOf(step.index + 1, SetupStep.values.length), key: const Key('setup-progress'), style: ts(t.ink3, AppTokens.tSm, w: FontWeight.w700))),
            const SizedBox(height: AppTokens.s1),
            Semantics(header: true, child: Text(More2Strings.stepTitle(step), style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
            const SizedBox(height: AppTokens.s4),
            stepBody(step),
            const SizedBox(height: AppTokens.s5),
            PillButton(key: const Key('setup-next'), label: nextStep(step) == null ? More2Strings.setupFinish : More2Strings.setupNext, onTap: () => nextStep(step) == null ? _finish() : setState(() => _step = nextStep(step))),
            const SizedBox(height: AppTokens.s2),
            if (prevStep(step) != null) PillButton(key: const Key('setup-back'), label: More2Strings.setupBack, kind: BtnKind.tonal, onTap: () => setState(() => _step = prevStep(step))),
            if (prevStep(step) != null) const SizedBox(height: AppTokens.s2),
            PillButton(key: const Key('setup-skip-step'), label: More2Strings.setupSkipStep, kind: BtnKind.text, onTap: () => nextStep(step) == null ? _finish() : setState(() => _step = nextStep(step))),
            PillButton(key: const Key('setup-skip-all'), label: More2Strings.setupSkipAll, kind: BtnKind.text, onTap: _finish),
          ] else ...[
            Semantics(header: true, child: Text(More2Strings.setupSummaryTitle, style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800, h: 1.25))),
            const SizedBox(height: AppTokens.s2),
            Text(More2Strings.setupSummaryText, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
            const SizedBox(height: AppTokens.s4),
            SmCard(key: const Key('setup-summary'), children: [
              _row(context, More2Strings.stepTitle(SetupStep.language), langName(lang)),
              _row(context, More2Strings.stepTitle(SetupStep.theme), themeName(theme)),
              _row(context, More2Strings.stepTitle(SetupStep.textSize), text == null ? More2Strings.textSystem : More2Strings.textPercent(text)),
            ]),
            const SizedBox(height: AppTokens.s5),
            PillButton(key: const Key('setup-done'), label: More2Strings.setupDone, onTap: () => Navigator.of(context).maybePop()),
            const SizedBox(height: AppTokens.s2),
            PillButton(key: const Key('setup-restart'), label: More2Strings.setupRestart, kind: BtnKind.outline, onTap: () {
              n.restartSetup();
              setState(() => _step = SetupStep.language);
            }),
          ],
        ],
      ),
    );
  }

  Widget _row(BuildContext context, String k, String v) {
    final t = context.tokens;
    return Container(
      constraints: const BoxConstraints(minHeight: AppTokens.touch),
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s3),
      child: Row(children: [
        Expanded(child: Text(k, style: ts(t.ink, AppTokens.tBody, h: 1.3))),
        Text(v, style: ts(t.ink2, AppTokens.tBody, w: FontWeight.w700)),
      ]),
    );
  }
}
