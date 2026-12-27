import 'dart:async';
import 'dart:io';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/attachment_cleanup.dart' show LocalFileRemover;
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/drift/drift_attachments_repository.dart';
import 'package:best_note/data/fake/fake_attachments_repository.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/repositories/attachments_repository.dart';
import 'package:best_note/data/repositories/file_picker_service.dart';
import 'package:best_note/data/storage/local_files.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/features/attachments/attachments_page.dart';
import 'package:best_note/features/attachments/note_images_page.dart';
import 'package:best_note/core/utils/attachment_rules.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';

class _FailOnAttachment extends OutboxRecorder {
  _FailOnAttachment(super.db) : super(now: () => t0, newOpId: () => 'bad-${DateTime.now().microsecondsSinceEpoch}');
  @override
  Future<void> record({required String entity, required String entityId, required OutboxKind kind, required Map<String, Object?> payload, required int baseRevision, Map<String, Object?>? baseDoc}) {
    if (entity == 'attachment' && (kind == OutboxKind.delete || kind == OutboxKind.create)) throw StateError('hỏng giữa chừng');
    return super.record(entity: entity, entityId: entityId, kind: kind, payload: payload, baseRevision: baseRevision);
  }
}

/// Q341: gỡ một tệp đính kèm thì tệp trong kho cũng mất (sau khi giao dịch xong), không để lại tệp mồ côi mới.
void main() {
  late AppDatabase db;
  late Directory dir;
  var ops = 0;

  File store(String name) => File('${dir.path}/$name')..writeAsStringSync('x');
  OutboxRecorder rec() => OutboxRecorder(db, now: () => t0, newOpId: () => 'op-${ops++}', localOnly: const {});
  DriftAttachmentsRepository repo({OutboxRecorder? outbox, LocalFileRemover? remover = deleteLocalFiles}) =>
      DriftAttachmentsRepository(db, now: () => t0, actorId: () => 'u1', newId: () => 'id-${ops++}', outbox: outbox ?? rec(), removeFiles: remover);
  NoteAttachment row(String id, String note, String path) => NoteAttachment(id: id, noteId: note, name: '$id.pdf', sizeBytes: 10, addedBy: 'u1', addedAt: t0, localPath: path);

  setUp(() async {
    ops = 0;
    db = memoryDb();
    dir = Directory.systemTemp.createTempSync('att_rm_');
    addTearDown(() => dir.deleteSync(recursive: true));
    await db.notes.insert(note('n1'));
    await db.notes.insert(note('n2'));
  });

  group('gỡ một tệp', () {
    test('bản ghi mất và tệp trong kho cũng mất', () async {
      final f = store('u1_a.pdf');
      await db.attachments.insert(row('a1', 'n1', f.path));
      await repo().remove('a1');
      expect(await db.attachments.byId('a1'), isNull);
      expect(f.existsSync(), isFalse);
    });

    test('giao dịch lỗi: bản ghi còn và tệp còn', () async {
      final f = store('u1_a.pdf');
      await db.attachments.insert(row('a1', 'n1', f.path));
      await expectLater(repo(outbox: _FailOnAttachment(db)).remove('a1'), throwsStateError);
      expect(await db.attachments.byId('a1'), isNotNull);
      expect(f.existsSync(), isTrue);
    });

    test('còn bản ghi khác dùng cùng tệp (ghi chú/không gian khác): giữ; gỡ nốt bản ghi cuối thì xóa', () async {
      final f = store('u1_a.pdf');
      await db.attachments.insert(row('a1', 'n1', f.path));
      await db.attachments.insert(row('a2', 'n2', f.path));
      await repo().remove('a1');
      expect(f.existsSync(), isTrue);
      await repo().remove('a2');
      expect(f.existsSync(), isFalse);
    });

    test('xóa tệp lỗi: việc gỡ vẫn thành công', () async {
      final f = store('u1_a.pdf');
      await db.attachments.insert(row('a1', 'n1', f.path));
      await repo(remover: (_) async => throw const FileSystemException('khóa')).remove('a1');
      expect(await db.attachments.byId('a1'), isNull);
      expect(f.existsSync(), isTrue);
    });

    test('đính kèm không có tệp (đường dẫn rỗng) hoặc tệp đã mất: gỡ bình thường', () async {
      await db.attachments.insert(row('a1', 'n1', ''));
      await db.attachments.insert(row('a2', 'n1', '${dir.path}/khong-co.pdf'));
      await repo().remove('a1');
      await repo().remove('a2');
      expect(await db.attachments.forNote('n1'), isEmpty);
    });
  });

  group('thêm tệp lỗi', () {
    test('ghi bản ghi lỗi: bản chép vừa tạo được dọn', () async {
      final f = store('u2_new.pdf');
      await expectLater(repo(outbox: _FailOnAttachment(db)).add('n1', name: 'new.pdf', sizeBytes: 10, localPath: f.path), throwsStateError);
      expect(f.existsSync(), isFalse);
      expect(await db.attachments.forNote('n1'), isEmpty);
    });

    test('tệp không hợp lệ (quá lớn): bản chép được dọn, vẫn ném lỗi cho giao diện', () async {
      final f = store('u2_big.pdf');
      await expectLater(repo().add('n1', name: 'big.pdf', sizeBytes: attachmentMaxBytes + 1, localPath: f.path), throwsA(isA<AttachmentException>()));
      expect(f.existsSync(), isFalse);
    });

    test('thêm lỗi nhưng tệp đang được bản ghi khác dùng: không xóa', () async {
      final f = store('u1_a.pdf');
      await db.attachments.insert(row('a1', 'n1', f.path));
      await expectLater(repo(outbox: _FailOnAttachment(db)).add('n2', name: 'x.pdf', sizeBytes: 10, localPath: f.path), throwsStateError);
      expect(f.existsSync(), isTrue);
    });
  });

  group('chọn nhiều ảnh', () {
    testWidgets('một ảnh hỏng giữa chừng: ảnh khác vẫn được thêm, bản chép của ảnh hỏng/không phải ảnh được dọn', (tester) async {
      final good1 = store('u1_a.png'), bad = store('u2_bad.png'), notImage = store('u3_x.pdf'), good2 = store('u4_c.png');
      final removed = <String>[];
      final fake = _FailingFor('bad.png');
      await tester.binding.setSurfaceSize(const Size(402, 874));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(ProviderScope(
        overrides: [
          attachmentsRepositoryProvider.overrideWithValue(fake),
          currentRoleProvider.overrideWith(() => _Owner()),
          filePickerProvider.overrideWithValue(_Many([
            PickedFile(name: 'a.png', sizeBytes: 10, path: good1.path),
            PickedFile(name: 'bad.png', sizeBytes: 10, path: bad.path),
            PickedFile(name: 'x.pdf', sizeBytes: 10, path: notImage.path),
            PickedFile(name: 'c.png', sizeBytes: 10, path: good2.path),
          ])),
          localFileRemoverProvider.overrideWithValue((paths) async => removed.addAll(paths)),
        ],
        child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: NoteImagesPage(noteId: 'n1'))),
      ));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byKey(const Key('img-lib')));
      await tester.pump(const Duration(seconds: 1));
      await tester.pump(const Duration(seconds: 1));
      expect((await fake.list('n1')).map((a) => a.name), ['a.png', 'c.png']);
      expect(removed.toSet(), {bad.path, notImage.path}, reason: 'chỉ dọn bản chép không có bản ghi; ảnh đã thêm giữ nguyên');
      expect(tester.takeException(), isNull);
    });
  });

  for (final (name, page, button) in [('ảnh', const NoteImagesPage(noteId: 'n1'), 'img-lib'), ('tệp', const AttachmentsPage(noteId: 'n1'), 'att-add')]) {
    testWidgets('chọn $name xong sau khi đã rời trang: không thêm và bản chép trong kho được dọn', (tester) async {
      final removed = <String>[];
      final picker = _Slow();
      final fake = FakeAttachmentsRepository(seed: false);
      Widget app(Widget home) => ProviderScope(
            overrides: [
              attachmentsRepositoryProvider.overrideWithValue(fake),
              currentRoleProvider.overrideWith(() => _Owner()),
              filePickerProvider.overrideWithValue(picker),
              localFileRemoverProvider.overrideWithValue((paths) async => removed.addAll(paths)),
            ],
            child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: home)),
          );
      await tester.pumpWidget(app(page));
      await tester.pump(const Duration(seconds: 1));
      await tester.tap(find.byKey(Key(button)));
      await tester.pump();
      await tester.pumpWidget(app(const SizedBox()));
      picker.picked.complete(const PickedFile(name: 'a.png', sizeBytes: 1, path: '/kho/u1_a.png'));
      await tester.pump(const Duration(seconds: 1));
      expect(removed, ['/kho/u1_a.png']);
      expect(await fake.list('n1'), isEmpty);
      expect(tester.takeException(), isNull);
    });
  }
}

/// Bộ chọn còn mở lúc người dùng đã rời trang.
class _Slow implements FilePickerService {
  final picked = Completer<PickedFile>();
  @override
  Future<PickedFile?> pickFile() => picked.future;
  @override
  Future<List<PickedFile>> pickImages() async => [await picked.future];
  @override
  Future<PickedFile?> takePhoto() async => null;
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class _FailingFor extends FakeAttachmentsRepository {
  _FailingFor(this.name) : super(seed: false);
  final String name;
  @override
  Future<NoteAttachment> add(String noteId, {required String name, required int sizeBytes, String localPath = ''}) async {
    if (name == this.name) throw StateError('ảnh hỏng');
    return super.add(noteId, name: name, sizeBytes: sizeBytes, localPath: localPath);
  }
}

class _Many implements FilePickerService {
  _Many(this.files);
  final List<PickedFile> files;
  @override
  Future<PickedFile?> pickFile() async => null;
  @override
  Future<List<PickedFile>> pickImages() async => files;
  @override
  Future<PickedFile?> takePhoto() async => null;
}
