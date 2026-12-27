import 'package:best_note/data/fake/fake_folders_repository.dart';
import 'package:best_note/data/fake/fake_note_actions_repository.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/fake/fake_tags_repository.dart';
import 'package:best_note/data/fake/fake_templates_repository.dart';
import 'package:best_note/data/models/folder.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/repositories/folders_repository.dart';
import 'package:best_note/data/repositories/tags_repository.dart';
import 'package:best_note/data/repositories/templates_repository.dart';
import 'package:best_note/features/folders/folders_page.dart';
import 'package:best_note/features/notes/note_actions_sheet.dart';
import 'package:best_note/features/notes/pinned_page.dart';
import 'package:best_note/features/notes/templates_page.dart';
import 'package:best_note/features/tags/tags_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/leave_harness.dart';
import '../support/test_fonts.dart';

/// Q343: ghim, thao tác ghi chú, thư mục, thẻ, mẫu: rời màn giữa lúc ghi.
class _Actions extends FakeNoteActionsRepository {
  _Actions(super.store, this.gate);
  final Gate gate;
  @override
  Future<void> pin(String id) async {
    await gate.pass();
    return super.pin(id);
  }

  @override
  Future<void> unpin(String id) async {
    await gate.pass();
    return super.unpin(id);
  }

  @override
  Future<String> duplicate(String id) async {
    await gate.pass();
    return super.duplicate(id);
  }
}

class _Folders extends FakeFoldersRepository {
  _Folders(this.gate);
  final Gate gate;
  @override
  Future<Folder> create(String name, int colorIndex) async {
    await gate.pass(() => const FolderException('hỏng'));
    return super.create(name, colorIndex);
  }
}

class _Tags extends FakeTagsRepository {
  _Tags(this.gate);
  final Gate gate;
  @override
  Future<void> update(String id, {required String name, required int colorIndex}) async {
    await gate.pass(() => const TagException('hỏng'));
    return super.update(id, name: name, colorIndex: colorIndex);
  }
}

class _Templates extends FakeTemplatesRepository {
  _Templates(this.gate);
  final Gate gate;
  @override
  Future<void> rename(String id, String name) async {
    await gate.pass(() => const TemplateException('hỏng'));
    return super.rename(id, name);
  }
}

Future<void> _findTemplate(WidgetTester tester) async {
  for (var i = 0; i < 12 && find.bySemanticsLabel('Thao tác mẫu Họp 1-1 với khách').evaluate().isEmpty; i++) {
    await press(tester, find.bySemanticsLabel('Mẫu sau'));
  }
}

String _typed(WidgetTester tester) => tester.widget<TextField>(find.byType(TextField).last).controller!.text;

void main() {
  setUpAll(loadTestFonts);

  group('thao tác ghi chú (bảng)', () {
    for (final (act, fail) in [('act-pin', false), ('act-pin', true), ('act-dup', false), ('act-dup', true)]) {
      testWidgets('$act: rời trang rồi mới ${fail ? 'hỏng' : 'xong'} thì vẫn báo đúng', (tester) async {
        final gate = Gate();
        final store = FakeNotesStore();
        final note = store.items.firstWhere((n) => !n.pinned);
        final router = await openPage(tester, (_) => opener((c, ref) => showNoteActionsSheet(c, ref, note)), [fakeNotesStoreProvider.overrideWithValue(store), noteActionsRepositoryProvider.overrideWithValue(_Actions(store, gate))]);
        await press(tester, find.text('MỞ'));
        await press(tester, find.byKey(Key(act)));
        await leave(tester, router);
        await release(tester, gate, fail: fail);
        final ok = act == 'act-pin' ? vi.noteActToastPinned : vi.noteActToastDuplicated;
        expect(find.text(fail ? vi.noteActToastFailed : ok), findsOneWidget);
      });
    }

    testWidgets('mở lại bảng thao tác, lần ghi cũ mới xong: bảng mới không bị đóng', (tester) async {
      final gate = Gate();
      final store = FakeNotesStore();
      final note = store.items.firstWhere((n) => !n.pinned);
      final router = await openPage(tester, (_) => opener((c, ref) => showNoteActionsSheet(c, ref, note)), [fakeNotesStoreProvider.overrideWithValue(store), noteActionsRepositoryProvider.overrideWithValue(_Actions(store, gate))]);
      await press(tester, find.text('MỞ'));
      await press(tester, find.byKey(const Key('act-pin')));
      await leave(tester, router);
      await reopen(tester, router);
      await press(tester, find.text('MỞ'));
      await release(tester, gate);
      expect(find.byKey(const Key('act-pin')), findsOneWidget);
    });
  });

  group('trang ghim', () {
    for (final fail in [false, true]) {
      testWidgets('rời trang rồi mới ${fail ? 'hỏng' : 'xong'} thì vẫn báo', (tester) async {
        final gate = Gate();
        final store = FakeNotesStore();
        final router = await openPage(tester, (_) => const PinnedPage(), [fakeNotesStoreProvider.overrideWithValue(store), noteActionsRepositoryProvider.overrideWithValue(_Actions(store, gate))]);
        await press(tester, find.bySemanticsLabel(RegExp('^Bỏ ghim ')).first);
        await leave(tester, router);
        await release(tester, gate, fail: fail);
        expect(find.text(fail ? vi.noteActToastFailed : vi.noteActToastUnpinned), findsOneWidget);
        await reopen(tester, router);
        expect(find.byType(PinnedPage), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  });

  final screens = <(String, Widget, dynamic Function(Gate), Future<void> Function(WidgetTester), Finder Function(), Future<void> Function(WidgetTester))>[
    (
      'thư mục: tạo',
      const FoldersPage(),
      (g) => foldersRepositoryProvider.overrideWithValue(_Folders(g)),
      (t) async => press(t, find.bySemanticsLabel(vi.foldersCreateLabel)),
      () => find.text(vi.foldersSave),
      (t) async => press(t, find.bySemanticsLabel(vi.foldersCreateLabel)),
    ),
    (
      'thẻ: sửa',
      const TagsPage(),
      (g) => tagsRepositoryProvider.overrideWithValue(_Tags(g)),
      (t) async => press(t, find.bySemanticsLabel('Sửa thẻ #retro')),
      () => find.text('Lưu'),
      // Bản lạc quan đã đổi tên thẻ vừa sửa: mở lại thì sửa thẻ khác.
      (t) async => press(t, find.bySemanticsLabel(RegExp('^Sửa thẻ #')).last),
    ),
    (
      'mẫu: đổi tên',
      const TemplatesPage(),
      (g) => templatesRepositoryProvider.overrideWithValue(_Templates(g)),
      (t) async {
        await _findTemplate(t);
        await press(t, find.bySemanticsLabel('Thao tác mẫu Họp 1-1 với khách'));
        await press(t, find.text('Đổi tên'));
      },
      () => find.text('Lưu mẫu'),
      (t) async {
        for (var i = 0; i < 12 && find.bySemanticsLabel('Thao tác mẫu Tên mới đây').evaluate().isEmpty; i++) {
          await press(t, find.bySemanticsLabel('Mẫu sau'));
        }
        await press(t, find.bySemanticsLabel('Thao tác mẫu Tên mới đây'));
        await press(t, find.text('Đổi tên'));
      },
    ),
  ];

  for (final (name, page, override, openForm, save, openAgain) in screens) {
    Future<(Gate, dynamic)> start(WidgetTester tester) async {
      final gate = Gate();
      final router = await openPage(tester, (_) => page, [override(gate)]);
      await openForm(tester);
      await tester.enterText(find.byType(TextField).last, 'Tên mới đây');
      await tester.pump();
      await press(tester, save());
      await leave(tester, router);
      return (gate, router);
    }

    for (final fail in [false, true]) {
      testWidgets('$name: rời trang rồi mới ${fail ? 'hỏng thì báo' : 'xong'}', (tester) async {
        final (gate, _) = await start(tester);
        await release(tester, gate, fail: fail);
        if (fail) expect(find.byType(SnackBar), findsOneWidget);
        if (!fail) expect(gate.done, 1);
      });
    }

    testWidgets('$name: mở lại form, gõ mới, lần ghi cũ mới xong thì chữ mới còn', (tester) async {
      final (gate, router) = await start(tester);
      await reopen(tester, router);
      await openAgain(tester);
      await tester.enterText(find.byType(TextField).last, 'Đang gõ dở');
      await tester.pump();
      await release(tester, gate);
      expect(_typed(tester), 'Đang gõ dở');
    });
  }
}
