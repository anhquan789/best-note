import 'package:flutter/widgets.dart';

import '../../data/gcal/gcal.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';

/// Chuỗi giao diện Lịch Google (chỉ đọc) theo ngôn ngữ đang chọn. Tên quyền `calendar.readonly` là mã kỹ thuật, không dịch.
class GcalStrings {
  const GcalStrings(this.l);
  final AppLocalizations l;

  String get settingsTitle => l.gcalSettingsTitle;
  String get back => l.gcalBack;
  String get readOnlyChip => l.gcalReadOnlyChip;
  String get unavailableTitle => l.gcalUnavailableTitle;
  String get unavailableText => l.gcalUnavailableText;
  String get back2 => l.gcalBack2;
  String get introTitle => l.gcalIntroTitle;
  String get introText => l.gcalIntroText;
  String get oneWay => l.gcalOneWay;
  String get stepsHead => l.gcalStepsHead;
  String get willHead => l.gcalWillHead;
  String get willNotHead => l.gcalWillNotHead;
  String get continueGoogle => l.gcalContinueGoogle;
  String get later => l.gcalLater;
  String get needNetConnect => l.gcalNeedNetConnect;
  String get needNetReconnect => l.gcalNeedNetReconnect;
  String get connectFailed => l.gcalConnectFailed;
  String get cancelledTitle => l.gcalCancelledTitle;
  String get cancelledText => l.gcalCancelledText;
  String get retry => l.gcalRetry;
  String get blockedTitle => l.gcalBlockedTitle;
  String get blockedText => l.gcalBlockedText;
  String get blockedHint => l.gcalBlockedHint;
  String get otherAccount => l.gcalOtherAccount;
  String get connectedTitle => l.gcalConnectedTitle;
  String get pickHead => l.gcalPickHead;
  String get pickHint => l.gcalPickHint;
  String get onlyMe => l.gcalOnlyMe;
  String get viewOnCalendar => l.gcalViewOnCalendar;
  String get disconnectLink => l.gcalDisconnectLink;
  String get errorScreenTitle => l.gcalErrorScreenTitle;
  String get workspaceOk => l.gcalWorkspaceOk;
  String get hideStale => l.gcalHideStale;
  String get hideStaleHint => l.gcalHideStaleHint;
  String get toCalendar => l.gcalToCalendar;
  String get reconnect => l.gcalReconnect;
  String get reconnectHint => l.gcalReconnectHint;
  String get dropIt => l.gcalDropIt;
  String get reconnectFailed => l.gcalReconnectFailed;
  String get disconnectTitle => l.gcalDisconnectTitle;
  String get notConnected => l.gcalNotConnected;
  String get notConnectedText => l.gcalNotConnectedText;
  String get whenHead => l.gcalWhenHead;
  String get offlineNote => l.gcalOfflineNote;
  String get keep => l.gcalKeep;
  String get confirmTitle => l.gcalConfirmTitle;
  String get confirmText => l.gcalConfirmText;
  String get cancel => l.gcalCancel;
  String get confirmDisconnect => l.gcalConfirmDisconnect;
  String get disconnectedToast => l.gcalDisconnectedToast;
  String get revokePendingToast => l.gcalRevokePendingToast;
  String get overlayTitle => l.gcalOverlayTitle;
  String get whoSees => l.gcalWhoSees;
  String get whoSeesText => l.gcalWhoSeesText;
  String get layerTitle => l.gcalLayerTitle;
  String get layerHint => l.gcalLayerHint;
  String get layerOff => l.gcalLayerOff;
  String get layerOffText => l.gcalLayerOffText;
  String get refresh => l.gcalRefresh;
  String get refreshVerb => l.gcalRefreshVerb;
  String get manage => l.gcalManage;
  String get emptyEvents => l.gcalEmptyEvents;
  String get staleBanner => l.gcalStaleBanner;
  String get staleHidden => l.gcalStaleHidden;
  String get overlayConnectTitle => l.gcalOverlayConnectTitle;
  String get overlayConnectText => l.gcalOverlayConnectText;
  String get connect => l.gcalConnect;
  String get detailReadOnly => l.gcalDetailReadOnly;
  String get close => l.gcalClose;
  String get allDay => l.gcalAllDay;
  String get gBadge => 'Google';
  String get scopeNote => l.gcalScopeNote(gcalScope);
  List<(String, String)> get steps => [(l.gcalStep1Title, l.gcalStep1Text), (l.gcalStep2Title, l.gcalStep2Text), (l.gcalStep3Title, l.gcalStep3Text)];
  List<String> get will => [l.gcalWill1, l.gcalWill2];
  List<String> get willNot => [l.gcalWillNot1, l.gcalWillNot2];
  List<(String, String)> get consequences => [(l.gcalCons1Title, l.gcalCons1Text), (l.gcalCons2Title, l.gcalCons2Text), (l.gcalCons3Title, l.gcalCons3Text), (l.gcalCons4Title, l.gcalCons4Text)];
  String selectedCount(int n, int total) => l.gcalSelectedCount(n, total);
  String errorTitle(GcalStatus s) => switch (s) {
    GcalStatus.expired => l.gcalErrorTitleExpired,
    GcalStatus.revoked => l.gcalErrorTitleRevoked,
    _ => l.gcalErrorTitleOther,
  };
  String errorText(GcalStatus s) => switch (s) {
    GcalStatus.expired => l.gcalErrorTextExpired,
    GcalStatus.revoked => l.gcalErrorTextRevoked,
    _ => l.gcalErrorTextOther,
  };
  String connectedSince(DateTime d) => l.gcalConnectedSince(d.day, d.month, d.year);
  List<String> get weekdays => [l.gcalWd1, l.gcalWd2, l.gcalWd3, l.gcalWd4, l.gcalWd5, l.gcalWd6, l.gcalWd7];
  String dayLabel(DateTime d) => l.gcalDayLabel(weekdays[d.weekday - 1], d.day, d.month);
  static String hm(DateTime d) => '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';
}

extension GcalContext on BuildContext {
  GcalStrings get gs => GcalStrings(l10n);
}
