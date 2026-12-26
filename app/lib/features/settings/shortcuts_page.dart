import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/settings/shortcuts.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import 'settings_l10n.dart';

/// SCR-SET-SHORTCUTS (Gói WP-15, lát 4): danh sách phím tắt iPad + ô thử phím tắt (bàn phím thật hoặc phím ảo). Chạy được ngoại tuyến.
class ShortcutsPage extends ConsumerStatefulWidget {
  const ShortcutsPage({super.key});

  @override
  ConsumerState<ShortcutsPage> createState() => _ShortcutsPageState();
}

class _ShortcutsPageState extends ConsumerState<ShortcutsPage> {
  bool _meta = true, _shift = false;
  var _result = '';
  var _ok = false;

  void _run(String key, {required bool meta, required bool shift}) {
    final role = ref.read(currentRoleProvider);
    final d = matchShortcut(key: key, meta: meta, shift: shift);
    setState(() {
      if (!meta) {
        _result = context.l10n.settingsPrefsKeysNeedMeta;
        _ok = false;
      } else if (d == null) {
        _result = context.l10n.settingsPrefsKeysNone;
        _ok = false;
      } else if (!canRunShortcut(d, role)) {
        _result = context.l10n.settingsPrefsKeysNoPerm;
        _ok = false;
      } else {
        _result = settingsKeysRan(context.l10n.settingsPrefsShortcutName(d.id), context.l10n.settingsPrefsShortcutResult(d.id));
        _ok = true;
      }
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final k = e.logicalKey;
    final label = k == LogicalKeyboardKey.arrowLeft ? '←' : (k == LogicalKeyboardKey.arrowRight ? '→' : e.character ?? k.keyLabel);
    if (k == LogicalKeyboardKey.metaLeft || k == LogicalKeyboardKey.metaRight || k == LogicalKeyboardKey.controlLeft || k == LogicalKeyboardKey.controlRight || k == LogicalKeyboardKey.shiftLeft || k == LogicalKeyboardKey.shiftRight) return KeyEventResult.ignored;
    final hw = HardwareKeyboard.instance;
    _run(label, meta: hw.isMetaPressed || hw.isControlPressed, shift: hw.isShiftPressed);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final keys = {for (final d in shortcutDefs) d.key}.toList();
    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: context.l10n.settingsPrefsKeysTitle,
        children: [
          if (offline)
            Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('keys-offline'), tone: NoteTone.info, icon: 'cloud_off', text: context.l10n.settingsPrefsKeysOffline)),
          Text(context.l10n.settingsPrefsKeysLead, style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
          for (final g in shortcutGroups()) ...[
            SmHead(context.l10n.settingsPrefsGroupName(g.group)),
            SmCard(children: [
              for (final d in g.items)
                Container(
                  key: Key('shortcut-${d.id}'),
                  constraints: const BoxConstraints(minHeight: AppTokens.touch),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
                  child: Row(children: [
                    Expanded(child: Text(context.l10n.settingsPrefsShortcutName(d.id), style: ts(t.ink, AppTokens.tBody, w: FontWeight.w600))),
                    Semantics(
                      label: shortcutLabel(d),
                      excludeSemantics: true,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3, vertical: AppTokens.s1),
                        decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rSm), border: Border.all(color: t.line)),
                        child: Text(shortcutLabel(d), style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
                      ),
                    ),
                  ]),
                ),
            ]),
          ],
          SmHead(context.l10n.settingsPrefsKeysTryHead),
          Focus(
            autofocus: true,
            onKeyEvent: _onKey,
            child: SmCard(padding: const EdgeInsets.all(AppTokens.s4), children: [
              Text(context.l10n.settingsPrefsKeysTryHint, style: ts(t.ink2, AppTokens.tSm, h: 1.4)),
              const SizedBox(height: AppTokens.s3),
              Semantics(
                liveRegion: true,
                child: Container(
                  key: const Key('keys-result'),
                  constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
                  alignment: Alignment.centerLeft,
                  child: Text(_result, style: ts(_ok ? t.success : t.ink2, AppTokens.tBody, w: FontWeight.w700)),
                ),
              ),
              const SizedBox(height: AppTokens.s3),
              Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
                SmChoice(key: const Key('keys-meta'), label: '⌘', selected: _meta, onTap: () => setState(() => _meta = !_meta)),
                SmChoice(key: const Key('keys-shift'), label: '⇧', selected: _shift, onTap: () => setState(() => _shift = !_shift)),
                for (final k in keys)
                  SmChoice(
                    key: Key('keys-k-$k'),
                    label: k.toUpperCase(),
                    selected: false,
                    onTap: () {
                      _run(k, meta: _meta, shift: _shift);
                      if (_shift) setState(() => _shift = false);
                    },
                  ),
              ]),
            ]),
          ),
        ],
      ),
    );
  }
}
