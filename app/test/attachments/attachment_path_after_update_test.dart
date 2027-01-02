import 'dart:io';

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_attachments_repository.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/storage/attachment_files.dart';
import 'package:best_note/data/storage/attachment_references.dart';
import 'package:best_note/features/attachments/note_images_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

import '../support/wait_until.dart';
import '../data/db/db_helper.dart';

/// Q346: iOS đổi thư mục chứa app sau khi cập nhật/khôi phục máy; bản ghi cũ lưu đường dẫn tuyệt đối nên phải tìm tệp theo TÊN trong kho hiện tại.
void main() {
  late Directory docs, store;
  const stale = '/var/mobile/Containers/Data/Application/OLD-UUID/Documents/attachments';

  // 1x1 PNG
  final png = [
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x48, 0x44, 0x52, 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01, 0x08, 0x06, 0x00, 0x00, 0x00, 0x1F, 0x15, 0xC4, 0x89, 0x00, 0x00, 0x00, 0x0D, 0x49, 0x44, 0x41, 0x54, 0x78, 0x9C, 0x63, 0xF8, 0xFF, 0xFF, 0x3F, 0x00, 0x05, 0xFE, 0x02, 0xFE, 0xA7, 0x35, 0x81, 0x84, 0x00, 0x00, 0x00, 0x00, 0x49, 0x45, 0x4E, 0x44, 0xAE, 0x42, 0x60, 0x82
  ];

  setUp(() {
    docs = Directory.systemTemp.createTempSync('att_path_');
    store = Directory(p.join(docs.path, 'attachments'))..createSync();
    addTearDown(() => docs.deleteSync(recursive: true));
  });

  File put(String name) => File(p.join(store.path, name))..writeAsBytesSync(png);

  group('resolveAttachmentPath', () {
    test('đường dẫn còn đúng thì dùng nguyên', () {
      final f = put('u1_a.png');
      expect(resolveAttachmentPath(f.path, store), f.path);
    });

    test('thư mục app đã đổi: tìm theo tên trong kho hiện tại', () {
      final f = put('u1_a.png');
      expect(resolveAttachmentPath('$stale/u1_a.png', store), f.path);
    });

    test('không thấy ở đâu / đường dẫn rỗng: trả nguyên (để nơi gọi coi như không có tệp)', () {
      expect(resolveAttachmentPath('$stale/khong-co.png', store), '$stale/khong-co.png');
      expect(resolveAttachmentPath('', store), '');
    });
  });

  testWidgets('đổi thư mục tài liệu rồi mở lại: ảnh vẫn hiện', (tester) async {
    put('u1_a.png');
    final a = NoteAttachment(id: 'a1', noteId: 'n1', name: 'a.png', sizeBytes: 10, addedBy: 'u', addedAt: DateTime.utc(2026), localPath: '$stale/u1_a.png');
    await tester.pumpWidget(ProviderScope(
      overrides: [attachmentStoreDirProvider.overrideWithValue(() async => store)],
      child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: AttachmentImage(a: a, color: Colors.red))),
    ));
    final moved = p.join(store.path, 'u1_a.png');
    bool shown() {
      final f = find.byType(Image).evaluate();
      return f.length == 1 && ((f.single.widget as Image).image as FileImage).file.path == moved;
    }
    await pumpUntil(tester, () async => shown(), rounds: 1, real: const Duration(milliseconds: 20), frame: const Duration(milliseconds: 20));
    final img = tester.widget<Image>(find.byType(Image));
    expect((img.image as FileImage).file.path, moved);
  });

  testWidgets('đường dẫn còn đúng: ảnh hiện ngay ở khung đầu, không nháy ô trống', (tester) async {
    final f = put('u1_a.png');
    final a = NoteAttachment(id: 'a1', noteId: 'n1', name: 'a.png', sizeBytes: 10, addedBy: 'u', addedAt: DateTime.utc(2026), localPath: f.path);
    await tester.pumpWidget(ProviderScope(
      overrides: [attachmentStoreDirProvider.overrideWithValue(() async => store)],
      child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: AttachmentImage(a: a, color: Colors.red))),
    ));
    expect(find.byType(Image), findsOneWidget);
  });

  group('gỡ sau khi đổi thư mục', () {
    late AppDatabase db;
    DriftAttachmentsRepository repo() => DriftAttachmentsRepository(db,
        now: () => t0, actorId: () => 'u1', newId: () => 'x', removeFiles: (paths) => deleteUnreferencedFiles(() async => docs, paths));

    setUp(() async {
      db = memoryDb();
      await db.notes.insert(note('n1'));
    });

    NoteAttachment row(String id, String path) => NoteAttachment(id: id, noteId: 'n1', name: '$id.png', sizeBytes: 10, addedBy: 'u', addedAt: t0, localPath: path);

    test('bản ghi lưu đường dẫn cũ: gỡ vẫn xóa đúng tệp trong kho hiện tại', () async {
      final f = put('u1_a.png');
      await db.attachments.insert(row('a1', '$stale/u1_a.png'));
      await repo().remove('a1');
      expect(f.existsSync(), isFalse);
    });

    test('tệp đang dùng (một cơ sở dữ liệu khác trên máy còn trỏ tới, đường dẫn cũ khác): không bị xóa nhầm', () async {
      final f = put('u1_a.png');
      final other = AppDatabase(NativeDatabase(File(p.join(docs.path, 'best_note_other.sqlite'))), workspaceId: 'p_o');
      await other.customStatement('PRAGMA foreign_keys = OFF');
      await other.attachments.insert(row('b1', '/khac/OLD2/attachments/u1_a.png'));
      await other.close();
      await deleteUnreferencedFiles(() async => docs, ['$stale/u1_a.png']);
      expect(f.existsSync(), isTrue);
    });
  });
}
