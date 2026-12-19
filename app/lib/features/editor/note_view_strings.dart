import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Chuỗi của tìm trong ghi chú (SCR-NOTE-FIND) và gập/mở mục (SCR-NOTE-COLLAPSE) theo ngôn ngữ đang chọn.
class NoteViewStrings {
  const NoteViewStrings(this.l);
  final AppLocalizations l;

  String get back => l.edViewBack;
  String get loadError => l.edViewLoadError;
  String get retry => l.edViewRetry;
  String get findChip => l.edViewFindChip;
  String get findHint => l.edViewFindHint;
  String get none => l.edViewNone;
  String get prev => l.edViewPrev;
  String get next => l.edViewNext;
  String get matchCase => l.edViewMatchCase;
  String get clear => l.edViewClear;
  String get findEmptyDoc => l.edViewFindEmptyDoc;
  String get collapseChip => l.edViewCollapseChip;
  String get collapseTitle => l.edViewCollapseTitle;
  String get expandAll => l.edViewExpandAll;
  String get collapseAll => l.edViewCollapseAll;
  String get collapseNote => l.edViewCollapseNote;
  String get noSectionsTitle => l.edViewNoSectionsTitle;
  String get noSectionsText => l.edViewNoSectionsText;
  String count(int index, int total) => '${index + 1}/$total';
  String countLabel(int index, int total) => l.edViewCountLabel(index + 1, total);
  String hidden(int n) => l.edViewHidden(n);
  String sectionLabel(String title, bool open) => open ? l.edViewCollapseSection(title) : l.edViewExpandSection(title);
}

extension NoteViewStringsContext on BuildContext {
  NoteViewStrings get edView => NoteViewStrings(l10n);
}
