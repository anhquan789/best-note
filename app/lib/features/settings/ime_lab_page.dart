import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/editing/composing.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';

const _logMax = 30;

/// SCR-EDIT-IME (Gói WP-07, lát 2): ô thử gõ tiếng Việt/Nhật bằng bàn phím thật của máy. Hiện nhật ký vùng đang soạn và cho thử "đồng đội chèn chữ phía trước":
/// vùng đang soạn không bị cắt hay chèn lẫn (xem `applyRemoteEdit`). Dùng được ngoại tuyến; người chỉ có quyền xem không mở được bàn phím.
class ImeLabPage extends ConsumerStatefulWidget {
  const ImeLabPage({super.key});

  @override
  ConsumerState<ImeLabPage> createState() => _ImeLabPageState();
}

class _ImeLabPageState extends ConsumerState<ImeLabPage> {
  final _c = TextEditingController();
  final _log = <String>[];
  var _wasComposing = false;
  var _lastRange = '';

  @override
  void initState() {
    super.initState();
    _c.addListener(_onValue);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  void _add(String s) {
    _log.insert(0, s);
    if (_log.length > _logMax) _log.removeLast();
  }

  void _onValue() {
    final r = _c.value.composing;
    final active = r.isValid && !r.isCollapsed;
    final sig = active ? context.l10n.editSimImeComposing(r.start, r.end) : '';
    if (active && sig != _lastRange) {
      _lastRange = sig;
      setState(() => _add(sig));
    } else if (!active && _wasComposing) {
      _lastRange = '';
      setState(() => _add(context.l10n.editSimImeDone));
    }
    _wasComposing = active;
  }

  Composing get _composing {
    final r = _c.value.composing;
    return r.isValid && !r.isCollapsed ? Composing(r.start, r.end) : Composing.none;
  }

  void _linhInserts() {
    final v = _c.value;
    final res = applyRemoteEdit(v.text, _composing, TextEdit(at: 0, inserted: context.l10n.editSimImeInsertText));
    if (!res.applied) {
      setState(() => _add(context.l10n.editSimImeDeferred));
      return;
    }
    final d = res.text.length - v.text.length;
    final sel = v.selection;
    _c.value = TextEditingValue(
      text: res.text,
      selection: sel.isValid ? TextSelection(baseOffset: sel.baseOffset + d, extentOffset: sel.extentOffset + d) : TextSelection.collapsed(offset: res.text.length),
      composing: res.composing.isActive ? TextRange(start: res.composing.start, end: res.composing.end) : TextRange.empty,
    );
    setState(() => _add(context.l10n.editSimImeApplied));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: context.l10n.editSimImeTitle,
        children: [
          if (offline) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('ime-offline'), tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.editSimImeOffline)),
          Text(context.l10n.editSimImeLead, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s4),
          if (!canEdit) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('ime-viewer'), tone: NoteTone.info, icon: 'lock', text: context.l10n.editSimImeViewerOnly)),
          Semantics(
            label: context.l10n.editSimImeFieldLabel,
            textField: true,
            child: TextField(
              key: const Key('ime-field'),
              controller: _c,
              readOnly: !canEdit,
              minLines: 3,
              maxLines: 6,
              style: ts(t.ink, AppTokens.tBody, h: 1.5),
              decoration: InputDecoration(hintText: context.l10n.editSimImeHint, filled: true, fillColor: t.surface, border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTokens.rLg), borderSide: BorderSide(color: t.line))),
            ),
          ),
          const SizedBox(height: AppTokens.s3),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            PillButton(key: const Key('ime-insert'), label: context.l10n.editSimImeInsert, kind: BtnKind.tonal, expand: false, onTap: canEdit ? _linhInserts : null),
            PillButton(key: const Key('ime-clear'), label: context.l10n.editSimImeClear, kind: BtnKind.outline, expand: false, onTap: _log.isEmpty ? null : () => setState(_log.clear)),
          ]),
          SmHead(context.l10n.editSimImeLogHead),
          if (_log.isEmpty)
            Text(context.l10n.editSimImeLogEmpty, key: const Key('ime-log-empty'), style: ts(t.ink3, AppTokens.tSm, h: 1.4))
          else
            SmCard(children: [
              for (var i = 0; i < _log.length; i++)
                Container(
                  key: Key('ime-log-$i'),
                  constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
                  padding: const EdgeInsets.symmetric(horizontal: AppTokens.s4, vertical: AppTokens.s2),
                  alignment: Alignment.centerLeft,
                  child: Text(_log[i], style: ts(t.ink, AppTokens.tSm, h: 1.4)),
                ),
            ]),
          const SizedBox(height: AppTokens.s4),
          Text(context.l10n.editSimImeNote, style: ts(t.ink3, AppTokens.tXs, h: 1.45)),
        ],
      ),
    );
  }
}
