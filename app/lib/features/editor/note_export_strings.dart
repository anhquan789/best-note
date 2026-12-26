import '../../l10n/formats.dart';
import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Chuỗi của Xuất ghi chú (SCR-NOTE-EXPORT) theo ngôn ngữ đang chọn.
class NoteExportStrings {
  const NoteExportStrings(this.l);
  final AppLocalizations l;

  String get chip => l.edExpChip;
  String get back => l.edExpBack;
  String get title => l.edExpTitle;
  String get loadError => l.edExpLoadError;
  String get retry => l.edExpRetry;
  String get format => l.edExpFormat;
  String get markdown => l.edExpMarkdown;
  String get text => l.edExpText;
  String get pdf => l.edExpPdf;
  String get pdfUnavailable => l.edExpPdfUnavailable;
  String get offlineOk => l.edExpOfflineOk;
  String get notIncluded => l.edExpNotIncluded;
  String get create => l.edExpCreate;
  String get creating => l.edExpCreating;
  String get done => l.edExpDone;
  String get share => l.edExpShare;
  String get shareUnavailable => l.edExpShareUnavailable;
  String get shared => l.edExpShared;
  String get shareFailed => l.edExpShareFailed;
  String get again => l.edExpAgain;
  String get previewTitle => l.edExpPreviewTitle;
  String get untitled => l.edExpUntitled;
  String size(int bytes) => formatByteSize(l.localeName, bytes);
  String fileInfo(String name, int bytes) => '$name · ${size(bytes)}';
}

extension NoteExportStringsContext on BuildContext {
  NoteExportStrings get edExp => NoteExportStrings(l10n);
}
