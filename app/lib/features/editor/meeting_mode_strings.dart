import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Chuỗi của chế độ họp (SCR-EVN-MEETING) và chữ thành sự kiện (SCR-NOTE-TOEVENT) theo ngôn ngữ đang chọn.
class MeetingModeStrings {
  const MeetingModeStrings(this.l);
  final AppLocalizations l;

  String get title => l.edMeetTitle;
  String get back => l.edMeetBack;
  String get finish => l.edMeetFinish;
  String get offline => l.edMeetOffline;
  String get viewerNotice => l.edMeetViewerNotice;
  String get decision => l.edMeetDecision;
  String get addTask => l.edMeetAddTask;
  String get next => l.edMeetNext;
  String get finishMeeting => l.edMeetFinishMeeting;
  String get pause => l.edMeetPause;
  String get resume => l.edMeetResume;
  String get paused => l.edMeetPaused;
  String get decisionTitle => l.edMeetDecisionTitle;
  String get decisionHint => l.edMeetDecisionHint;
  String get decisionField => l.edMeetDecisionField;
  String get record => l.edMeetRecord;
  String get cancel => l.edMeetCancel;
  String get taskTitle => l.edMeetTaskTitle;
  String get taskHint => l.edMeetTaskHint;
  String get taskField => l.edMeetTaskField;
  String get assignTo => l.edMeetAssignTo;
  String get nobody => l.edMeetNobody;
  String get due => l.edMeetDue;
  String get noDue => l.edMeetNoDue;
  String get today => l.edMeetToday;
  String get tomorrow => l.edMeetTomorrow;
  String get inAWeek => l.edMeetInAWeek;
  String get summaryTitle => l.edMeetSummaryTitle;
  String get share => l.edMeetShare;
  String get saveToNote => l.edMeetSaveToNote;
  String get savedToNote => l.edMeetSavedToNote;
  String get done => l.edMeetDone;
  String get exitTitle => l.edMeetExitTitle;
  String get exitBody => l.edMeetExitBody;
  String get stay => l.edMeetStay;
  String get leave => l.edMeetLeave;
  String get loadError => l.edMeetLoadError;
  String get retry => l.edMeetRetry;
  String get copied => l.edMeetCopied;
  String get decisionSaved => l.edMeetDecisionSaved;
  String get taskSaved => l.edMeetTaskSaved;
  String get agenda => l.edMeetAgenda;
  String get toEventTitle => l.edMeetToEventTitle;
  String get toEventOffline => l.edMeetToEventOffline;
  String get toEventHint => l.edMeetToEventHint;
  String get toEventViewer => l.edMeetToEventViewer;
  String get noMatch => l.edMeetNoMatch;
  String get found => l.edMeetFound;
  String get sheetTitle => l.edMeetSheetTitle;
  String get eventName => l.edMeetEventName;
  String get duration => l.edMeetDuration;
  String get color => l.edMeetColor;
  String get skip => l.edMeetSkip;
  String get create => l.edMeetCreate;
  String get askTime => l.edMeetAskTime;
  String get noTimeNote => l.edMeetNoTimeNote;
  String get view => l.edMeetView;
  String get savedOffline => l.edMeetSavedOffline;
  String get emptyName => l.edMeetEmptyName;
  String itemOf(int i, int n) => l.edMeetItemOf(i, n);
  String planned(int minutes) => l.edMeetPlanned(minutes);
  String over(String clock) => l.edMeetOver(clock);
  String counts(int d, int t) => l.edMeetCounts(d, t);
  String assigneeChip(String name) => l.edMeetAssigneeChip(name);

  /// `m:ss` (phút có thể lớn hơn 59).
  static String clock(Duration d) {
    final s = d.inSeconds;
    return '${s ~/ 60}:${(s % 60).toString().padLeft(2, '0')}';
  }

  String createdEvent(String title) => l.edMeetCreatedEvent(title);
  String hitLabel(String text) => l.edMeetHitLabel(text);
  String minutes(int m) => m == 60 ? l.edMeetMinutes1h : m % 60 == 0 ? l.edMeetMinutesHours(m ~/ 60) : l.edMeetMinutesMin(m);
}

extension MeetingModeStringsContext on BuildContext {
  MeetingModeStrings get edMeet => MeetingModeStrings(l10n);
}
