import 'package:flutter/material.dart';
import '../../data/import/note_import.dart' show maxImportBytes;
import '../../core/utils/share_origin.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/workspace_role.dart';
import '../../core/utils/byte_format.dart';
import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/export/import_limits.dart';
import '../../data/export/note_export.dart';
import '../../data/export/note_file_sink.dart' show ExportFileException;
import '../../l10n/error_l10n.dart';
import '../../data/export/workspace_archive.dart';
import '../../data/providers/export_providers.dart';
import '../../data/providers/workspace_admin_providers.dart';
import 'prefs_widgets.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'settings_l10n.dart';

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
  Future<int>? _estimate;
  Future<List<ImportLimitIssue>>? _limits;

  @override
  void initState() {
    super.initState();
    _refreshEstimate();
  }

  /// Tính lại dung lượng ước tính khi lựa chọn hoặc định dạng đổi; không chọn gì thì khỏi tính.
  void _refreshEstimate() {
    final any = _include.notes || _include.events;
    _estimate = any ? ref.read(workspaceExportSizeProvider)(_include, _format) : null;
    _limits = any ? ref.read(workspaceImportLimitsProvider)(_include, _format) : null;
  }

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

  /// Hộp chia sẻ của hệ điều hành đang mở: bấm thêm lúc đó không mở hộp thứ hai (máy chậm thì người dùng hay bấm hai lần).
  var _sharing = false;

  Future<void> _share(Rect? origin) async {
    if (_sharing) return;
    final sink = ref.read(noteFileSinkProvider);
    if (sink == null) return setState(() => _msg = context.l10n.settingsPrefsExportUnavailable);
    final l = context.l10n;
    String msg;
    _sharing = true;
    try {
      msg = await sink.share(_file!, origin: origin) ? l.settingsPrefsExportShared : l.settingsPrefsExportNotShared;
    } on ExportFileException catch (e) {
      msg = l.errMsg(e.message);
    } finally {
      _sharing = false;
    }
    if (mounted) setState(() => _msg = msg);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final role = ref.watch(currentRoleProvider);
    final offline = ref.watch(offlineProvider);
    final ws = ref.watch(currentWorkspaceProvider)?.name ?? context.l10n.settingsPrefsExportWorkspaceFallback;
    if (role != WorkspaceRole.owner) {
      return Scaffold(
        backgroundColor: t.bg,
        body: SettingsSubpage(title: context.l10n.settingsPrefsExportTitle, children: [
          StateBlock(
            key: const Key('export-noperm'),
            art: AppIcon('lock', size: 32, color: t.ink3),
            title: context.l10n.settingsPrefsExportNoPermTitle,
            text: context.l10n.settingsPrefsExportNoPermText(ws),
            actions: [PillButton(label: context.l10n.settingsPrefsExportBack, kind: BtnKind.tonal, expand: false, onTap: () => context.pop())],
          ),
        ]),
      );
    }
    final nothing = !_include.notes && !_include.events;
    return Scaffold(
      backgroundColor: t.bg,
      body: SettingsSubpage(
        title: context.l10n.settingsPrefsExportTitle,
        children: [
          if (_phase == _Phase.form || _phase == _Phase.error) ...[
            if (offline) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('export-offline'), tone: NoteTone.warn, icon: 'cloud_off', text: context.l10n.settingsPrefsExportOffline)),
            if (_phase == _Phase.error) Padding(padding: EdgeInsets.only(bottom: AppTokens.s3), child: NoteBox(key: Key('export-error'), tone: NoteTone.danger, icon: 'alert', text: context.l10n.settingsPrefsExportError)),
            Text(context.l10n.settingsPrefsExportLead(ws), style: ts(t.ink2, AppTokens.tBody, h: 1.5)),
            SmHead(context.l10n.settingsPrefsExportIncludeHead),
            SmCard(children: [
              SmSwitchRow(id: 'export-notes', title: context.l10n.settingsPrefsExportNotes, value: _include.notes, onChanged: (v) => setState(() {
                    _include = _include.copyWith(notes: v);
                    _refreshEstimate();
                  })),
              SmSwitchRow(id: 'export-events', title: context.l10n.settingsPrefsExportEvents, value: _include.events, onChanged: (v) => setState(() {
                    _include = _include.copyWith(events: v);
                    _refreshEstimate();
                  })),
            ]),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.settingsPrefsExportAttach, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
            SmHead(context.l10n.settingsPrefsExportFormatHead),
            SmCard(children: [
              PrefOption(key: const Key('export-fmt-readable'), title: context.l10n.settingsPrefsExportReadable, hint: context.l10n.settingsPrefsExportReadableHint, selected: _format == ExportFormat.readable, onTap: () => setState(() {
                    _format = ExportFormat.readable;
                    _refreshEstimate();
                  })),
              PrefOption(key: const Key('export-fmt-json'), title: context.l10n.settingsPrefsExportJson, hint: context.l10n.settingsPrefsExportJsonHint, selected: _format == ExportFormat.json, onTap: () => setState(() {
                    _format = ExportFormat.json;
                    _refreshEstimate();
                  })),
              PrefOption(key: const Key('export-fmt-both'), title: context.l10n.settingsPrefsExportBoth, hint: context.l10n.settingsPrefsExportBothHint, selected: _format == ExportFormat.both, onTap: () => setState(() {
                    _format = ExportFormat.both;
                    _refreshEstimate();
                  })),
            ]),
            const SizedBox(height: AppTokens.s4),
            _EstimateCard(estimate: _estimate),
            FutureBuilder<int>(
              future: _estimate,
              builder: (context, s) => s.connectionState != ConnectionState.done || (s.data ?? 0) <= maxImportBytes
                  ? const SizedBox.shrink()
                  : Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: NoteBox(tone: NoteTone.warn, icon: 'alert', text: context.l10n.settingsPrefsExportTooBig(maxImportBytes ~/ (1024 * 1024)))),
            ),
            // Phần bộ nhập không nhận (Q345): nói trước, vẫn cho xuất.
            FutureBuilder<List<ImportLimitIssue>>(
              future: _limits,
              builder: (context, s) {
                // Đang tính cho lựa chọn mới thì không giữ cảnh báo của lựa chọn cũ.
                final issues = (s.connectionState == ConnectionState.done ? s.data : null) ?? const <ImportLimitIssue>[];
                if (issues.isEmpty) return const SizedBox.shrink();
                final l = context.l10n;
                final text = [for (final i in issues) _limitLine(l, i), l.exportLimitKeep].join('\n');
                return Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: NoteBox(key: const Key('export-limits'), tone: NoteTone.warn, icon: 'alert', text: text));
              },
            ),
            const SizedBox(height: AppTokens.s4),
            NoteBox(key: Key('export-locked-note'), tone: NoteTone.info, icon: 'lock', text: context.l10n.settingsPrefsExportLocked),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.settingsPrefsExportLog, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
            if (nothing) Padding(padding: const EdgeInsets.only(top: AppTokens.s2), child: Text(context.l10n.settingsPrefsExportNothing, key: const Key('export-nothing'), style: ts(t.warn, AppTokens.tSm, w: FontWeight.w700))),
            const SizedBox(height: AppTokens.s4),
            PillButton(key: const Key('export-create'), label: _phase == _Phase.error ? context.l10n.settingsPrefsExportRetry : context.l10n.settingsPrefsExportCreate, leading: 'download', onTap: offline || nothing ? null : _create),
            const SizedBox(height: AppTokens.s2),
            Text(context.l10n.settingsPrefsExportReimport, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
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
                    Text(context.l10n.settingsPrefsExportRunning, style: ts(t.ink2, AppTokens.tBody, w: FontWeight.w700)),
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
                    Text(context.l10n.settingsPrefsExportDoneTitle, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w800)),
                    Text(settingsExportFile(_file!.fileName, formatSize(_file!.size)), key: const Key('export-file'), style: ts(t.ink2, AppTokens.tSm)),
                  ]),
                ),
              ]),
              const SizedBox(height: AppTokens.s4),
              Builder(builder: (btn) => PillButton(key: const Key('export-share'), label: context.l10n.settingsPrefsExportShare, leading: 'share', onTap: () => _share(shareOriginOf(btn)))),
              const SizedBox(height: AppTokens.s2),
              PillButton(key: const Key('export-again'), label: context.l10n.settingsPrefsExportAgain, kind: BtnKind.tonal, onTap: () => setState(() {
                    _phase = _Phase.form;
                    _file = null;
                    _msg = null;
                  })),
              if (_msg != null) Padding(padding: const EdgeInsets.only(top: AppTokens.s3), child: Text(_msg!, key: const Key('export-msg'), style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700))),
              const SizedBox(height: AppTokens.s3),
              Text(context.l10n.settingsPrefsExportKeep, style: ts(t.ink3, AppTokens.tXs, h: 1.4)),
            ]),
          ],
        ],
      ),
    );
  }
}

String _limitLine(AppLocalizations l, ImportLimitIssue i) => switch (i.limit) {
      ImportLimit.notes => l.exportLimitNotes(i.count, i.max),
      ImportLimit.events => l.exportLimitEvents(i.count, i.max),
      ImportLimit.tasks => l.exportLimitTasks(i.count, i.max),
      ImportLimit.templates => l.exportLimitTemplates(i.count, i.max),
      ImportLimit.zipEntries => l.exportLimitFiles(i.count, i.max),
      ImportLimit.hugeNotes => l.exportLimitHuge(i.count, i.max),
      ImportLimit.unzipped => l.exportLimitUnzipped(i.count, i.max),
    };

/// Khối "Dung lượng ước tính" (SCR-SET-EXPORT): "~ 1,9 MB" theo lựa chọn; "Chưa chọn gì" khi không chọn mục nào.
class _EstimateCard extends StatelessWidget {
  const _EstimateCard({required this.estimate});
  final Future<int>? estimate;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final l = context.l10n;
    return SmCard(padding: const EdgeInsets.all(AppTokens.s4), children: [
      Column(key: const Key('export-estimate'), crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(l.exportEstimateLabel, style: ts(t.ink3, AppTokens.tSm)),
        const SizedBox(height: AppTokens.s1),
        if (estimate == null)
          Text(l.exportEstimateNone, key: const Key('export-estimate-none'), style: ts(t.ink2, AppTokens.tTitle, w: FontWeight.w800))
        else
          FutureBuilder<int>(
            future: estimate,
            builder: (context, snap) => Semantics(
              liveRegion: true,
              child: Text(
                snap.connectionState != ConnectionState.done ? '…' : (snap.hasData ? '~ ${formatBytes(snap.data!, lang: l.localeName)}' : '—'),
                key: const Key('export-estimate-value'),
                style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800),
              ),
            ),
          ),
      ]),
    ]);
  }
}
