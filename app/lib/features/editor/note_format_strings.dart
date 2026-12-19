import '../../l10n/app_localizations.dart';
import '../../l10n/l10n.dart';
import 'package:flutter/widgets.dart';

/// Chuỗi của kiểu chữ/tô sáng (SCR-NOTE-TEXTSTYLE) và bảng trong ghi chú (SCR-NOTE-TABLE) theo ngôn ngữ đang chọn.
class NoteFormatStrings {
  const NoteFormatStrings(this.l);
  final AppLocalizations l;

  String get touchBlockFirst => l.edFmtTouchBlockFirst;
  String get styleButton => l.edFmtStyleButton;
  String get styleTitle => l.edFmtStyleTitle;
  String get styleHint => l.edFmtStyleHint;
  String get styleSection => l.edFmtStyleSection;
  String get highlightSection => l.edFmtHighlightSection;
  String get styleHeading => l.edFmtStyleHeading;
  String get styleSubheading => l.edFmtStyleSubheading;
  String get styleBody => l.edFmtStyleBody;
  String get styleMono => l.edFmtStyleMono;
  String get noHighlight => l.edFmtNoHighlight;
  String get close => l.edFmtClose;
  String get tableButton => l.edFmtTableButton;
  String get addRow => l.edFmtAddRow;
  String get addCol => l.edFmtAddCol;
  String get delRow => l.edFmtDelRow;
  String get delCol => l.edFmtDelCol;
  String get addRowLabel => l.edFmtAddRowLabel;
  String get addColLabel => l.edFmtAddColLabel;
  String get options => l.edFmtOptions;
  String get headerRow => l.edFmtHeaderRow;
  String get deleteTable => l.edFmtDeleteTable;
  String get tableHint => l.edFmtTableHint;
  String get maxRows => l.edFmtMaxRows;
  String get maxCols => l.edFmtMaxCols;
  String get minRows => l.edFmtMinRows;
  String get minCols => l.edFmtMinCols;
  List<String> get highlightNames => [l.edFmtHighlightNames1, l.edFmtHighlightNames2, l.edFmtHighlightNames3, l.edFmtHighlightNames4, l.edFmtHighlightNames5];
  String highlightLabel(int n) => l.edFmtHighlightLabel(highlightNames[n - 1]);
  String size(int rows, int cols) => l.edFmtSize(rows, cols);
  String cellLabel(int row, int col) => l.edFmtCellLabel(row, col);
  String tableLabel(int rows, int cols) => l.edFmtTableLabel(rows, cols);
}

extension NoteFormatStringsContext on BuildContext {
  NoteFormatStrings get edFmt => NoteFormatStrings(l10n);
}
