import 'dart:async';

import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Lần đọc đầu trả ngay; các lần sau chờ [next] (mô phỏng đang đọc DB).
class _Notes extends FakeNotesRepository {
  _Notes(this.notes);
  List<NoteItem> notes;
  Completer<void>? next;

  @override
  Future<NotesSnapshot> loadNotes() async {
    await next?.future;
    return NotesSnapshot(notes: notes);
  }
}

void main() {
  setUpAll(loadTestFonts);

  Future<List<NoteItem>> many(WidgetTester tester, String prefix) async {
    final base = (await tester.runAsync(() => FakeNotesStore().loadNotes()))!.notes.first;
    return [for (var i = 0; i < 30; i++) base.copyWith(id: '$prefix$i', title: '$prefix $i', pinned: false)];
  }

  Future<ProviderContainer> open(WidgetTester tester, _Notes repo) async {
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final c = ProviderContainer(overrides: [notesRepositoryProvider.overrideWith((ref) => ref.watch(_repo)), _repo.overrideWithValue(repo)]);
    addTearDown(c.dispose);
    await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: const Scaffold(body: NotesPage()))));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    return c;
  }

  testWidgets('dữ liệu đổi (ghi hoặc kéo về): giữ danh sách và vị trí cuộn trong lúc đọc lại, rồi hiện dữ liệu mới', (tester) async {
    final repo = _Notes(await many(tester, 'Cũ'));
    final c = await open(tester, repo);
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -900));
    await tester.pumpAndSettle();
    final position = tester.state<ScrollableState>(find.byWidgetPredicate((w) => w is Scrollable && w.axisDirection == AxisDirection.down).first).position;
    final before = position.pixels;
    expect(before, greaterThan(500));

    repo
      ..next = Completer<void>()
      ..notes = await many(tester, 'Mới');
    c.read(localWriteTickProvider.notifier).bump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Cũ '), findsWidgets, reason: 'không thay bằng khung xương');
    expect(position.pixels, before);

    repo.next!.complete();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Mới '), findsWidgets);
    expect(find.textContaining('Cũ '), findsNothing);
    expect(position.pixels, before);
    await tester.pump(const Duration(seconds: 1)); // kho thư mục/thẻ giả cũng đọc lại, có độ trễ
  });

  testWidgets('đổi sang kho khác (đổi không gian): không để lại ghi chú của kho cũ trong lúc tải', (tester) async {
    final c = await open(tester, _Notes(await many(tester, 'Cũ')));
    expect(find.textContaining('Cũ '), findsWidgets);
    c.updateOverrides([
      notesRepositoryProvider.overrideWith((ref) => ref.watch(_repo)),
      _repo.overrideWithValue(_Notes(await many(tester, 'Khác'))..next = Completer<void>()),
    ]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.textContaining('Cũ '), findsNothing);
  });
}

final _repo = Provider<_Notes>((_) => throw UnimplementedError());
