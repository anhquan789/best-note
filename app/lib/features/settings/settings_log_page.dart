import '../../l10n/formats.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/providers/scoped_settings_providers.dart';
import '../../data/providers/settings_log_providers.dart';
import '../../data/settings/setting_scopes.dart';
import '../../data/settings/settings_log.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import 'settings_l10n.dart';
import '../../core/widgets/sync_text.dart';
import '../../data/providers/sync_providers.dart';

String _fmtTime(String lang, DateTime t) {
  final l = t.toLocal();
  return '${formatClock(lang, l.hour, l.minute)} ${formatMonthDay(lang, l)}';
}

/// SCR-SET-LOG (Gói WP-15, lát 5): nhật ký thay đổi cài đặt, quay về một mốc và đặt lại về mặc định (xác nhận hai bước, hoàn tác được).
/// Không ghi nội dung ghi chú; cài đặt nhạy cảm chỉ ghi tên và giờ.
class SettingsLogPage extends ConsumerStatefulWidget {
  const SettingsLogPage({super.key});

  @override
  ConsumerState<SettingsLogPage> createState() => _SettingsLogPageState();
}

class _SettingsLogPageState extends ConsumerState<SettingsLogPage> {
  int? _open; // dòng đang xem chi tiết
  int _resetStep = 0; // 0 = không, 1 = bước 1, 2 = bước cuối
  ScopedValues? _undo;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final log = ref.watch(settingsLogProvider);
    final offline = ref.watch(offlineProvider);
    final n = ref.read(scopedSettingsProvider.notifier);

    Widget row(int i, SettingsLogEntry e) {
      final sub = e.redacted ? context.l10n.settingsM2LogHidden : settingsLogChange(context.l10n.settingsLogValue(e.settingId, e.from), context.l10n.settingsLogValue(e.settingId, e.to));
      return InkWell(
        key: Key('log-row-$i'),
        onTap: () => setState(() => _open = _open == i ? null : i),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(context.l10n.settingsMoreLabel(e.settingId), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3))),
              Text(_fmtTime(context.l10n.localeName, e.at), style: ts(t.ink3, AppTokens.tXs)),
            ]),
            Text('${context.l10n.settingsLogScopeName(e.scope.name)} · $sub', style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
            if (_open == i) ...[
              const SizedBox(height: AppTokens.s2),
              if (!canRevert(e))
                Text(context.l10n.settingsM2LogRevertNo, key: Key('log-norevert-$i'), style: ts(t.ink3, AppTokens.tXs, h: 1.4))
              else if (offline && e.scope != SettingScope.device)
                Text(context.l10n.settingsM2LogRevertNet, key: Key('log-net-$i'), style: ts(t.warn, AppTokens.tXs, h: 1.4))
              else
                Row(children: [
                  PillButton(key: Key('log-revert-$i'), label: context.l10n.settingsM2LogRevert, kind: BtnKind.tonal, small: true, expand: false, onTap: () {
                    n.revert(e);
                    setState(() => _open = null);
                  }),
                  const SizedBox(width: AppTokens.s2),
                  PillButton(label: context.l10n.settingsM2LogClose, kind: BtnKind.text, small: true, expand: false, onTap: () => setState(() => _open = null)),
                ]),
            ],
          ]),
        ),
      );
    }

    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: context.l10n.settingsM2LogTitle,
        children: [
          if (offline) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('log-offline'), tone: NoteTone.warn, icon: 'cloud_off', text: offlineCopy(context.l10n, ref.watch(syncBlockProvider), context.l10n.settingsM2LogOffline))),
          if (_undo != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.s3),
              child: SmCard(padding: const EdgeInsets.all(AppTokens.s4), children: [
                Text(context.l10n.settingsM2LogResetDone, key: const Key('log-done'), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                const SizedBox(height: AppTokens.s2),
                PillButton(key: const Key('log-undo-reset'), label: context.l10n.settingsM2Undo, kind: BtnKind.tonal, onTap: () {
                  n.restore(_undo!);
                  setState(() => _undo = null);
                }),
              ]),
            ),
          if (log.isEmpty)
            StateBlock(key: const Key('log-empty'), art: AppIcon('info', size: 32, color: t.ink3), title: context.l10n.settingsM2LogEmptyTitle, text: context.l10n.settingsM2LogEmptyText)
          else ...[
            Text(context.l10n.settingsM2LogLead, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
            const SizedBox(height: AppTokens.s3),
            SmCard(children: [for (var i = 0; i < log.length; i++) row(i, log[i])]),
          ],
          const SizedBox(height: AppTokens.s2),
          Text(context.l10n.settingsM2LogPrivacy, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          SmHead(context.l10n.settingsM2LogReset),
          if (_resetStep == 0) ...[
            Text(context.l10n.settingsM2LogResetSub, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
            const SizedBox(height: AppTokens.s3),
            PillButton(key: const Key('log-reset'), label: context.l10n.settingsM2LogReset, kind: BtnKind.dangerSoft, onTap: () => setState(() => _resetStep = 1)),
          ] else
            SmCard(padding: const EdgeInsets.all(AppTokens.s4), children: [
              if (_resetStep == 1) ...[
                Text(context.l10n.settingsM2LogResetNot, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800)),
                const SizedBox(height: AppTokens.s2),
                for (final k in context.l10n.settingsM2LogResetKeepList) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s1), child: Text('• $k', style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
                const SizedBox(height: AppTokens.s3),
                PillButton(key: const Key('log-reset-continue'), label: context.l10n.settingsM2LogResetContinue, onTap: () => setState(() => _resetStep = 2)),
              ] else ...[
                Text(context.l10n.settingsM2LogResetStep2, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
                const SizedBox(height: AppTokens.s3),
                PillButton(key: const Key('log-reset-now'), label: context.l10n.settingsM2LogResetNow, kind: BtnKind.danger, onTap: () {
                  _undo = ref.read(scopedSettingsProvider);
                  n.resetAll();
                  setState(() => _resetStep = 0);
                }),
              ],
              const SizedBox(height: AppTokens.s2),
              PillButton(key: const Key('log-reset-cancel'), label: context.l10n.settingsM2Cancel, kind: BtnKind.text, onTap: () => setState(() => _resetStep = 0)),
            ]),
        ],
      ),
    );
  }
}
