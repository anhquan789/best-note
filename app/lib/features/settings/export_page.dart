import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/workspace_role.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/export/note_export.dart';
import '../../data/export/workspace_archive.dart';
import '../../data/providers/export_providers.dart';
import '../../data/providers/workspace_admin_providers.dart';
import 'prefs_widgets.dart';
import 'settings_more_widgets.dart';
import 'settings_prefs_strings.dart';
import 'subpage_scaffold.dart';

enum _Phase { form, running, done, error }

/// SCR-SET-EXPORT (Gói WP-15, lát 4): xuất dữ liệu không gian ra tệp zip (Markdown/.ics và/hoặc JSON). Chỉ Chủ sở hữu.
/// Ghi chú khóa + ẩn xem trước không có nội dung trong tệp. Cần có mạng theo prototype (ngoại tuyến: nút tắt, có ghi chú).
class ExportPage extends ConsumerStatefulWidget {
  const ExportPage({super.key});

  @override
  ConsumerState<ExportPage> createState() => _ExportPageState();
}

class _ExportPageState extends ConsumerState<ExportPage> {
  var _include = const ExportInclude();
  var _format = ExportFormat.readable;
  var _phase = _Phase.form;
  ExportedNote? _file;
  String? _msg;

  Future<void> _create() async {
    setState(() => _phase = _Phase.running);
    try {
      final f = await ref.read(workspaceArchiveRunnerProvider)(_include, _format);
      if (!mounted) return;
      setState(() {
        _file = f;
        _phase = _Phase.done;
      });
    } catch (_) {
      if (mounted) setState(() => _phase = _Phase.error);
    }
  }

  Future<void> _share() async {
    final sink = ref.read(noteFileSinkProvider);
    if (sink == null) return setState(() => _msg = PrefsStrings.exportUnavailable);
    final ok = await sink.share(_file!);
    if (mounted) setState(() => _msg = ok ? PrefsStrings.exportShared : PrefsStrings.exportNotShared);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    final ws = ref.watch(currentWorkspaceProvider)?.name ?? 'Không gian';
    if (role != WorkspaceRole.owner) {
      return Scaffold(
        backgroundColor: t.bg,
        body: SettingsSubpage(title: PrefsStrings.exportTitle, children: [
          StateBlock(
            key: const Key('export-noperm'),
            art: AppIcon('lock', size: 32, color: t.ink3),
            title: PrefsStrings.exportNoPermTitle,
            text: PrefsStrings.exportNoPermText(ws),
            actions: [PillButton(label: PrefsStrings.exportBack, kind: BtnKind.tonal, expand: false, onTap: () => context.pop())],
          ),
        ]),
      );
    }
    final nothing = !_include.notes && !_include.events;
    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: PrefsStrings.exportTitle,
        children: [
          if (_phase == _Phase.form || _phase == _Phase.error) ...[
            if (offline) const Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('export-offline'), tone: NoteTone.warn, icon: 'cloud_off', text: PrefsStrings.exportOffline)),
            if (_phase == _Phase.error) const Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('export-error'), tone: NoteTone.danger, icon: 'alert', text: PrefsStrings.exportError)),
            Text(PrefsStrings.exportLead(ws), style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
            const SmHead(PrefsStrings.exportIncludeHead),
            SmCard(children: [
              SmSwitchRow(id: 'export-notes', title: PrefsStrings.exportNotes, value: _include.notes, onChanged: (v) => setState(() => _include = _include.copyWith(notes: v))),
              SmSwitchRow(id: 'export-events', title: PrefsStrings.exportEvents, value: _include.events, onChanged: (v) => setState(() => _include = _include.copyWith(events: v))),
            ]),
            const SizedBox(height: AppTokens.s2),
            Text(PrefsStrings.exportAttach, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
            const SmHead(PrefsStrings.exportFormatHead),
            SmCard(children: [
              PrefOption(key: const Key('export-fmt-readable'), title: PrefsStrings.exportReadable, hint: PrefsStrings.exportReadableHint, selected: _format == ExportFormat.readable, onTap: () => setState(() => _format = ExportFormat.readable)),
              PrefOption(key: const Key('export-fmt-json'), title: PrefsStrings.exportJson, hint: PrefsStrings.exportJsonHint, selected: _format == ExportFormat.json, onTap: () => setState(() => _format = ExportFormat.json)),
              PrefOption(key: const Key('export-fmt-both'), title: PrefsStrings.exportBoth, hint: PrefsStrings.exportBothHint, selected: _format == ExportFormat.both, onTap: () => setState(() => _format = ExportFormat.both)),
            ]),
            const SizedBox(height: AppTokens.s4),
            const NoteBox(key: Key('export-locked-note'), tone: NoteTone.info, icon: 'lock', text: PrefsStrings.exportLocked),
            const SizedBox(height: AppTokens.s2),
            Text(PrefsStrings.exportLog, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
            if (nothing) Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: Text(PrefsStrings.exportNothing, key: const Key('export-nothing'), style: ts(t.warn, AppTokens.tSm, w: FontWeight.w700))),
            const SizedBox(height: AppTokens.s4),
            PillButton(key: const Key('export-create'), label: _phase == _Phase.error ? PrefsStrings.exportRetry : PrefsStrings.exportCreate, leading: 'download', onTap: offline || nothing ? null : _create),
          ],
          if (_phase == _Phase.running)
            Semantics(
              liveRegion: true,
              child: Center(
                key: const Key('export-running'),
                child: Padding(
                  padding: const EdgeInsets.all(AppTokens.s8),
                  child: Column(children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: AppTokens.s4),
                    Text(PrefsStrings.exportRunning, style: ts(t.ink2, AppTokens.tBody, w: FontWeight.w700)),
                  ]),
                ),
              ),
            ),
          if (_phase == _Phase.done && _file != null) ...[
            SmCard(padding: const EdgeInsets.all(AppTokens.s4), children: [
              Row(children: [
                Container(
                  width: AppTokens.touchLg,
                  height: AppTokens.touchLg,
                  decoration: BoxDecoration(color: t.primarySoft, borderRadius: BorderRadius.circular(AppTokens.rMd)),
                  child: Center(child: AppIcon('file', color: t.primary)),
                ),
                const SizedBox(width: AppTokens.s3),
                Expanded(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Text(PrefsStrings.exportDoneTitle, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800)),
                    Text(PrefsStrings.exportFile(_file!.fileName, formatSize(_file!.size)), key: const Key('export-file'), style: ts(t.ink2, AppTokens.tSm)),
                  ]),
                ),
              ]),
              const SizedBox(height: AppTokens.s4),
              PillButton(key: const Key('export-share'), label: PrefsStrings.exportShare, leading: 'share', onTap: _share),
              const SizedBox(height: AppTokens.s2),
              PillButton(key: const Key('export-again'), label: PrefsStrings.exportAgain, kind: BtnKind.tonal, onTap: () => setState(() {
                    _phase = _Phase.form;
                    _file = null;
                    _msg = null;
                  })),
              if (_msg != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s3), child: Text(_msg!, key: const Key('export-msg'), style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700))),
              const SizedBox(height: AppTokens.s3),
              Text(PrefsStrings.exportKeep, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
            ]),
          ],
        ],
      ),
    );
  }
}
