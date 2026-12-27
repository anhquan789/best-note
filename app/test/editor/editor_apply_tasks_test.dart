import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/wait_until.dart';

class Repo implements NoteDocumentsRepository {
  final docs = <String, NoteDocument>{
    'n1': const NoteDocument(id: 'n1', revision: 1, title: 'Họp', blocks: [
      DocBlock(id: 'p', kind: DocBlockKind.paragraph, text: 'Ghi chú'),
      DocBlock(id: 't1', kind: DocBlockKind.task, text: 'Gửi báo giá'),
      DocBlock(id: 't2', kind: DocBlockKind.task, text: 'Chốt lịch'),
    ]),
  };
  final saved = <NoteDocument>[];

  @override
  Future<NoteDocument> load(String id) async => docs[id]!;
  @override
  Future<NoteDocument> create(NoteDocument d) async => d;
  @override
  Future<NoteDocument> save(NoteDocument d) async {
    final out = d.copyWith(revision: d.revision + 1);
    saved.add(out);
    docs[d.id] = out;
    return out;
  }

  @override
  Future<void> discard(String id) async {}
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

const args = EditorArgs(noteId: 'n1');

Future<(ProviderContainer, Repo, EditorNotifier)> open({WorkspaceRole role = WorkspaceRole.owner}) async {
  final repo = Repo();
  final c = ProviderContainer(overrides: [noteDocumentsRepositoryProvider.overrideWithValue(repo), currentRoleProvider.overrideWith(() => _Role(role))]);
  addTearDown(c.dispose);
  c.listen(editorProvider(args), (_, _) {});
  await c.read(editorProvider(args).future);
  return (c, repo, c.read(editorProvider(args).notifier));
}

DayTask task(String block, {String note = 'n1', bool done = false, String title = 'x'}) => DayTask.dated(id: 'k-$block', title: title, dueDate: DateTime.utc(2026, 11, 20), done: done, noteId: note, blockId: block);

EditorState st(ProviderContainer c) => c.read(editorProvider(args)).requireValue;
Future<void> wait([int ms = 900]) => Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  test('việc xong trên lịch → khối tương ứng trong ghi chú xong và được tự lưu', () async {
    final (c, repo, n) = await open();
    expect(n.applyLinkedTasks([task('t1', done: true, title: 'Gửi báo giá')]), 1);
    expect(st(c).doc.blocks.firstWhere((b) => b.id == 't1').done, isTrue);
    expect(st(c).save, SaveStatus.saving);
    await settleFor(const Duration(milliseconds: 900));
    await waitUntil(() => repo.saved.isNotEmpty && st(c).save == SaveStatus.saved);
    expect(repo.saved.single.blocks.firstWhere((b) => b.id == 't1').done, isTrue);
    expect(st(c).save, SaveStatus.saved);
  });

  test('chỉ trạng thái xong đi theo chiều lịch → ghi chú; chữ của khối là của ghi chú (không bị tên việc ghi đè, tránh phá chữ đang gõ); nhiều việc cùng lúc', () async {
    final (c, _, n) = await open();
    expect(n.applyLinkedTasks([task('t1', title: 'Tên cũ trên lịch'), task('t2', done: true, title: 'Chốt lịch 28/10')]), 1);
    final b = {for (final x in st(c).doc.blocks) x.id: x};
    expect((b['t1']!.text, b['t1']!.done), ('Gửi báo giá', false));
    expect((b['t2']!.text, b['t2']!.done), ('Chốt lịch', true));
  });

  test('việc của ghi chú khác, việc tự do, khối đã mất hoặc không còn là việc: không đổi gì, không lưu', () async {
    final (c, repo, n) = await open();
    final before = st(c).doc;
    final free = DayTask.dated(id: 'f', title: 'Tự do', dueDate: DateTime.utc(2026, 11, 20));
    expect(n.applyLinkedTasks([task('t1', note: 'n2', done: true), task('zzz', done: true), task('p', done: true), free]), 0);
    expect(identical(st(c).doc, before), isTrue);
    await wait();
    expect(repo.saved, isEmpty);
  });

  test('đã khớp sẵn: không đổi, không lưu (không dội lại vòng đồng bộ)', () async {
    final (c, repo, n) = await open();
    final before = st(c).doc;
    expect(n.applyLinkedTasks([task('t1'), task('t2')]), 0);
    expect(identical(st(c).doc, before), isTrue);
    await wait();
    expect(repo.saved, isEmpty);
  });

  test('người chỉ xem/bình luận: không sửa ghi chú và không lỗi', () async {
    for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
      final (c, repo, n) = await open(role: role);
      final before = st(c).doc;
      expect(n.applyLinkedTasks([task('t1', done: true)]), 0, reason: '$role');
      expect(identical(st(c).doc, before), isTrue);
      await wait();
      expect(repo.saved, isEmpty);
    }
  });
}
