import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Chuỗi của ghi chú thuộc sự kiện (SCR-EVN-NOTE, SCR-EVN-ACCESS, SCR-EVN-OFFLINE) theo ngôn ngữ đang chọn.
class EventNoteStrings {
  const EventNoteStrings(this.l);
  final AppLocalizations l;

  String get badge => l.edEvnBadge;
  String get openEvent => l.edEvnOpenEvent;
  String get whoCanView => l.edEvnWhoCanView;
  String get series => l.edEvnSeries;
  String get accessTitle => l.edEvnAccessTitle;
  String get accessBack => l.edEvnAccessBack;
  String get accessIntro => l.edEvnAccessIntro;
  String get accessNote => l.edEvnAccessNote;
  String get accessNotMember => l.edEvnAccessNotMember;
  String get me => l.edEvnMe;
  String get inEvent => l.edEvnInEvent;
  String get canView => l.edEvnCanView;
  String get canComment => l.edEvnCanComment;
  String get canEdit => l.edEvnCanEdit;
  String get loadError => l.edEvnLoadError;
  String get retry => l.edEvnRetry;
  String get noMembers => l.edEvnNoMembers;
  String get none => l.edEvnNone;
  String get offlineTitle => l.edEvnOfflineTitle;
  String get offlineText => l.edEvnOfflineText;
  String get offlineAction => l.edEvnOfflineAction;
  String get offlineBack => l.edEvnOfflineBack;
  String ordinal(int n) => l.edEvnOrdinal(n);
  String attendees(int n) => n == 0 ? l.edEvnAttendeesNone : l.edEvnAttendees(n);
  String rowLabel(String name, String role, String perms) => l.edEvnRowLabel(name, role, perms);
}

extension EventNoteStringsContext on BuildContext {
  EventNoteStrings get edEvn => EventNoteStrings(l10n);
}
