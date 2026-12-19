import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Chuỗi của màn Liên kết giữa ghi chú (SCR-NOTE-BACKLINK) theo ngôn ngữ đang chọn.
class NoteLinksStrings {
  const NoteLinksStrings(this.l);
  final AppLocalizations l;

  String get title => l.edLinksTitle;
  String get chip => l.edLinksChip;
  String get back => l.edLinksBack;
  String get loadError => l.edLinksLoadError;
  String get retry => l.edLinksRetry;
  String get outTitle => l.edLinksOutTitle;
  String get outEmpty => l.edLinksOutEmpty;
  String get gone => l.edLinksGone;
  String get add => l.edLinksAdd;
  String get pickTitle => l.edLinksPickTitle;
  String get pickEmpty => l.edLinksPickEmpty;
  String get added => l.edLinksAdded;
  String get addFailed => l.edLinksAddFailed;
  String get viewOnly => l.edLinksViewOnly;
  String get hint => l.edLinksHint;
  String get backEmpty => l.edLinksBackEmpty;
  String backTitle(int n) => l.edLinksBackTitle(n);
  String open(String title) => l.edLinksOpen(title);
  String goneLabel(String title) => l.edLinksGoneLabel(title);
  String backLabel(String title, String snippet) => l.edLinksBackLabel(title, snippet);
}

extension NoteLinksStringsContext on BuildContext {
  NoteLinksStrings get edLinks => NoteLinksStrings(l10n);
}
