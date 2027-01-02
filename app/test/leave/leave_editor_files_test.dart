import 'package:best_note/core/utils/attachment_rules.dart';
import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/fake/fake_attachments_repository.dart';
import 'package:best_note/data/fake/fake_comments_repository.dart';
import 'package:best_note/data/fake/fake_file_picker.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/comments_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/repositories/comments_repository.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/features/attachments/attachments_page.dart';
import 'package:best_note/features/attachments/note_images_page.dart';
import 'package:best_note/features/comments/comment_thread_page.dart';
import 'package:best_note/features/editor/note_find_page.dart';
import 'package:best_note/features/editor/note_links_page.dart';
import 'package:best_note/data/repositories/attachments_repository.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/leave_harness.dart';
import '../support/test_fonts.dart';

/// Q343: bình luận, tệp đính kèm, ảnh, liên kết ghi chú, tìm và thay: rời màn giữa lúc ghi.
class _Docs implements NoteDocumentsRepository {
  _Docs(this.gate);
  final Gate gate;
  final docs = <String, NoteDocument>{
    'n1': const NoteDocument(id: 'n1', title: 'Họp kế hoạch', revision: 1, blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'chốt ngân sách')]),
    'n2': const NoteDocument(id: 'n2', title: 'Retro sprint', revision: 1, blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'x')]),
  };
  @override
  Future<NoteDocument> load(String id) async => docs[id]!;
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<NoteDocument> save(NoteDocument d) async {
    await gate.pass(() => const DocumentException('hỏng'));
    return docs[d.id] = d.copyWith(revision: d.revision + 1);
  }

  @override
  Future<void> discard(String id) async {}
  String text(String id) => docs[id]!.blocks.map((b) => b.text).join('\n');
}

class _Notes implements NotesRepository {
  @override
  Future<NotesSnapshot> loadNotes() async => NotesSnapshot(notes: [
        for (final (id, title) in [('n1', 'Họp kế hoạch'), ('n2', 'Retro sprint')])
          NoteItem(id: id, title: title, preview: '', time: NoteTime.none, pinned: false, folderId: '', tagIds: const [], by: const NoteUser('A', 'A', 0), collab: 0, colorIndex: 0),
      ]);
}

class _Comments extends FakeCommentsRepository {
  _Comments(this.gate, {required super.seed});
  final Gate gate;
  @override
  Future<void> save(CommentThread thread) async {
    await gate.pass(() => const CommentException(CommentError.failed));
    return super.save(thread);
  }
}

class _Files extends FakeAttachmentsRepository {
  _Files(this.gate, {super.seed});
  final Gate gate;
  @override
  Future<void> remove(String id) async {
    await gate.pass();
    return super.remove(id);
  }

  @override
  Future<NoteAttachment> add(String noteId, {required String name, required int sizeBytes, String localPath = ''}) async {
    await gate.pass(() => const AttachmentException(AttachmentProblem.tooLarge));
    return super.add(noteId, name: name, sizeBytes: sizeBytes, localPath: localPath);
  }
}

void main() {
  setUpAll(loadTestFonts);

  String field(WidgetTester tester, String key) => tester.widget<TextField>(find.descendant(of: find.byKey(Key(key)), matching: find.byType(TextField), matchRoot: true)).controller!.text;

  group('bình luận: trả lời', () {
    Future<(Gate, _Comments, dynamic)> start(WidgetTester tester) async {
      final gate = Gate();
      final seed = newThread(noteId: 'n1', block: const DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'chốt ngân sách'), threadId: 't', commentId: 't', authorId: 'u9', body: 'mở đầu', now: DateTime.utc(2026, 12, 1))!;
      final repo = _Comments(gate, seed: [seed]);
      final router = await openPage(tester, (_) => const CommentThreadPage(noteId: 'n1', threadId: 't'), [noteDocumentsRepositoryProvider.overrideWithValue(_Docs(Gate())), commentsRepositoryProvider.overrideWithValue(repo)]);
      await tester.enterText(find.byKey(const Key('cmt-reply-field')), 'trả lời cũ');
      await tester.pump();
      await press(tester, find.byKey(const Key('cmt-reply-send')));
      await leave(tester, router);
      return (gate, repo, router);
    }

    for (final fail in [false, true]) {
      testWidgets('rời trang rồi mới ${fail ? 'hỏng thì báo' : 'xong'}', (tester) async {
        final (gate, repo, _) = await start(tester);
        await release(tester, gate, fail: fail);
        if (fail) expect(find.text(vi.commentsFailed), findsOneWidget);
        if (!fail) expect((await repo.load('n1')).single.comments.map((c) => c.body), ['mở đầu', 'trả lời cũ']);
      });
    }

    testWidgets('mở lại, gõ mới, lần gửi cũ mới xong thì chữ mới còn', (tester) async {
      final (gate, _, router) = await start(tester);
      await reopen(tester, router);
      await tester.enterText(find.byKey(const Key('cmt-reply-field')), 'đang gõ dở');
      await tester.pump();
      await release(tester, gate);
      expect(field(tester, 'cmt-reply-field'), 'đang gõ dở');
    });
  });

  group('tệp đính kèm: gỡ', () {
    Future<(Gate, _Files, dynamic)> start(WidgetTester tester) async {
      final gate = Gate();
      final repo = _Files(gate);
      final router = await openPage(tester, (_) => const AttachmentsPage(noteId: 'n1'), [attachmentsRepositoryProvider.overrideWithValue(repo)]);
      await press(tester, find.byKey(const Key('att-rm-a1')));
      await leave(tester, router);
      return (gate, repo, router);
    }

    for (final fail in [false, true]) {
      testWidgets('rời trang rồi mới ${fail ? 'hỏng thì báo' : 'xong'}', (tester) async {
        final (gate, repo, _) = await start(tester);
        await release(tester, gate, fail: fail);
        if (fail) expect(find.text(vi.attachmentActionFailed), findsOneWidget);
        expect((await repo.list('n1')).any((a) => a.id == 'a1'), fail);
      });
    }

    testWidgets('mở lại, lần gỡ cũ mới xong thì danh sách đúng và không lỗi', (tester) async {
      final (gate, _, router) = await start(tester);
      await reopen(tester, router);
      await release(tester, gate);
      expect(find.byType(AttachmentsPage), findsOneWidget);
      expect(find.byKey(const Key('att-rm-a1')), findsNothing);
    });
  });

  group('ảnh: thêm nhiều ảnh', () {
    Future<(Gate, _Files, dynamic)> start(WidgetTester tester) async {
      final gate = Gate();
      final repo = _Files(gate, seed: false);
      final router = await openPage(tester, (_) => const NoteImagesPage(noteId: 'n1'), [attachmentsRepositoryProvider.overrideWithValue(repo), filePickerProvider.overrideWithValue(FakeFilePicker())]);
      await press(tester, find.byKey(const Key('img-lib')));
      await leave(tester, router);
      return (gate, repo, router);
    }

    testWidgets('rời trang giữa ảnh đầu: vẫn thêm đủ các ảnh đã chọn', (tester) async {
      final (gate, repo, _) = await start(tester);
      await release(tester, gate);
      expect((await repo.list('n1')).length, gate.done);
      expect(gate.done, greaterThan(0));
      expect(gate.done, gate.held);
    });

    testWidgets('ảnh đầu hỏng sau khi rời trang: không lỗi ngầm, báo ở trang đang mở', (tester) async {
      final (gate, _, _) = await start(tester);
      await release(tester, gate, fail: true);
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('mở lại, lần thêm cũ mới xong thì ảnh hiện ở trang mới', (tester) async {
      final (gate, repo, router) = await start(tester);
      await reopen(tester, router);
      await release(tester, gate);
      final added = await repo.list('n1');
      expect(find.byKey(Key('img-${added.last.id}')), findsOneWidget);
    });
  });

  for (final (name, page, act, success, failure) in <(String, Widget, Future<void> Function(WidgetTester), void Function(_Docs), Finder Function(WidgetTester))>[
    (
      'liên kết: thêm',
      const NoteLinksPage(noteId: 'n1'),
      (t) async {
        await press(t, find.byKey(const Key('lk-add')));
        await press(t, find.byKey(const Key('lk-pick-n2')));
      },
      (d) => expect(d.text('n1'), contains('[[Retro sprint]]')),
      (t) => find.byType(SnackBar),
    ),
    (
      'tìm và thay: thay tất cả',
      const NoteFindPage(noteId: 'n1'),
      (t) async {
        await t.enterText(find.byKey(const Key('find-field')), 'ngân sách');
        await t.pump();
        await press(t, find.byKey(const Key('replace-toggle')));
        await t.enterText(find.byKey(const Key('replace-field')), 'kinh phí');
        await t.pump();
        await press(t, find.byKey(const Key('replace-all')));
      },
      (d) => expect(d.text('n1'), 'chốt kinh phí'),
      (t) => find.byType(SnackBar),
    ),
  ]) {
    Future<(Gate, _Docs, dynamic)> start(WidgetTester tester) async {
      final gate = Gate();
      final docs = _Docs(gate);
      final router = await openPage(tester, (_) => page, [noteDocumentsRepositoryProvider.overrideWithValue(docs), notesRepositoryProvider.overrideWithValue(_Notes())]);
      await act(tester);
      await leave(tester, router);
      return (gate, docs, router);
    }

    testWidgets('$name: rời trang rồi mới xong thì vẫn được lưu', (tester) async {
      final (gate, docs, _) = await start(tester);
      await release(tester, gate);
      success(docs);
    });

    testWidgets('$name: rời trang rồi mới hỏng thì báo ở trang đang mở', (tester) async {
      final (gate, _, _) = await start(tester);
      await release(tester, gate, fail: true);
      expect(failure(tester), findsOneWidget);
    });

    testWidgets('$name: mở lại, lần lưu cũ mới xong thì không lỗi, nội dung đúng', (tester) async {
      final (gate, docs, router) = await start(tester);
      await reopen(tester, router);
      await release(tester, gate);
      success(docs);
    });
  }
}
