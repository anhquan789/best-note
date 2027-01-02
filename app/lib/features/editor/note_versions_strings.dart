import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Chuỗi của Lịch sử phiên bản (SCR-VER-LIST), Xem phiên bản (SCR-VER-VIEW), Khôi phục, Đặt tên, So sánh và Dòng thời gian theo ngôn ngữ đang chọn.
class NoteVersionsStrings {
  const NoteVersionsStrings(this.l);
  final AppLocalizations l;

  String get chip => l.edVerChip;
  String get back => l.edVerBack;
  String get retry => l.edVerRetry;
  String get listTitle => l.edVerListTitle;
  String get loadError => l.edVerLoadError;
  String get loadErrorText => l.edVerLoadErrorText;
  String get current => l.edVerCurrent;
  String get first => l.edVerFirst;
  String get noChange => l.edVerNoChange;
  String get viewOnlyNote => l.edVerViewOnlyNote;
  String get unknownAuthor => l.edVerUnknownAuthor;
  String get viewTitle => l.edVerViewTitle;
  String get tabContent => l.edVerTabContent;
  String get tabDiff => l.edVerTabDiff;
  String get oldBanner => l.edVerOldBanner;
  String get currentBanner => l.edVerCurrentBanner;
  String get viewerNote => l.edVerViewerNote;
  String get restore => l.edVerRestore;
  String get notFoundTitle => l.edVerNotFoundTitle;
  String get notFoundText => l.edVerNotFoundText;
  String get toHistory => l.edVerToHistory;
  String get untitled => l.edVerUntitled;
  String get emptyBlock => l.edVerEmptyBlock;
  String get tableBlock => l.edVerTableBlock;
  String get diffNone => l.edVerDiffNone;
  String get diffTitleChanged => l.edVerDiffTitleChanged;
  String get kindChanged => l.edVerKindChanged;
  String get doneChanged => l.edVerDoneChanged;
  String get reordered => l.edVerReordered;
  String get restoreTitle => l.edVerRestoreTitle;
  String get restoreHeadline => l.edVerRestoreHeadline;
  String get restoreSafe => l.edVerRestoreSafe;
  String get cardCurrent => l.edVerCardCurrent;
  String get cardSource => l.edVerCardSource;
  String get cardNew => l.edVerCardNew;
  String get needsNetwork => l.edVerNeedsNetwork;
  String get alreadyCurrent => l.edVerAlreadyCurrent;
  String get forbidden => l.edVerForbidden;
  String get cancel => l.edVerCancel;
  String get confirm => l.edVerConfirm;
  String get busy => l.edVerBusy;
  String get close => l.edVerClose;
  String get failed => l.edVerFailed;
  String get doneTitle => l.edVerDoneTitle;
  String get toNote => l.edVerToNote;
  String get seeHistory => l.edVerSeeHistory;
  String get compareChip => l.edVerCompareChip;
  String get scrubChip => l.edVerScrubChip;
  String get info => l.edVerInfo;
  String get filterAll => l.edVerFilterAll;
  String get filterNamed => l.edVerFilterNamed;
  String get namedEmpty => l.edVerNamedEmpty;
  String get menuOptions => l.edVerMenuOptions;
  String get menuView => l.edVerMenuView;
  String get menuCompare => l.edVerMenuCompare;
  String get notNamed => l.edVerNotNamed;
  String get nameAdd => l.edVerNameAdd;
  String get nameEdit => l.edVerNameEdit;
  String get nameTitleNew => l.edVerNameTitleNew;
  String get nameTitleEdit => l.edVerNameTitleEdit;
  String get nameTitleView => l.edVerNameTitleView;
  String get nameHint => l.edVerNameHint;
  String get nameSuggest => l.edVerNameSuggest;
  String get nameSave => l.edVerNameSave;
  String get nameBusy => l.edVerNameBusy;
  String get nameRemove => l.edVerNameRemove;
  String get nameHelp => l.edVerNameHelp;
  String get nameViewerNote => l.edVerNameViewerNote;
  String get nameNeedsNetwork => l.edVerNameNeedsNetwork;
  String get nameFailed => l.edVerNameFailed;
  String get nameForbidden => l.edVerNameForbidden;
  String get compareTitle => l.edVerCompareTitle;
  String get compareModeUnified => l.edVerCompareModeUnified;
  String get compareModeColumns => l.edVerCompareModeColumns;
  String get compareFrom => l.edVerCompareFrom;
  String get compareTo => l.edVerCompareTo;
  String get comparePick => l.edVerComparePick;
  String get compareSame => l.edVerCompareSame;
  String get compareSameText => l.edVerCompareSameText;
  String get compareBefore => l.edVerCompareBefore;
  String get compareAfter => l.edVerCompareAfter;
  String get compareNeedTwo => l.edVerCompareNeedTwo;
  String get scrubTitle => l.edVerScrubTitle;
  String get scrubHint => l.edVerScrubHint;
  String get scrubOpen => l.edVerScrubOpen;
  String get scrubSingle => l.edVerScrubSingle;
  String get scrubSliderLabel => l.edVerScrubSliderLabel;
  List<String> get nameSuggestions => [l.edVerNameSuggestions1, l.edVerNameSuggestions2, l.edVerNameSuggestions3, l.edVerNameSuggestions4, l.edVerNameSuggestions5];
  String restoredFrom(String when) => l.edVerRestoredFrom(when);
  String summary({required int added, required int removed, required int changed, required bool title}) {
    final parts = [
      if (title) l.edVerSummaryTitle,
      if (added > 0) l.edVerSummaryAdded(added),
      if (removed > 0) l.edVerSummaryRemoved(removed),
      if (changed > 0) l.edVerSummaryChanged(changed),
    ];
    return parts.isEmpty ? noChange : parts.join(l.edVerSummarySep);
  }

  String rowLabel({required String when, required String author, required bool current, required String summary}) => current ? l.edVerRowLabelCurrent(when, author, summary) : l.edVerRowLabel(when, author, summary);
  String diffSummary(int added, int removed, int changed) => l.edVerDiffSummary(added, removed, changed);
  String blockAdded(String text) => l.edVerBlockAdded(text);
  String blockRemoved(String text) => l.edVerBlockRemoved(text);
  String doneHeadline(String when) => l.edVerDoneHeadline(when);
  String doneText(String when) => l.edVerDoneText(when);
  String counter(int n) => '$n/40';
  String compareSummary(int added, int removed, int changed) => l.edVerCompareSummary(added, removed, changed);
  String scrubPosition(int i, int n) => l.edVerScrubPosition(i, n);
  String scrubDelta(int d, bool first) => first ? l.edVerScrubDeltaFirst(d) : l.edVerScrubDelta(d);
}

extension NoteVersionsStringsContext on BuildContext {
  NoteVersionsStrings get edVer => NoteVersionsStrings(l10n);
}
