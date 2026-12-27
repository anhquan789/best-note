import 'dart:convert';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/inline_spans.dart';
import 'package:best_note/core/utils/long_doc.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/outbox_op.dart';
import 'package:best_note/data/fake/fake_note_documents_repository.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/meeting/event_note_series.dart' show EventNoteLinkState;
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/providers/event_note_series_providers.dart';
import 'package:best_note/data/providers/event_note_source_providers.dart';
import 'package:best_note/data/sync/note_size.dart';
import 'package:best_note/data/sync/outbox_recorder.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:best_note/features/editor/editor_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q326: dán văn bản rất dài không mất chữ, không đứng máy; gần / quá mức đồng bộ thì biết ngay trong trình soạn; cắt bớt xong đồng bộ lại được.
const args = EditorArgs(noteId: 'n1');

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

/// Riêng cho tệp này (không mượn của `editor_page_test.dart`: tệp đó có ảnh golden, xem `no_wall_clock_test.dart`).
Future<(ProviderContainer, FakeNoteDocumentsRepository)> pump(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final repo = FakeNoteDocumentsRepository(FakeDocumentsScenario.normal);
  final c = ProviderContainer(overrides: [
    eventNoteSourceProvider.overrideWith((ref, id) => null),
    eventNoteLinkStateProvider.overrideWith((ref, id) => EventNoteLinkState.none),
    noteDocumentsRepositoryProvider.overrideWithValue(repo),
    currentRoleProvider.overrideWith(_Owner.new),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: Scaffold(body: EditorPage(args: args)))));
  await settle(tester);
  return (c, repo);
}

String _lines(int n) => [for (var i = 0; i < n; i++) i % 7 == 0 && i > 0 ? '' : 'Dòng $i 会議の議事録'].join('\n');

Finder _field(String blockId) => find.descendant(of: find.byKey(Key('block-$blockId')), matching: find.byType(TextField));

Future<void> _end(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('dán hàng nghìn dòng: không mất chữ, tách khối và chỉ dựng phần thấy được', (tester) async {
    final (c, _) = await pump(tester);
    final first = c.read(editorProvider(args)).value!.doc.blocks.firstWhere((b) => b.kind == DocBlockKind.paragraph);
    final before = c.read(editorProvider(args)).value!.doc.blocks;
    final text = _lines(3000);
    await tester.enterText(_field(first.id), text);
    await settle(tester);
    final blocks = c.read(editorProvider(args)).value!.doc.blocks;
    final at = before.indexWhere((b) => b.id == first.id);
    final added = blocks.sublist(at, blocks.length - (before.length - at - 1));
    expect(added.map((b) => b.text).join('\n'), text, reason: 'không mất và không thêm chữ');
    expect(added.first.id, first.id);
    expect(isLongDoc(blocks.length), isTrue);
    expect(added.every((b) => '\n'.allMatches(b.text).length < longDocMinBlocks), isTrue);
    expect(find.byType(TextField, skipOffstage: false).evaluate().length, lessThan(60), reason: 'không dựng cả nghìn ô');
    await _end(tester);
  });

  testWidgets('dán ít dòng thì vẫn là một khối', (tester) async {
    final (c, _) = await pump(tester);
    final first = c.read(editorProvider(args)).value!.doc.blocks.firstWhere((b) => b.kind == DocBlockKind.paragraph);
    final n = c.read(editorProvider(args)).value!.doc.blocks.length;
    await tester.enterText(_field(first.id), _lines(30));
    await settle(tester);
    expect(c.read(editorProvider(args)).value!.doc.blocks.length, n);
    await _end(tester);
  });

  testWidgets('định dạng chữ theo đúng đoạn sau khi tách', (tester) async {
    final (c, _) = await pump(tester);
    final ed = c.read(editorProvider(args).notifier);
    final first = c.read(editorProvider(args)).value!.doc.blocks.firstWhere((b) => b.kind == DocBlockKind.paragraph);
    final text = _lines(400);
    final s = text.indexOf('Dòng 2 ');
    ed.setText(first.id, text, spans: [StyleSpan(s, s + 4, styleBold)]);
    final b = c.read(editorProvider(args)).value!.doc.blocks.singleWhere((b) => b.text.startsWith('Dòng 2 '));
    expect(b.spans, [const StyleSpan(0, 4, styleBold)]);
    await _end(tester);
  });

  testWidgets('dán vào tiêu đề hay việc: chỉ dòng đầu giữ loại, không thành hàng nghìn tiêu đề hay việc', (tester) async {
    for (final kind in [DocBlockKind.heading, DocBlockKind.subheading, DocBlockKind.task]) {
      final (c, _) = await pump(tester);
      final ed = c.read(editorProvider(args).notifier);
      final id = ed.insertAfter(null, kind);
      int count() => c.read(editorProvider(args)).value!.doc.blocks.where((b) => b.kind == kind).length;
      final before = count();
      ed.setText(id, _lines(400));
      expect(c.read(editorProvider(args)).value!.doc.blocks.length, greaterThan(300));
      expect(count(), before, reason: kind.name);
      await _end(tester);
    }
  });

  testWidgets('văn bản rất dài bắt đầu bằng "[ ]" cũng được tách, dòng đầu thành việc', (tester) async {
    final (c, _) = await pump(tester);
    final first = c.read(editorProvider(args)).value!.doc.blocks.firstWhere((b) => b.kind == DocBlockKind.paragraph);
    await tester.enterText(_field(first.id), '[ ] ${_lines(400)}');
    await settle(tester);
    final blocks = c.read(editorProvider(args)).value!.doc.blocks;
    final b = blocks.firstWhere((b) => b.id == first.id);
    expect((b.kind, b.text), (DocBlockKind.task, 'Dòng 0 会議の議事録'));
    expect(blocks.length, greaterThan(300));
    await _end(tester);
  });

  testWidgets('gần mức thì báo sắp đầy, quá mức thì báo không đồng bộ được, cắt bớt thì hết', (tester) async {
    final (c, _) = await pump(tester);
    final first = c.read(editorProvider(args)).value!.doc.blocks.firstWhere((b) => b.kind == DocBlockKind.paragraph);
    final ed = c.read(editorProvider(args).notifier);
    Future<void> set(int bytes) async {
      // Chữ 3 byte: cùng số byte mà ít ký tự hơn, đỡ phải dàn chữ lâu trong test.
      ed.setText(first.id, '会' * (bytes ~/ 3));
      await settle(tester);
    }

    expect(find.byKey(const Key('note-size-near')), findsNothing);
    await set(FirestoreRemoteGateway.noteMaxBytes * 95 ~/ 100);
    expect(find.byKey(const Key('note-size-near')), findsOneWidget);
    expect(find.byKey(const Key('note-size-over')), findsNothing);
    await set(FirestoreRemoteGateway.noteMaxBytes + 3);
    expect(find.byKey(const Key('note-size-over')), findsOneWidget);
    expect(c.read(editorProvider(args)).value!.doc.blocks.firstWhere((b) => b.id == first.id).text.length, (FirestoreRemoteGateway.noteMaxBytes + 3) ~/ 3, reason: 'không tự cắt');
    await set(10);
    expect(find.byKey(const Key('note-size-near')), findsNothing);
    expect(find.byKey(const Key('note-size-over')), findsNothing);
    await _end(tester);
  }, timeout: const Timeout(Duration(minutes: 3)));

  test('cỡ tính từng khối khớp đúng payload gửi đi', () {
    final d = NoteDocument(id: 'x', title: 'Tiêu đề "có ngoặc"', folderId: 'f', blocks: const [
      DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'xin chào\n\t会議 😀', spans: [StyleSpan(0, 3, styleBold)]),
      DocBlock(id: 'b', kind: DocBlockKind.task, text: '', done: true, highlight: 2),
      DocBlock(id: 'c', kind: DocBlockKind.table, cells: [['1', '2'], ['3', '4']]),
    ]);
    for (final doc in [d, d.copyWith(blocks: const [])]) {
      expect(noteSyncBytes(doc), utf8.encode(jsonEncode(documentPayload(doc))).length);
    }
  });

  group('thao tác bị từ chối vì quá lớn', () {
    late AppDatabase db;
    late OutboxRecorder rec;
    var seq = 0;
    setUp(() {
      db = AppDatabase(NativeDatabase.memory());
      seq = 0;
      rec = OutboxRecorder(db, now: () => DateTime.utc(2026, 12, 1), newOpId: () => 'op-${seq++}');
    });
    tearDown(() => db.close());

    Future<void> record(OutboxKind kind, String text) => rec.record(entity: 'note', entityId: 'n', kind: kind, payload: {'title': 't', 'text': text}, baseRevision: 0);
    Future<List<OutboxOp>> ready() => db.outbox.ready(DateTime.utc(2027));

    test('lần lưu sau khi cắt bớt thay thế bản bị từ chối và được gửi lại', () async {
      await record(OutboxKind.create, 'rất dài');
      await db.outbox.markRejected('op-0', reason: 'note_too_large');
      expect(await ready(), isEmpty);
      await record(OutboxKind.update, 'ngắn');
      final ops = await ready();
      expect(ops, hasLength(1));
      expect((ops.single.opId, ops.single.kind, ops.single.bumps, ops.single.lastError), ('op-0', OutboxKind.create, 2, null));
      expect(jsonDecode(ops.single.payload), {'title': 't', 'text': 'ngắn'});
    });

    test('các lần sửa đã lỡ xếp sau bản bị từ chối cũng được gộp theo đúng thứ tự', () async {
      await record(OutboxKind.create, 'rất dài');
      await db.outbox.markRejected('op-0', reason: 'note_too_large');
      await db.outbox.enqueue(OutboxOp(opId: 'cũ', entity: 'note', entityId: 'n', kind: OutboxKind.update, payload: jsonEncode({'title': 'mới hơn', 'text': 'vừa'}), baseRevision: 1, createdAt: DateTime.utc(2026)));
      await record(OutboxKind.update, 'ngắn');
      final ops = await ready();
      expect(ops.single.bumps, 3);
      expect(jsonDecode(ops.single.payload), {'title': 't', 'text': 'ngắn'});
      expect(await db.outbox.byStatus(OutboxStatus.pending), hasLength(1));
    });

    test('bị từ chối vì lý do khác thì vẫn chờ người dùng quyết', () async {
      await record(OutboxKind.create, 'a');
      await db.outbox.markRejected('op-0', reason: 'permission_denied');
      await record(OutboxKind.update, 'b');
      expect(await ready(), isEmpty);
      expect(await db.outbox.byStatus(OutboxStatus.rejected), hasLength(1));
    });
  });
}
