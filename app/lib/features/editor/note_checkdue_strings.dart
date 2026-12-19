import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Chuỗi của màn Checklist có hạn và nhắc (SCR-NOTE-CHECKDUE) theo ngôn ngữ đang chọn.
class NoteCheckDueStrings {
  const NoteCheckDueStrings(this.l);
  final AppLocalizations l;

  String get title => l.edDueTitle;
  String get back => l.edDueBack;
  String get chip => l.edDueChip;
  String get loadError => l.edDueLoadError;
  String get retry => l.edDueRetry;
  String get emptyTitle => l.edDueEmptyTitle;
  String get emptyText => l.edDueEmptyText;
  String get info => l.edDueInfo;
  String get noDue => l.edDueNoDue;
  String get untitled => l.edDueUntitled;
  String get viewOnly => l.edDueViewOnly;
  String get viewOnlyToast => l.edDueViewOnlyToast;
  String get failed => l.edDueFailed;
  String get saved => l.edDueSaved;
  String get gateTitle => l.edDueGateTitle;
  String get gateText => l.edDueGateText;
  String get gateAction => l.edDueGateAction;
  String get remindUnavailable => l.edDueRemindUnavailable;
  String get stateDone => l.edDueStateDone;
  String get stateOverdue => l.edDueStateOverdue;
  String get stateToday => l.edDueStateToday;
  String get stateUpcoming => l.edDueStateUpcoming;
  String get stateNone => l.edDueStateNone;
  String chipCount(int n) => l.edDueChipCount(n);
  String total(int n) => l.edDueTotal(n);
  String today(int n) => l.edDueToday(n);
  String overdue(int n) => l.edDueOverdue(n);
  String done(int n) => l.edDueDone(n);
  String remindLabel(int minutes) => switch (minutes) { 0 => l.edDueRemindOnTime, 60 => l.edDueRemindHour, _ => l.edDueRemindMinutes(minutes) };
  String rowLabel({required String title, required String due, required String state, String? remind}) => remind == null ? l.edDueRowLabel(title, due, state) : l.edDueRowLabelRemind(title, due, state, remind);
}

extension NoteCheckDueStringsContext on BuildContext {
  NoteCheckDueStrings get edDue => NoteCheckDueStrings(l10n);
}
