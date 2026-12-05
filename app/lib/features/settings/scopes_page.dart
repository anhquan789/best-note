import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/state/prefs.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/providers/workspace_admin_providers.dart';
import '../../data/settings/setting_scopes.dart';
import 'settings_more_strings.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';

/// SCR-SET-SCOPES (Gói WP-15) — mỗi cài đặt chỉ có hiệu lực ở một phạm vi: Tài khoản, Máy này, Không gian đang mở.
/// Cho thấy giá trị hiện tại, cái gì đã khác mặc định và đặt lại phạm vi Máy này. Cài đặt không gian không rò sang không gian khác.
/// Ngôn ngữ và giao diện tối lấy từ cài đặt hiện có (kho riêng của chúng).
class ScopesPage extends ConsumerWidget {
  const ScopesPage({super.key});

  static String _value(
    SettingDef d,
    Object v, {
    required LanguageChoice lang,
    required ThemeMode theme,
  }) => switch (d.id) {
    'language' => switch (lang) {
      LanguageChoice.system => 'Theo máy',
      LanguageChoice.vi => 'Tiếng Việt',
      LanguageChoice.en => 'English',
      LanguageChoice.ja => '日本語',
    },
    'dark_theme' => switch (theme) {
      ThemeMode.dark => 'Tối',
      ThemeMode.light => 'Sáng',
      ThemeMode.system => 'Theo máy',
    },
    _ =>
      v is bool
          ? SettingsMoreStrings.onOff(v)
          : (v is List ? '${v.length}' : '$v'),
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.tokens;
    final values = ref.watch(scopedSettingsProvider);
    final offline = ref.watch(offlineProvider);
    final wsId = ref.watch(currentWorkspaceIdProvider);
    final wsName = ref.watch(currentWorkspaceProvider)?.name;
    final lang = ref.watch(languageChoiceProvider);
    final theme = ref.watch(themeModeProvider);

    bool isChanged(SettingDef d) => switch (d.id) {
      'language' => lang != LanguageChoice.system,
      'dark_theme' => theme != ThemeMode.system,
      _ => !values.changed(workspaceId: wsId).every((c) => c.id != d.id),
    };
    final changed = [
      for (final d in settingDefs)
        if (isChanged(d)) d,
    ];
    final deviceChanged = values
        .changed(workspaceId: wsId)
        .any((d) => d.scope == SettingScope.device);

    Widget row(SettingDef d) {
      final v = d.scope == SettingScope.workspace
          ? values.valueOf(d, workspaceId: wsId)
          : values.valueOf(d);
      return Container(
        key: Key('scope-row-${d.id}'),
        constraints: const BoxConstraints(minHeight: AppTokens.touch),
        padding: const EdgeInsets.symmetric(
          horizontal: AppTokens.s4,
          vertical: AppTokens.s3,
        ),
        child: Row(
          children: [
            Expanded(
              child: Text(
                SettingsMoreStrings.label(d.id),
                style: ts(t.ink, AppTokens.tBody, h: 1.3),
              ),
            ),
            const SizedBox(width: AppTokens.s2),
            Text(
              _value(d, v, lang: lang, theme: theme),
              style: ts(t.ink2, AppTokens.tBody, w: FontWeight.w700),
            ),
          ],
        ),
      );
    }

    Widget card(SettingScope s) => KeyedSubtree(
      key: Key('scope-card-${s.name}'),
      child: SmCard(
        children: [
          Padding(
            padding: const EdgeInsets.all(AppTokens.s4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Semantics(
                  header: true,
                  child: Text(
                    SettingsMoreStrings.scopeTitle(s, workspaceName: wsName),
                    style: ts(t.ink, AppTokens.tLg, w: FontWeight.w800, h: 1.3),
                  ),
                ),
                Text(
                  SettingsMoreStrings.scopeSub(s),
                  style: ts(t.ink3, AppTokens.tSm, h: 1.4),
                ),
              ],
            ),
          ),
          for (final d in settingDefs.where((d) => d.scope == s)) row(d),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: SettingsMoreStrings.scopesTitle,
        children: [
          Text(
            SettingsMoreStrings.scopesLead,
            style: ts(t.ink2, AppTokens.tBody, h: 1.5),
          ),
          if (offline)
            const Padding(
              padding: EdgeInsets.only(top: AppTokens.s3),
              child: KeyedSubtree(
                key: Key('scopes-offline-note'),
                child: NoteBox(
                  tone: NoteTone.warn,
                  icon: 'cloud_off',
                  text: SettingsMoreStrings.scopesOffline,
                ),
              ),
            ),
          const SizedBox(height: AppTokens.s4),
          for (final s in SettingScope.values) ...[
            card(s),
            const SizedBox(height: AppTokens.s3),
          ],
          const SmHead(SettingsMoreStrings.changedHead),
          if (changed.isEmpty) ...[
            Text(
              SettingsMoreStrings.changedNone,
              style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700),
            ),
            Text(
              SettingsMoreStrings.changedNoneSub,
              style: ts(t.ink3, AppTokens.tSm, h: 1.4),
            ),
          ] else
            SmCard(
              children: [
                for (final d in changed)
                  KeyedSubtree(
                    key: Key('scope-changed-${d.id}'),
                    child: row(d),
                  ),
              ],
            ),
          if (deviceChanged) ...[
            const SizedBox(height: AppTokens.s4),
            KeyedSubtree(
              key: const Key('scope-reset-device'),
              child: PillButton(
                label: SettingsMoreStrings.resetDevice,
                kind: BtnKind.dangerSoft,
                onTap: () => ref
                    .read(scopedSettingsProvider.notifier)
                    .resetScope(SettingScope.device),
              ),
            ),
          ],
          const SizedBox(height: AppTokens.s4),
          Text(
            SettingsMoreStrings.precedence,
            style: ts(t.ink3, AppTokens.tXs, h: 1.5),
          ),
        ],
      ),
    );
  }
}
