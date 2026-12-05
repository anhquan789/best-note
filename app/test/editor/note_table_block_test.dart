import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/note_table.dart';
import 'package:best_note/features/editor/note_table_block.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

/// Bảng độc lập: giữ trạng thái trong test để kiểm toàn bộ luồng thêm/xóa/sửa ô như trong trình soạn thảo.
class _Host extends StatefulWidget {
  const _Host({required this.log, this.canEdit = true, this.initial});
  final List<String> log;
  final bool canEdit;
  final TableCells? initial;
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late TableCells cells = widget.initial ?? newTable();
  var header = true;

  void replace(TableCells next) => setState(() => cells = next);

  bool apply(TableCells? next) {
    if (next == null) return false;
    setState(() => cells = next);
    return true;
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: SingleChildScrollView(
          child: NoteTableBlock(
            cells: cells,
            headerRow: header,
            canEdit: widget.canEdit,
            onCell: (r, c, v) {
              widget.log.add('cell $r,$c=$v');
              setState(() => cells = setCell(cells, r, c, v));
            },
            onAddRow: (at) => apply(addRow(cells, at)),
            onAddCol: (at) => apply(addCol(cells, at)),
            onDeleteRow: (at) => apply(deleteRow(cells, at)),
            onDeleteCol: (at) => apply(deleteCol(cells, at)),
            onHeader: (h) => setState(() => header = h),
            onDeleteTable: () => widget.log.add('delete table'),
            onNotice: (m) => widget.log.add('notice $m'),
          ),
        ),
      );
}

Future<List<String>> pump(WidgetTester tester, {bool canEdit = true, TableCells? initial, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final log = <String>[];
  await tester.pumpWidget(MaterialApp(
    theme: buildTheme(Brightness.light),
    builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    home: _Host(log: log, canEdit: canEdit, initial: initial),
  ));
  await tester.pump();
  return log;
}

/// Thanh chip cuộn ngang nên các chip cuối có thể ngoài màn hình hẹp: cuộn tới rồi chạm.
Future<void> tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pump();
  await tester.tap(find.byKey(Key(key)));
  await tester.pump();
}

String size(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('table-size'))).data!;

/// SCR-NOTE-TABLE: khối bảng trong ghi chú.
void main() {
  testWidgets('hiện lưới 3 × 3 và kích thước "3 hàng × 3 cột"', (tester) async {
    await pump(tester);
    expect(find.byType(TextField), findsNWidgets(9));
    expect(size(tester), '3 hàng × 3 cột');
  });

  testWidgets('gõ vào ô báo đúng hàng, cột và giá trị', (tester) async {
    final log = await pump(tester);
    await tester.enterText(find.byKey(const Key('cell-1-2')), '45.000');
    expect(log, ['cell 1,2=45.000']);
  });

  testWidgets('thêm hàng/cột chèn SAU ô đang chọn và chuyển chọn sang ô mới', (tester) async {
    final log = await pump(tester, initial: [
      ['a', 'b'],
      ['c', 'd'],
    ]);
    await tester.tap(find.byKey(const Key('cell-0-0')));
    await tester.pump();
    await tapKey(tester, 'table-add-row');
    expect(size(tester), '3 hàng × 2 cột');
    expect(tester.widget<TextField>(find.byKey(const Key('cell-2-0'))).controller!.text, 'c', reason: 'hàng mới nằm ngay sau hàng 0');
    expect(tester.widget<TextField>(find.byKey(const Key('cell-1-0'))).controller!.text, '');
    await tapKey(tester, 'table-add-col');
    expect(size(tester), '3 hàng × 3 cột');
    expect(log, isEmpty);
  });

  testWidgets('xóa hàng và cột đang chọn; còn một hàng/cột thì báo không xóa', (tester) async {
    final log = await pump(tester, initial: [
      ['a', 'b'],
      ['c', 'd'],
    ]);
    await tester.tap(find.byKey(const Key('cell-1-1')));
    await tester.pump();
    await tapKey(tester, 'table-del-row');
    expect(size(tester), '1 hàng × 2 cột');
    await tapKey(tester, 'table-del-row');
    expect(log.last, 'notice Bảng cần ít nhất 1 hàng');
    await tapKey(tester, 'table-del-col');
    expect(size(tester), '1 hàng × 1 cột');
    await tapKey(tester, 'table-del-col');
    expect(log.last, 'notice Bảng cần ít nhất 1 cột');
  });

  testWidgets('chạm giới hạn: báo "Tối đa 20 hàng" và "Tối đa 6 cột"', (tester) async {
    final log = await pump(tester, initial: newTable(rows: tableMaxRows, cols: tableMaxCols));
    await tapKey(tester, 'table-add-row');
    expect(log.last, 'notice Tối đa 20 hàng');
    await tapKey(tester, 'table-add-col');
    expect(log.last, 'notice Tối đa 6 cột');
    expect(size(tester), '20 hàng × 6 cột');
  });

  testWidgets('chỉ đọc: ô không sửa được và không có thanh thao tác', (tester) async {
    await pump(tester, canEdit: false);
    for (final f in tester.widgetList<TextField>(find.byType(TextField))) {
      expect(f.readOnly, isTrue);
    }
    expect(find.byKey(const Key('table-add-row')), findsNothing);
    expect(find.byKey(const Key('table-options')), findsNothing);
  });

  testWidgets('tùy chọn bảng: bật/tắt hàng tiêu đề và xóa bảng', (tester) async {
    final log = await pump(tester);
    await tapKey(tester, 'table-options');
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byKey(const Key('table-header-switch'))).value, isTrue);
    await tapKey(tester, 'table-header-switch');
    expect(tester.widget<Switch>(find.byKey(const Key('table-header-switch'))).value, isFalse);
    await tester.tap(find.byKey(const Key('table-delete')));
    await tester.pumpAndSettle();
    expect(log, ['delete table']);
  });

  testWidgets('hàng đầu in đậm khi là hàng tiêu đề', (tester) async {
    await pump(tester);
    expect(tester.widget<TextField>(find.byKey(const Key('cell-0-0'))).style!.fontWeight, FontWeight.w800);
    expect(tester.widget<TextField>(find.byKey(const Key('cell-1-0'))).style!.fontWeight, FontWeight.w400);
  });

  testWidgets('trợ năng: mỗi ô có nhãn "Hàng r, cột c" và bảng có nhãn kích thước', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    expect(find.bySemanticsLabel('Hàng 2, cột 3'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('^Bảng 3 hàng 3 cột')), findsOneWidget);
    h.dispose();
  });

  testWidgets('bảng rộng cuộn ngang, ở 200% chữ không lỗi tràn', (tester) async {
    await pump(tester, scale: 2, initial: newTable(rows: 4, cols: tableMaxCols));
    expect(tester.takeException(), isNull);
  });

  testWidgets('bảng thay đổi từ ngoài (ví dụ gộp xung đột) cập nhật chữ trong ô', (tester) async {
    await pump(tester, initial: [
      ['a'],
    ]);
    final host = tester.state<_HostState>(find.byType(_Host));
    host.replace([
      ['mới'],
    ]);
    await tester.pump();
    expect(tester.widget<TextField>(find.byKey(const Key('cell-0-0'))).controller!.text, 'mới');
  });
}
