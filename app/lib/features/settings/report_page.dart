import '../../core/widgets/late_toast.dart';
import '../../core/widgets/busy_lock.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/state/app_state.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/state_block.dart';
import '../../data/providers/report_providers.dart';
import '../../data/providers/workspace_admin_providers.dart';
import '../../data/security/abuse_report.dart';
import 'settings_more_widgets.dart';
import 'subpage_scaffold.dart';
import '../../l10n/l10n.dart';
import 'settings_l10n.dart';
import '../../data/errors/err_code.dart';
import '../../l10n/error_l10n.dart';

/// SCR-SET-REPORT — báo cáo nội dung lạm dụng. Chỉ gửi mã nội dung, mã không gian, loại, lý do và ghi chú do người báo gõ.
/// Không bao giờ gửi tiêu đề hay nội dung. Cần mạng; cổng thật chờ M4 (release báo "chưa khả dụng").
class ReportPage extends ConsumerStatefulWidget {
  const ReportPage({
    super.key,
    this.kind = ReportKind.note,
    this.contentId = '',
    this.workspaceId,
  });
  final ReportKind kind;
  final String contentId;

  /// Null thì lấy không gian đang mở.
  final String? workspaceId;

  @override
  ConsumerState<ReportPage> createState() => _ReportPageState();
}

class _ReportPageState extends ConsumerState<ReportPage> {
  late ReportKind _kind = widget.kind;
  ReportReason? _reason;
  final _note = TextEditingController();
  late final _code = TextEditingController(text: widget.contentId);
  bool _sending = false, _failed = false;
  String? _doneCode;

  @override
  void dispose() {
    _note.dispose();
    _code.dispose();
    super.dispose();
  }

  AbuseReport get _report => AbuseReport(
    kind: _kind,
    contentId: _code.text,
    workspaceId: widget.workspaceId ?? ref.read(currentWorkspaceIdProvider),
    reason: _reason,
    note: _note.text,
  );

  Future<void> _send() async {
    if (_sending || !canSubmitReport(_report)) return;
    final m = ScaffoldMessenger.of(context);
    final gone = LateToast(context);
    setState(() {
      _sending = true;
      _failed = false;
    });
    try {
      final code = await ref.read(reportSenderProvider)(_report);
      if (mounted) setState(() => _doneCode = code);
    } on ReportActionException catch (e) {
      if (!mounted) return gone.show(e.error == ReportError.needsNetwork ? gone.l10n.settingsSecReportOffline : gone.l10n.errMsg(ErrCode.actionFailed.msg));
      setState(() => _failed = e.error == ReportError.failed);
      if (e.error == ReportError.needsNetwork) {
        m
          ..hideCurrentSnackBar()
          ..showSnackBar(
            SnackBar(content: Text(context.l10n.settingsSecReportOffline)),
          );
      }
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  String _kindLabel(ReportKind k) => switch (k) {
    ReportKind.note => context.l10n.settingsSecKindNote,
    ReportKind.comment => context.l10n.settingsSecKindComment,
    ReportKind.member => context.l10n.settingsSecKindMember,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    final offline = ref.watch(offlineProvider);
    final available = ref.watch(reportGatewayProvider) != null;
    final hasContext = widget.contentId.trim().isNotEmpty;
    final ok = canSubmitReport(_report) && available && !offline && !_sending;
    return Material(
      type: MaterialType.transparency,
      child: SettingsSubpage(
        title: context.l10n.settingsSecReportTitle,
        children: [BusyLock(busy: _sending, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if (!available)
            NoteBox(
              key: Key('report-unavailable'),
              tone: NoteTone.warn,
              icon: 'info',
              text: context.l10n.settingsSecReportUnavailable,
            )
          else if (_doneCode != null)
            Column(
              key: const Key('report-done'),
              children: [
                StateBlock(
                  art: const ToneArt(icon: 'check', tone: NoteTone.ok),
                  title: context.l10n.settingsSecDoneTitle,
                  text: context.l10n.settingsSecDoneText,
                  actions: [
                    Text(
                      _doneCode!,
                      style: ts(t.ink, AppTokens.tTitle, w: FontWeight.w800),
                    ),
                    Text(
                      context.l10n.settingsSecDoneCode,
                      style: ts(t.ink3, AppTokens.tSm),
                    ),
                    PillButton(
                      key: const Key('report-another'),
                      label: context.l10n.settingsSecAnother,
                      kind: BtnKind.tonal,
                      onTap: () => setState(() {
                        _doneCode = null;
                        _reason = null;
                        _note.clear();
                      }),
                    ),
                  ],
                ),
              ],
            )
          else ...[
            if (offline)
              Padding(
                padding: EdgeInsets.only(bottom: AppTokens.s3),
                child: NoteBox(
                  key: Key('report-offline'),
                  tone: NoteTone.warn,
                  icon: 'cloud_off',
                  text: context.l10n.settingsSecReportOffline,
                ),
              ),
            if (_failed)
              Padding(
                padding: EdgeInsets.only(bottom: AppTokens.s3),
                child: NoteBox(
                  key: Key('report-error'),
                  tone: NoteTone.danger,
                  icon: 'alert',
                  text: context.l10n.settingsSecReportError,
                ),
              ),
            Text(
              context.l10n.settingsSecReportLead,
              style: ts(t.ink2, AppTokens.tBody, h: 1.5),
            ),
            const SizedBox(height: AppTokens.s4),
            if (hasContext) ...[
              SmHead(context.l10n.settingsSecContextHead),
              SmCard(
                padding: const EdgeInsets.all(AppTokens.s4),
                children: [
                  Text(
                    _kindLabel(_kind),
                    style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700),
                  ),
                  Text(
                    widget.contentId,
                    key: const Key('report-context-code'),
                    style: ts(t.ink3, AppTokens.tSm),
                  ),
                ],
              ),
            ] else ...[
              Wrap(
                spacing: AppTokens.s2,
                runSpacing: AppTokens.s2,
                children: [
                  for (final k in ReportKind.values)
                    SmChoice(
                      key: Key('report-kind-${k.name}'),
                      label: _kindLabel(k),
                      selected: _kind == k,
                      onTap: () => setState(() => _kind = k),
                    ),
                ],
              ),
              const SizedBox(height: AppTokens.s3),
              TextField(
 readOnly: _sending,
                key: const Key('report-code'),
                controller: _code,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  labelText: context.l10n.settingsSecCodeLabel,
                  hintText: context.l10n.settingsSecCodeHint,
                ),
              ),
            ],
            SmHead(context.l10n.settingsSecReasonHead),
            SmCard(
              children: [
                for (final r in ReportReason.values)
                  InkWell(
                    key: Key('report-reason-${r.name}'),
                    onTap: () => setState(() => _reason = r),
                    child: Semantics(
                      inMutuallyExclusiveGroup: true,
                      checked: _reason == r,
                      child: Container(
                        constraints: const BoxConstraints(
                          minHeight: AppTokens.touchLg,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppTokens.s4,
                          vertical: AppTokens.s2,
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    context.l10n.settingsSecReasons[r.index].$1,
                                    style: ts(
                                      t.ink,
                                      AppTokens.tBody,
                                      w: FontWeight.w700,
                                    ),
                                  ),
                                  Text(
                                    context.l10n.settingsSecReasons[r.index].$2,
                                    style: ts(t.ink3, AppTokens.tSm, h: 1.4),
                                  ),
                                ],
                              ),
                            ),
                            Icon(
                              _reason == r
                                  ? Icons.radio_button_checked
                                  : Icons.radio_button_off,
                              color: _reason == r ? t.primary : t.ink3,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppTokens.s4),
            // Nhãn là chữ riêng (xuống dòng được), không phải nhãn trong ô: nhãn trong ô bị cắt ở chữ lớn (Q347).
            // Gộp trợ năng để trình đọc màn hình vẫn đọc nhãn này làm tên của ô.
            MergeSemantics(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(context.l10n.settingsSecNoteLabel, style: ts(t.ink2, AppTokens.tSm, w: FontWeight.w700)),
                const SizedBox(height: AppTokens.s1),
                TextField(
                  readOnly: _sending,
                  key: const Key('report-note'),
                  controller: _note,
                  maxLength: reportNoteMax,
                  maxLines: 4,
                  minLines: 3,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(hintText: context.l10n.settingsSecNoteHint),
                ),
              ]),
            ),
            Text(
              context.l10n.settingsSecAnonymous,
              style: ts(t.ink3, AppTokens.tXs, h: 1.4),
            ),
            const SizedBox(height: AppTokens.s4),
            PillButton(
              key: const Key('report-send'),
              label: _sending ? context.l10n.settingsSecSending : context.l10n.settingsSecSend,
              onTap: ok ? _send : null,
            ),
          ],
        ]))],
      ),
    );
  }
}
