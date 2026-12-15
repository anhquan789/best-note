import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/share_origin.dart';
import 'package:best_note/data/export/local_note_file_sink.dart';
import 'package:best_note/data/export/note_export.dart';
import 'package:best_note/data/fake/fake_file_share_gateway.dart';
import 'package:best_note/data/fake/fake_note_file_sink.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/features/settings/export_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../settings_prefs/support.dart';
import '../support/test_fonts.dart';

ExportedNote note() => ExportedNote(fileName: 'a.md', bytes: Uint8List.fromList(utf8.encode('x')), mimeType: 'text/markdown');

/// Q153: bảng chia sẻ trên iPad là popover nên cần hình chữ nhật của nút bấm (sharePositionOrigin).
void main() {
  setUpAll(loadTestFonts);

  group('LocalNoteFileSink truyền hình chữ nhật', () {
    late Directory dir;
    setUp(() => dir = Directory.systemTemp.createTempSync('origin_test'));
    tearDown(() => dir.deleteSync(recursive: true));

    test('có origin thì cổng nhận đúng origin', () async {
      final gw = FakeFileShareGateway();
      await LocalNoteFileSink(gw, tempDir: () async => dir).share(note(), origin: const Rect.fromLTWH(10, 20, 100, 40));
      expect(gw.shares.single.origin, const Rect.fromLTWH(10, 20, 100, 40));
    });
    test('không có origin thì cổng nhận null (dùng mặc định của nền tảng)', () async {
      final gw = FakeFileShareGateway();
      await LocalNoteFileSink(gw, tempDir: () async => dir).share(note());
      expect(gw.shares.single.origin, isNull);
    });
  });

  group('shareOriginOf', () {
    testWidgets('trả hình chữ nhật của widget theo toạ độ màn hình; chưa dựng thì null', (tester) async {
      await tester.pumpWidget(MaterialApp(
        home: Align(
          alignment: Alignment.topLeft,
          child: Padding(
            padding: const EdgeInsets.only(left: 30, top: 50),
            child: Builder(builder: (ctx) => SizedBox(key: const Key('btn'), width: 120, height: 44, child: GestureDetector(onTap: () => shareOriginOf(ctx)))),
          ),
        ),
      ));
      final ctx = tester.element(find.byKey(const Key('btn')));
      expect(shareOriginOf(ctx), const Rect.fromLTWH(30, 50, 120, 44));
      expect(shareOriginOf(null), isNull);
    });
  });

  testWidgets('màn Xuất không gian: bấm chia sẻ truyền hình chữ nhật của nút', (tester) async {
    final sink = FakeNoteFileSink();
    await openPage(tester, const ExportPage(), overrides: [
      workspaceArchiveRunnerProvider.overrideWithValue((i, f) async => ExportedNote(fileName: 'a.zip', bytes: Uint8List(8), mimeType: 'application/zip')),
      noteFileSinkProvider.overrideWithValue(sink),
    ]);
    await tapKey(tester, 'export-create');
    await tester.pump(const Duration(milliseconds: 100));
    await tapKey(tester, 'export-share');
    final r = tester.getRect(find.byKey(const Key('export-share')));
    expect(sink.origins.single, isNotNull);
    expect(sink.origins.single!.overlaps(r), isTrue);
    expect(sink.origins.single!.width, greaterThan(0));
  });
}
