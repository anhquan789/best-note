import 'package:best_note/data/errors/err_code.dart';
import 'package:best_note/data/export/note_export.dart';
import 'package:best_note/data/export/note_file_sink.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/features/settings/export_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'dart:typed_data';

import '../settings_prefs/support.dart';
import '../support/test_fonts.dart';

class _Throwing implements NoteFileSink {
  @override
  Future<bool> share(ExportedNote file) async => throw ExportFileException(ErrCode.exportWriteFailed.msg);
}

void main() {
  setUpAll(loadTestFonts);
  testWidgets('chia sẻ gặp lỗi ghi: hiện thông báo lỗi đã dịch, không văng ngoại lệ', (tester) async {
    await openPage(tester, const ExportPage(), overrides: [
      workspaceArchiveRunnerProvider.overrideWithValue((i, f) async => ExportedNote(fileName: 'a.zip', bytes: Uint8List(1), mimeType: 'application/zip')),
      noteFileSinkProvider.overrideWithValue(_Throwing()),
    ]);
    await tapKey(tester, 'export-create');
    await tester.pump(const Duration(milliseconds: 100));
    await tapKey(tester, 'export-share');
    expect(find.text(ErrCode.exportWriteFailed.msg), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
