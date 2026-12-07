import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../data/editing/composing.dart';
import '../settings/settings_more_widgets.dart';
import '../settings/subpage_scaffold.dart';
import 'edit_sim_strings.dart';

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
    final sig = active ? EditSimStrings.imeComposing(r.start, r.end) : '';
    if (active && sig != _lastRange) {
      _lastRange = sig;
      setState(() => _add(sig));
    } else if (!active && _wasComposing) {
      _lastRange = '';
      setState(() => _add(EditSimStrings.imeDone));
    }
    _wasComposing = active;
  }

  Composing get _composing {
    final r = _c.value.composing;
    return r.isValid && !r.isCollapsed ? Composing(r.start, r.end) : Composing.none;
  }

  void _linhInserts() {
    final v = _c.value;
    final res = applyRemoteEdit(v.text, _composing, const TextEdit(at: 0, inserted: EditSimStrings.imeInsertText));
    if (!res.applied) {
      setState(() => _add(EditSimStrings.imeDeferred));
      return;
    }
    final d = res.text.length - v.text.length;
    final sel = v.selection;
    _c.value = TextEditingValue(
      text: res.text,
      selection: sel.isValid ? TextSelection(baseOffset: sel.baseOffset + d, extentOffset: sel.extentOffset + d) : TextSelection.collapsed(offset: res.text.length),
      composing: res.composing.isActive ? TextRange(start: res.composing.start, end: res.composing.end) : TextRange.empty,
    );
    setState(() => _add(EditSimStrings.imeApplied));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final canEdit = ref.watch(currentRoleProvider).canEdit;
    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: EditSimStrings.imeTitle,
        children: [
          if (offline) const Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('ime-offline'), tone: NoteTone.warn, icon: 'cloud_off', text: EditSimStrings.imeOffline)),
          Text(EditSimStrings.imeLead, style: ts(t.ink2, AppTokens.tSm, h: 1.45)),
          const SizedBox(height: AppTokens.s4),
          if (!canEdit) const Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('ime-viewer'), tone: NoteTone.info, icon: 'lock', text: EditSimStrings.imeViewerOnly)),
          Semantics(
            label: EditSimStrings.imeFieldLabel,
            textField: true,
            child: TextField(
              key: const Key('ime-field'),
              controller: _c,
              readOnly: !canEdit,
              minLines: 3,
              maxLines: 6,
              style: ts(t.ink, AppTokens.tBody, h: 1.5),
              decoration: InputDecoration(hintText: EditSimStrings.imeHint, filled: true, fillColor: t.surface, border: OutlineInputBorder(borderRadius: BorderRadius.circular(AppTokens.rLg), borderSide: BorderSide(color: t.line))),
            ),
          ),
          const SizedBox(height: AppTokens.s3),
          Wrap(spacing: AppTokens.s2, runSpacing: AppTokens.s2, children: [
            PillButton(key: const Key('ime-insert'), label: EditSimStrings.imeInsert, kind: BtnKind.tonal, expand: false, onTap: canEdit ? _linhInserts : null),
            PillButton(key: const Key('ime-clear'), label: EditSimStrings.imeClear, kind: BtnKind.outline, expand: false, onTap: _log.isEmpty ? null : () => setState(_log.clear)),
          ]),
          const SmHead(EditSimStrings.imeLogHead),
          if (_log.isEmpty)
            Text(EditSimStrings.imeLogEmpty, key: const Key('ime-log-empty'), style: ts(t.ink3, AppTokens.tSm, h: 1.4))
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
          Text(EditSimStrings.imeNote, style: ts(t.ink3, AppTokens.tXs, h: 1.45)),
        ],
      ),
    );
  }
}
