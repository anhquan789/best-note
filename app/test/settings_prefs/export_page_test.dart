import 'package:flutter_riverpod/misc.dart' show Override;
import 'dart:async';
import 'dart:convert';
import 'dart:ui' show Rect;
import 'dart:typed_data';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/data/export/note_export.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/export/zip_store.dart';
import 'package:best_note/data/fake/fake_note_file_sink.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/features/settings/export_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

class Rig {
  Rig({this.noSink = false});
  final bool noSink;
  final calls = <(ExportInclude, ExportFormat)>[];
  bool fail = false;
  final sink = FakeNoteFileSink();
  List<Override> get overrides => [
        workspaceArchiveRunnerProvider.overrideWithValue((i, f) async {
          calls.add((i, f));
          if (fail) throw StateError('x');
          return ExportedNote(fileName: 'ws-2026-12-07.zip', bytes: zipStore([ArchiveFile('a.md', Uint8List.fromList(utf8.encode('x')))]), mimeType: 'application/zip');
        }),
        noteFileSinkProvider.overrideWithValue(noSink ? null : sink),
      ];
}

/// Hộp chia sẻ của hệ điều hành mở lâu (người dùng chưa chọn xong): [share] chưa trả về.
class _HeldSink extends FakeNoteFileSink {
  final gate = Completer<void>();
  var opened = 0;
  @override
  Future<bool> share(ExportedNote file, {Rect? origin}) async {
    opened++;
    await gate.future;
    return super.share(file, origin: origin);
  }
}

/// SCR-SET-EXPORT
void main() {
  setUpAll(loadTestFonts);

  testWidgets('không phải Chủ sở hữu: không có lệnh xuất', (tester) async {
    final r = Rig();
    await openPage(tester, const ExportPage(), role: WorkspaceRole.admin, overrides: r.overrides);
    expect(find.byKey(const Key('export-noperm')), findsOneWidget);
    expect(find.byKey(const Key('export-create')), findsNothing);
  });

  testWidgets('Chủ sở hữu: tạo tệp theo lựa chọn rồi lưu hoặc chia sẻ', (tester) async {
    final r = Rig();
    await openPage(tester, const ExportPage(), overrides: r.overrides);
    await tapKey(tester, 'export-fmt-both');
    await tapKey(tester, 'export-events-switch');
    await tapKey(tester, 'export-create');
    await tester.pump(const Duration(milliseconds: 100));
    expect(r.calls.single.$2, ExportFormat.both);
    expect((r.calls.single.$1.notes, r.calls.single.$1.events), (true, false));
    expect(find.text('Tệp xuất đã sẵn sàng'), findsOneWidget);
    expect(find.textContaining('ws-2026-12-07.zip'), findsOneWidget);
    await tapKey(tester, 'export-share');
    expect(r.sink.shared.single.mimeType, 'application/zip');
    expect(find.byKey(const Key('export-msg')), findsOneWidget);
  });

  testWidgets('bấm Chia sẻ hai lần khi hộp chia sẻ đang mở: chỉ mở một hộp (Q392)', (tester) async {
    final r = Rig();
    final held = _HeldSink();
    await openPage(tester, const ExportPage(), overrides: [r.overrides.first, noteFileSinkProvider.overrideWithValue(held)]);
    await tapKey(tester, 'export-create');
    await tester.pump(const Duration(milliseconds: 100));
    await tapKey(tester, 'export-share');
    await tapKey(tester, 'export-share');
    expect(held.opened, 1, reason: 'lần bấm thứ hai khi hộp chia sẻ còn mở không được mở thêm hộp');
    held.gate.complete();
    await tester.pump(const Duration(milliseconds: 100));
    expect(held.shared.length, 1);
  });

  testWidgets('xuất lại quay về biểu mẫu', (tester) async {
    final r = Rig();
    await openPage(tester, const ExportPage(), overrides: r.overrides);
    await tapKey(tester, 'export-create');
    await tapKey(tester, 'export-again');
    expect(find.byKey(const Key('export-create')), findsOneWidget);
  });

  testWidgets('lỗi khi tạo: báo lỗi, không mất lựa chọn, thử lại được', (tester) async {
    final r = Rig()..fail = true;
    await openPage(tester, const ExportPage(), overrides: r.overrides);
    await tapKey(tester, 'export-create');
    expect(find.byKey(const Key('export-error')), findsOneWidget);
    r.fail = false;
    await tapKey(tester, 'export-create');
    expect(find.text('Tệp xuất đã sẵn sàng'), findsOneWidget);
    expect(r.calls.length, 2);
  });

  testWidgets('ngoại tuyến: có ghi chú và nút tạo bị tắt', (tester) async {
    final r = Rig();
    await openPage(tester, const ExportPage(), offline: true, overrides: r.overrides);
    expect(find.byKey(const Key('export-offline')), findsOneWidget);
    await tapKey(tester, 'export-create');
    expect(r.calls, isEmpty);
  });

  testWidgets('bỏ chọn hết thì báo và không tạo được', (tester) async {
    final r = Rig();
    await openPage(tester, const ExportPage(), overrides: r.overrides);
    await tapKey(tester, 'export-notes-switch');
    await tapKey(tester, 'export-events-switch');
    expect(find.byKey(const Key('export-nothing')), findsOneWidget);
    await tapKey(tester, 'export-create');
    expect(r.calls, isEmpty);
  });

  testWidgets('bản release chưa có nơi chia sẻ: báo chưa khả dụng, không dùng bản giả', (tester) async {
    final r = Rig(noSink: true);
    await openPage(tester, const ExportPage(), overrides: r.overrides);
    await tapKey(tester, 'export-create');
    await tapKey(tester, 'export-share');
    expect(find.text('Chưa chia sẻ được tệp ở bản này.'), findsOneWidget);
  });

  testWidgets('nhắc ghi chú khóa không có nội dung; không tràn ở 200% tối', (tester) async {
    final r = Rig();
    await openPage(tester, const ExportPage(), scale: 2, b: Brightness.dark, overrides: r.overrides);
    expect(find.byKey(const Key('export-locked-note')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
