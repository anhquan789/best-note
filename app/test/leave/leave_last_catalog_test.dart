import 'package:best_note/data/comments/comments.dart';
import 'package:best_note/data/fake/fake_attachments_repository.dart';
import 'package:best_note/data/fake/fake_comments_repository.dart';
import 'package:best_note/data/fake/fake_folders_repository.dart';
import 'package:best_note/data/fake/fake_tags_repository.dart';
import 'package:best_note/data/fake/fake_templates_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/comments_providers.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/repositories/comments_repository.dart';
import 'package:best_note/data/repositories/folders_repository.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/data/repositories/tags_repository.dart';
import 'package:best_note/data/repositories/templates_repository.dart';
import 'package:best_note/features/attachments/attachments_page.dart';
import 'package:best_note/features/attachments/image_viewer_page.dart';
import 'package:best_note/features/comments/comment_thread_page.dart';
import 'package:best_note/features/editor/save_template_sheet.dart';
import 'package:best_note/features/folders/folders_page.dart';
import 'package:best_note/features/tags/tags_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/leave_harness.dart';
import '../support/test_fonts.dart';

/// Q349: các thao tác còn lại của thư mục, thẻ, mẫu, bình luận, tệp: rời màn giữa lúc ghi.
class _Folders extends FakeFoldersRepository {
  _Folders(this.gate);
  final Gate gate;
  static FolderException _error() => const FolderException('hỏng');
  @override
  Future<void> delete(String id, {required bool notesToTrash}) async {
    await gate.pass(_error);
    return super.delete(id, notesToTrash: notesToTrash);
  }

  @override
  Future<void> reorder(List<String> idsInOrder) async {
    await gate.pass(_error);
    return super.reorder(idsInOrder);
  }
}

class _Tags extends FakeTagsRepository {
  _Tags(this.gate);
  final Gate gate;
  static TagException _error() => const TagException('hỏng');
  @override
  Future<void> delete(String id) async {
    await gate.pass(_error);
    return super.delete(id);
  }

  @override
  Future<void> merge(String fromId, String toId) async {
    await gate.pass(_error);
    return super.merge(fromId, toId);
  }
}

class _Templates extends FakeTemplatesRepository {
  _Templates(this.gate);
  final Gate gate;
  @override
  Future<NoteTemplate> create(String name, List<TemplateBlock> blocks) async {
    await gate.pass(() => const TemplateException('hỏng'));
    return super.create(name, blocks);
  }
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
  _Files(this.gate) : super(seed: false);
  final Gate gate;
  @override
  Future<void> remove(String id) async {
    await gate.pass();
    return super.remove(id);
  }

  @override
  Future<void> retry(String id) async {
    await gate.pass();
    return super.retry(id);
  }
}

class _Docs implements NoteDocumentsRepository {
  static const doc = NoteDocument(id: 'n1', title: 'Họp', revision: 1, blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'chốt ngân sách')]);
  @override
  Future<NoteDocument> load(String id) async => doc;
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<NoteDocument> save(NoteDocument d) async => d;
  @override
  Future<void> discard(String id) async {}
}

typedef _Case = ({String name, Widget Function(BuildContext) page, Future<List<Override>> Function(WidgetTester, Gate) overrides, Future<void> Function(WidgetTester) act});

Future<void> _folderAction(WidgetTester t, String label) async {
  await press(t, find.bySemanticsLabel(RegExp('^Thao tác thư mục ')).first);
  await press(t, find.text(label).last);
}

CommentThread _thread() => newThread(noteId: 'n1', block: _Docs.doc.blocks.first, threadId: 't', commentId: 't', authorId: 'u1', body: 'mở đầu', now: DateTime.utc(2026, 12, 1))!;

Future<List<Override>> _comments(WidgetTester t, Gate g) async => [noteDocumentsRepositoryProvider.overrideWithValue(_Docs()), commentsRepositoryProvider.overrideWithValue(_Comments(g, seed: [_thread()]))];

void main() {
  setUpAll(loadTestFonts);

  final cases = <_Case>[
    (
      name: 'thư mục: xóa',
      page: (_) => const FoldersPage(),
      overrides: (t, g) async => [foldersRepositoryProvider.overrideWithValue(_Folders(g))],
      act: (t) async {
        await _folderAction(t, vi.foldersActDelete);
        await press(t, find.text(vi.foldersActDelete).last);
      },
    ),
    (
      name: 'thư mục: sắp xếp',
      page: (_) => const FoldersPage(),
      overrides: (t, g) async => [foldersRepositoryProvider.overrideWithValue(_Folders(g))],
      act: (t) async => _folderAction(t, vi.foldersActDown),
    ),
    (
      name: 'thẻ: xóa',
      page: (_) => const TagsPage(),
      overrides: (t, g) async => [tagsRepositoryProvider.overrideWithValue(_Tags(g))],
      act: (t) async {
        await press(t, find.bySemanticsLabel('Sửa thẻ #retro'));
        await press(t, find.text(vi.tagsDeleteTag).first);
        await press(t, find.text(vi.tagsDeleteTag).last);
      },
    ),
    (
      name: 'thẻ: gộp',
      page: (_) => const TagsPage(),
      overrides: (t, g) async => [tagsRepositoryProvider.overrideWithValue(_Tags(g))],
      act: (t) async {
        await press(t, find.bySemanticsLabel('Sửa thẻ #retro'));
        await t.enterText(find.byType(TextField).last, 'kế-hoạch');
        await t.pump();
        await press(t, find.textContaining('Gộp #retro').first);
        await press(t, find.text(vi.tagsMergeAction).last);
      },
    ),
    (
      name: 'lưu thành mẫu',
      page: (_) => opener((c, ref) => showSaveTemplateSheet(c, noteId: 'n1')),
      overrides: (t, g) async => [noteDocumentsRepositoryProvider.overrideWithValue(_Docs()), templatesRepositoryProvider.overrideWithValue(_Templates(g))],
      act: (t) async {
        await press(t, find.text('MỞ'));
        await t.enterText(find.descendant(of: find.byKey(const Key('tpl-name')), matching: find.byType(TextField), matchRoot: true), 'Mẫu họp của tôi');
        await t.pump();
        await press(t, find.byKey(const Key('tpl-save')));
        Navigator.of(t.element(find.byKey(const Key('tpl-save')))).pop();
        await wait(t);
      },
    ),
    (
      name: 'bình luận: sửa',
      page: (_) => const CommentThreadPage(noteId: 'n1', threadId: 't'),
      overrides: _comments,
      act: (t) async {
        await press(t, find.byKey(const Key('cmt-edit-t')));
        await t.enterText(find.descendant(of: find.byKey(const Key('cmt-edit-field')), matching: find.byType(TextField), matchRoot: true), 'đã sửa');
        await t.pump();
        await press(t, find.byKey(const Key('cmt-edit-save')));
      },
    ),
    (
      name: 'bình luận: xóa',
      page: (_) => const CommentThreadPage(noteId: 'n1', threadId: 't'),
      overrides: _comments,
      act: (t) async {
        await press(t, find.byKey(const Key('cmt-delete-t')));
        await press(t, find.byKey(const Key('cmt-delete-confirm')));
      },
    ),
    (
      name: 'bình luận: giải quyết',
      page: (_) => const CommentThreadPage(noteId: 'n1', threadId: 't'),
      overrides: _comments,
      act: (t) async => press(t, find.byKey(const Key('cmt-resolve'))),
    ),
    (
      name: 'tệp: thử lại',
      page: (_) => const AttachmentsPage(noteId: 'n1'),
      overrides: (t, g) async {
        final repo = _Files(g);
        final a = (await t.runAsync(() => repo.add('n1', name: 'a.pdf', sizeBytes: 10)))!;
        await t.runAsync(() => repo.markFailed(a.id));
        return [attachmentsRepositoryProvider.overrideWithValue(repo)];
      },
      act: (t) async => press(t, find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('att-retry-'))),
    ),
  ];

  // Bảng trượt: đã đóng bảng thì trang nền vẫn là trang đang mở; các màn khác rời hẳn về trang nhà.
  Future<(Gate, GoRouter)> start(WidgetTester tester, _Case c) async {
    final gate = Gate();
    final router = await openPage(tester, c.page, await c.overrides(tester, gate));
    await wait(tester);
    await c.act(tester);
    await leave(tester, router);
    return (gate, router);
  }

  for (final c in cases) {
    for (final fail in [false, true]) {
      testWidgets('${c.name}: rời trang rồi mới ${fail ? 'hỏng thì báo' : 'xong'}', (tester) async {
        final (gate, _) = await start(tester, c);
        await release(tester, gate, fail: fail);
        if (fail) expect(find.byType(SnackBar), findsOneWidget);
        if (!fail) expect(gate.done, 1);
        expect(find.text('HOME'), findsOneWidget);
      });
    }

    testWidgets('${c.name}: mở lại màn, lần ghi cũ mới xong thì không lỗi', (tester) async {
      final (gate, router) = await start(tester, c);
      await reopen(tester, router);
      await release(tester, gate);
      expect(gate.done, greaterThan(0));
    });
  }

  group('xem ảnh: gỡ ảnh', () {
    Future<(Gate, _Files, GoRouter)> start(WidgetTester tester) async {
      final gate = Gate();
      final repo = _Files(gate);
      final a = (await tester.runAsync(() => repo.add('n1', name: 'a.jpg', sizeBytes: 10)))!;
      await tester.runAsync(() => repo.add('n1', name: 'b.jpg', sizeBytes: 10));
      final router = await openPage(tester, (_) => ImageViewerPage(noteId: 'n1', initialId: a.id), [attachmentsRepositoryProvider.overrideWithValue(repo)]);
      await press(tester, find.byKey(const Key('iv-del')));
      await leave(tester, router);
      return (gate, repo, router);
    }

    for (final fail in [false, true]) {
      testWidgets('rời trang rồi mới ${fail ? 'hỏng thì báo' : 'xong'}', (tester) async {
        final (gate, repo, _) = await start(tester);
        await release(tester, gate, fail: fail);
        if (fail) expect(find.text(vi.imageDeleteFailed), findsOneWidget);
        expect((await tester.runAsync(() => repo.list('n1')))!.length, fail ? 2 : 1);
        expect(find.text('HOME'), findsOneWidget);
      });
    }

    testWidgets('mở lại, lần gỡ cũ mới xong thì trang mới không bị đóng', (tester) async {
      final (gate, _, router) = await start(tester);
      await reopen(tester, router);
      await release(tester, gate);
      expect(find.byType(ImageViewerPage), findsOneWidget);
    });
  });
}
