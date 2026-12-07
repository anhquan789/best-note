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
import 'settings_more2_strings.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';

String _fmtValue(Object? v) => v is bool ? (v ? More2Strings.on : More2Strings.off) : '$v';

String _fmtTime(DateTime t) {
  final l = t.toLocal();
  String two(int n) => n.toString().padLeft(2, '0');
  return '${two(l.hour)}:${two(l.minute)} ${two(l.day)}/${two(l.month)}';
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
      final sub = e.redacted ? More2Strings.logHidden : More2Strings.logChange(_fmtValue(e.from), _fmtValue(e.to));
      return InkWell(
        key: Key('log-row-$i'),
        onTap: () => setState(() => _open = _open == i ? null : i),
        child: Container(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(settingLabel(e.settingId), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700, h: 1.3))),
              Text(_fmtTime(e.at), style: ts(t.ink3, AppTokens.tXs)),
            ]),
            Text('${More2Strings.scopeName(e.scope.name)} · $sub', style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
            if (_open == i) ...[
              const SizedBox(height: AppTokens.s2),
              if (!canRevert(e))
                Text(More2Strings.logRevertNo, key: Key('log-norevert-$i'), style: ts(t.ink3, AppTokens.tXs, h: 1.4))
              else if (offline && e.scope != SettingScope.device)
                Text(More2Strings.logRevertNet, key: Key('log-net-$i'), style: ts(t.warn, AppTokens.tXs, h: 1.4))
              else
                Row(children: [
                  PillButton(key: Key('log-revert-$i'), label: More2Strings.logRevert, kind: BtnKind.tonal, small: true, expand: false, onTap: () {
                    n.revert(e);
                    setState(() => _open = null);
                  }),
                  const SizedBox(width: AppTokens.s2),
                  PillButton(label: More2Strings.logClose, kind: BtnKind.text, small: true, expand: false, onTap: () => setState(() => _open = null)),
                ]),
            ],
          ]),
        ),
      );
    }

    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: More2Strings.logTitle,
        children: [
          if (offline) const Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('log-offline'), tone: NoteTone.warn, icon: 'cloud_off', text: More2Strings.logOffline)),
          if (_undo != null)
            Padding(
              padding: const EdgeInsets.only(bottom: AppTokens.s3),
              child: SmCard(padding: const EdgeInsets.all(AppTokens.s4), children: [
                Text(More2Strings.logResetDone, key: const Key('log-done'), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700)),
                const SizedBox(height: AppTokens.s2),
                PillButton(key: const Key('log-undo-reset'), label: More2Strings.undo, kind: BtnKind.tonal, onTap: () {
                  n.restore(_undo!);
                  setState(() => _undo = null);
                }),
              ]),
            ),
          if (log.isEmpty)
            StateBlock(key: const Key('log-empty'), art: AppIcon('info', size: 32, color: t.ink3), title: More2Strings.logEmptyTitle, text: More2Strings.logEmptyText)
          else ...[
            Text(More2Strings.logLead, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
            const SizedBox(height: AppTokens.s3),
            SmCard(children: [for (var i = 0; i < log.length; i++) row(i, log[i])]),
          ],
          const SizedBox(height: AppTokens.s2),
          Text(More2Strings.logPrivacy, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
          const SmHead(More2Strings.logReset),
          if (_resetStep == 0) ...[
            Text(More2Strings.logResetSub, style: ts(t.ink3, AppTokens.tSm, h: 1.4)),
            const SizedBox(height: AppTokens.s3),
            PillButton(key: const Key('log-reset'), label: More2Strings.logReset, kind: BtnKind.dangerSoft, onTap: () => setState(() => _resetStep = 1)),
          ] else
            SmCard(padding: const EdgeInsets.all(AppTokens.s4), children: [
              if (_resetStep == 1) ...[
                Text(More2Strings.logResetNot, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800)),
                const SizedBox(height: AppTokens.s2),
                for (final k in More2Strings.logResetKeep) Padding(padding: const EdgeInsets.only(bottom: AppTokens.s1), child: Text('• $k', style: ts(t.ink2, AppTokens.tSm, h: 1.4))),
                const SizedBox(height: AppTokens.s3),
                PillButton(key: const Key('log-reset-continue'), label: More2Strings.logResetContinue, onTap: () => setState(() => _resetStep = 2)),
              ] else ...[
                Text(More2Strings.logResetStep2, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
                const SizedBox(height: AppTokens.s3),
                PillButton(key: const Key('log-reset-now'), label: More2Strings.logResetNow, kind: BtnKind.danger, onTap: () {
                  _undo = ref.read(scopedSettingsProvider);
                  n.resetAll();
                  setState(() => _resetStep = 0);
                }),
              ],
              const SizedBox(height: AppTokens.s2),
              PillButton(key: const Key('log-reset-cancel'), label: More2Strings.cancel, kind: BtnKind.text, onTap: () => setState(() => _resetStep = 0)),
            ]),
        ],
      ),
    );
  }
}
