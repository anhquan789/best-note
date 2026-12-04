import 'package:flutter/material.dart';

import '../../core/theme/tokens.dart';
import '../../core/utils/note_table.dart';
import '../../core/widgets/app_icon.dart';
import '../../core/widgets/app_widgets.dart';
import '../../core/widgets/sheet_parts.dart';
import 'note_format_strings.dart';

/// SCR-NOTE-TABLE (Gói WP-04, lát 1) — bảng trong ghi chú: lưới ô sửa trực tiếp (cuộn ngang khi rộng), thanh chip thêm/xóa hàng cột
/// (chèn SAU ô đang chọn), tùy chọn bảng (hàng đầu là tiêu đề, xóa bảng). Thao tác bị giới hạn chạm trần thì báo qua [onNotice].
/// Chỉ đọc (không [canEdit]): ô không sửa được, không có thanh thao tác.
class NoteTableBlock extends StatefulWidget {
  const NoteTableBlock({
    super.key,
    required this.cells,
    required this.headerRow,
    required this.canEdit,
    required this.onCell,
    required this.onAddRow,
    required this.onAddCol,
    required this.onDeleteRow,
    required this.onDeleteCol,
    required this.onHeader,
    required this.onDeleteTable,
    required this.onNotice,
    this.onFocusCell,
  });
  final TableCells cells;
  final bool headerRow, canEdit;
  final void Function(int row, int col, String value) onCell;

  /// Trả true khi áp dụng được; false khi chạm giới hạn (bảng không đổi).
  final bool Function(int after) onAddRow, onAddCol, onDeleteRow, onDeleteCol;
  final ValueChanged<bool> onHeader;
  final VoidCallback onDeleteTable;
  final ValueChanged<String> onNotice;

  /// Báo khối bảng đang được chọn (để thanh công cụ của trình soạn thảo biết khối nào đang chọn).
  final VoidCallback? onFocusCell;

  /// Bề rộng tối thiểu một cột (token).
  static const cellWidth = AppTokens.touchLg * 2;

  @override
  State<NoteTableBlock> createState() => _NoteTableBlockState();
}

class _NoteTableBlockState extends State<NoteTableBlock> {
  final _ctrls = <String, TextEditingController>{};
  var _r = 0, _c = 0;

  @override
  void dispose() {
    for (final c in _ctrls.values) {
      c.dispose();
    }
    super.dispose();
  }

  TextEditingController _ctrl(int r, int c) {
    final ctrl = _ctrls.putIfAbsent('$r:$c', () => TextEditingController(text: widget.cells[r][c]));
    if (ctrl.text != widget.cells[r][c]) ctrl.text = widget.cells[r][c];
    return ctrl;
  }

  int get _rows => widget.cells.length;
  int get _cols => widget.cells.isEmpty ? 0 : widget.cells.first.length;

  void _select(int r, int c) {
    if (r == _r && c == _c) return;
    setState(() {
      _r = r;
      _c = c;
    });
  }

  @override
  void didUpdateWidget(NoteTableBlock old) {
    super.didUpdateWidget(old);
    // Kích thước đổi (thêm/xóa hàng cột): bỏ bộ điều khiển cũ vì ô đã dịch chỗ; kẹp ô đang chọn vào bảng mới.
    if (old.cells.length != _rows || (old.cells.isNotEmpty && old.cells.first.length != _cols)) {
      for (final c in _ctrls.values) {
        c.dispose();
      }
      _ctrls.clear();
    }
    _r = _r.clamp(0, _rows - 1);
    _c = _c.clamp(0, _cols - 1);
  }

  void _run(bool Function(int) op, int at, String limitMsg, {bool moveSelection = false, int dr = 0, int dc = 0}) {
    if (!op(at)) {
      widget.onNotice(limitMsg);
      return;
    }
    if (moveSelection) {
      setState(() {
        _r += dr;
        _c += dc;
      });
    }
  }

  Future<void> _options() async {
    await showEventSheet<void>(
      context,
      (_) => _TableOptionsSheet(
        header: widget.headerRow,
        onHeader: widget.onHeader,
        onDelete: () {
          Navigator.of(context).pop();
          widget.onDeleteTable();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    Widget chip(Key k, String icon, String text, String label, VoidCallback tap, {bool warn = false}) => Semantics(
          button: true,
          label: label,
          excludeSemantics: true,
          child: GestureDetector(
            key: k,
            behavior: HitTestBehavior.opaque,
            onTap: tap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: AppTokens.touchMin),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.s3),
                decoration: BoxDecoration(color: t.surface2, borderRadius: BorderRadius.circular(AppTokens.rPill)),
                child: Row(mainAxisSize: MainAxisSize.min, children: [AppIcon.sm(icon, color: warn ? t.danger : t.ink2), const SizedBox(width: AppTokens.s1), Text(text, style: ts(warn ? t.danger : t.ink2, AppTokens.tSm, w: FontWeight.w600))]),
              ),
            ),
          ),
        );

    final rows = <TableRow>[
      for (var r = 0; r < _rows; r++)
        TableRow(children: [
          for (var c = 0; c < _cols; c++)
            Container(
              decoration: BoxDecoration(
                color: widget.headerRow && r == 0 ? t.surface2 : null,
                border: r == _r && c == _c && widget.canEdit ? Border.all(color: t.primary, width: AppTokens.strokeStrong) : null,
              ),
              padding: const EdgeInsets.all(AppTokens.s3),
              constraints: const BoxConstraints(minHeight: AppTokens.touch),
              child: Semantics(
                label: NoteFormatStrings.cellLabel(r + 1, c + 1),
                textField: true,
                child: TextField(
                  key: Key('cell-$r-$c'),
                  controller: _ctrl(r, c),
                  readOnly: !widget.canEdit,
                  maxLines: null,
                  onTap: () {
                    _select(r, c);
                    widget.onFocusCell?.call();
                  },
                  onChanged: (v) => widget.onCell(r, c, v),
                  style: ts(t.ink, AppTokens.tBody, w: widget.headerRow && r == 0 ? FontWeight.w800 : FontWeight.w400, h: 1.4),
                  decoration: const InputDecoration.collapsed(hintText: ''),
                ),
              ),
            ),
        ]),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppTokens.s2),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Semantics(
          container: true,
          label: NoteFormatStrings.tableLabel(_rows, _cols),
          child: Container(
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppTokens.rMd), border: Border.all(color: t.line), color: t.surface),
            clipBehavior: Clip.antiAlias,
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Table(
                defaultColumnWidth: const FixedColumnWidth(NoteTableBlock.cellWidth),
                border: TableBorder.all(color: t.line),
                children: rows,
              ),
            ),
          ),
        ),
        const SizedBox(height: AppTokens.s1),
        Text(NoteFormatStrings.size(_rows, _cols), key: const Key('table-size'), style: ts(t.ink3, AppTokens.tXs)),
        if (widget.canEdit)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(children: [
              chip(const Key('table-add-row'), 'plus', NoteFormatStrings.addRow, NoteFormatStrings.addRowLabel, () => _run(widget.onAddRow, _r, NoteFormatStrings.maxRows, moveSelection: true, dr: 1)),
              const SizedBox(width: AppTokens.s2),
              chip(const Key('table-add-col'), 'plus', NoteFormatStrings.addCol, NoteFormatStrings.addColLabel, () => _run(widget.onAddCol, _c, NoteFormatStrings.maxCols, moveSelection: true, dc: 1)),
              const SizedBox(width: AppTokens.s2),
              chip(const Key('table-del-row'), 'trash', NoteFormatStrings.delRow, NoteFormatStrings.delRow, () => _run(widget.onDeleteRow, _r, NoteFormatStrings.minRows), warn: true),
              const SizedBox(width: AppTokens.s2),
              chip(const Key('table-del-col'), 'trash', NoteFormatStrings.delCol, NoteFormatStrings.delCol, () => _run(widget.onDeleteCol, _c, NoteFormatStrings.minCols), warn: true),
              const SizedBox(width: AppTokens.s2),
              Semantics(
                button: true,
                label: NoteFormatStrings.options,
                excludeSemantics: true,
                child: GestureDetector(
                  key: const Key('table-options'),
                  behavior: HitTestBehavior.opaque,
                  onTap: _options,
                  child: SizedBox(width: AppTokens.touchMin, height: AppTokens.touchMin, child: Center(child: AppIcon('more_v', color: t.ink2))),
                ),
              ),
            ]),
          ),
        if (widget.canEdit) Padding(padding: const EdgeInsets.only(top: AppTokens.s1), child: Text(NoteFormatStrings.tableHint, style: ts(t.ink3, AppTokens.tXs, h: 1.45))),
      ]),
    );
  }
}

class _TableOptionsSheet extends StatefulWidget {
  const _TableOptionsSheet({required this.header, required this.onHeader, required this.onDelete});
  final bool header;
  final ValueChanged<bool> onHeader;
  final VoidCallback onDelete;

  @override
  State<_TableOptionsSheet> createState() => _TableOptionsSheetState();
}

class _TableOptionsSheetState extends State<_TableOptionsSheet> {
  late bool _header = widget.header;

  @override
  Widget build(BuildContext context) {
    final t = context.tokens;
    return SheetFrame(
      title: NoteFormatStrings.options,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppTokens.touchLg),
          child: Row(children: [
            Expanded(child: Text(NoteFormatStrings.headerRow, style: ts(t.ink, AppTokens.tBody, w: FontWeight.w700))),
            Switch(
              key: const Key('table-header-switch'),
              value: _header,
              onChanged: (v) {
                setState(() => _header = v);
                widget.onHeader(v);
              },
              activeTrackColor: t.primary,
              activeThumbColor: t.primaryInk,
              inactiveTrackColor: t.surface3,
              inactiveThumbColor: t.ink3,
            ),
          ]),
        ),
        const SizedBox(height: AppTokens.s3),
        PillButton(key: const Key('table-delete'), label: NoteFormatStrings.deleteTable, kind: BtnKind.dangerSoft, leading: 'trash', onTap: widget.onDelete),
      ]),
      actions: PillButton(key: const Key('table-options-close'), label: NoteFormatStrings.close, kind: BtnKind.tonal, onTap: () => Navigator.of(context).pop()),
    );
  }
}
