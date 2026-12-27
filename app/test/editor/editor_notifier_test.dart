import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

import '../support/wait_until.dart';

/// Repository không độ trễ, đếm số lần gọi.
class Repo implements NoteDocumentsRepository {
  final docs = <String, NoteDocument>{
    'n1': const NoteDocument(id: 'n1', revision: 1, title: 'Cũ', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Một'), DocBlock(id: 'b', kind: DocBlockKind.task, text: 'Việc')]),
  };
  final saved = <NoteDocument>[];
  var creates = 0, discards = 0;
  bool fail = false;

  /// Độ trễ thật của mỗi lần lưu (mô phỏng mạng chậm).
  Duration latency = Duration.zero;
  var revision = 1;

  @override
  Future<NoteDocument> load(String id) async => docs[id] ?? (throw const DocumentException('không có', noAccess: true));
  @override
  Future<NoteDocument> create(NoteDocument d) async {
    if (fail) throw const DocumentException('lỗi');
    creates++;
    final c = d.copyWith(id: 'new$creates', revision: 1);
    docs[c.id] = c;
    return c;
  }

  @override
  Future<NoteDocument> save(NoteDocument d) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (fail) throw const DocumentException('lỗi');
    final cur = docs[d.id];
    if (cur != null && cur.revision != d.revision) throw DocumentException.conflict(cur);
    final out = d.copyWith(revision: d.revision + 1);
    saved.add(out);
    docs[d.id] = out;
    return out;
  }

  @override
  Future<void> discard(String id) async {
    discards++;
    docs.remove(id);
  }
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  @override
  bool build() => true;
}

Future<(ProviderContainer, Repo, EditorNotifier)> open(EditorArgs args, {WorkspaceRole role = WorkspaceRole.owner, bool offline = false, List<Override> extra = const []}) async {
  final repo = Repo();
  final c = ProviderContainer(overrides: [
    noteDocumentsRepositoryProvider.overrideWithValue(repo),
    currentRoleProvider.overrideWith(() => _Role(role)),
    if (offline) offlineProvider.overrideWith(_Offline.new),
    ...extra,
  ]);
  addTearDown(c.dispose);
  c.listen(editorProvider(args), (_, _) {}); // giữ sống như khi màn hình đang mở
  await c.read(editorProvider(args).future);
  return (c, repo, c.read(editorProvider(args).notifier));
}

const existing = EditorArgs(noteId: 'n1');
Future<void> wait([int ms = 800]) => Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  EditorState st(ProviderContainer c, EditorArgs a) => c.read(editorProvider(a)).requireValue;

  group('mở ghi chú', () {
    test('ghi chú có sẵn: đọc từ repository, đã lưu', () async {
      final (c, _, _) = await open(existing);
      expect(st(c, existing).doc.title, 'Cũ');
      expect(st(c, existing).save, SaveStatus.saved);
      expect(st(c, existing).isNew, isFalse);
    });

    test('ghi chú mới: trống / checklist / từ mẫu có sẵn / mẫu lạ thành trống', () async {
      var a = const EditorArgs();
      var (c, _, _) = await open(a);
      expect(st(c, a).isNew, isTrue);
      expect(st(c, a).doc.blocks.single.kind, DocBlockKind.paragraph);

      a = const EditorArgs(start: 'checklist', folderId: 'f3');
      (c, _, _) = await open(a);
      expect(st(c, a).doc.blocks.single.kind, DocBlockKind.task);
      expect(st(c, a).doc.folderId, 'f3');

      a = const EditorArgs(start: 'template', templateId: 'meeting');
      (c, _, _) = await open(a);
      expect(st(c, a).doc.title, 'Họp: [Chủ đề]');
      expect(st(c, a).doc.blocks.first.kind, DocBlockKind.heading);
      expect(st(c, a).doc.blocks.first.text, 'Thời gian');
      expect(st(c, a).doc.blocks.last.kind, DocBlockKind.task);

      a = const EditorArgs(start: 'template', templateId: 'khong-co');
      (c, _, _) = await open(a);
      expect(st(c, a).doc.title, '');
      expect(st(c, a).doc.blocks.single.kind, DocBlockKind.paragraph);
    });

    test('lỗi tải được báo, không quyền xem có cờ noAccess', () async {
      final repo = Repo();
      final c = ProviderContainer(overrides: [noteDocumentsRepositoryProvider.overrideWithValue(repo)]);
      addTearDown(c.dispose);
      c.listen(editorProvider(const EditorArgs(noteId: 'khong-co')), (_, _) {}, onError: (_, _) {});
      await expectLater(c.read(editorProvider(const EditorArgs(noteId: 'khong-co')).future), throwsA(isA<DocumentException>().having((e) => e.noAccess, 'noAccess', isTrue)));
    });
  });

  group('sửa nội dung', () {
    test('tiêu đề, chữ, loại khối, tích việc, chèn, di chuyển, xóa', () async {
      final (c, _, n) = await open(existing);
      n.setTitle('Mới');
      n.setText('a', 'Hai');
      n.setKind('a', DocBlockKind.heading);
      n.toggleDone('b');
      final id = n.insertAfter('a', DocBlockKind.task);
      var d = st(c, existing).doc;
      expect(d.title, 'Mới');
      expect(d.blocks.map((b) => b.id).toList(), ['a', id, 'b']);
      expect(d.blocks.first.kind, DocBlockKind.heading);
      expect(d.blocks.last.done, isTrue);
      n.move('b', -1);
      expect(st(c, existing).doc.blocks.map((b) => b.id).toList(), ['a', 'b', id]);
      n.move('a', -1); // đã ở đầu: không đổi
      expect(st(c, existing).doc.blocks.first.id, 'a');
      n.remove(id);
      expect(st(c, existing).doc.blocks.map((b) => b.id).toList(), ['a', 'b']);
      n.setKind('b', DocBlockKind.paragraph);
      d = st(c, existing).doc;
      expect(d.blocks.last.done, isFalse, reason: 'đổi sang đoạn thì bỏ trạng thái tích');
    });

    test('toggleDone không tác dụng lên đoạn; xóa khối cuối chỉ xóa chữ', () async {
      final (c, _, n) = await open(existing);
      n.toggleDone('a');
      expect(st(c, existing).doc.blocks.first.done, isFalse);
      n.remove('a');
      n.remove('b');
      expect(st(c, existing).doc.blocks, hasLength(1));
      expect(st(c, existing).doc.blocks.single.text, '');
      expect(st(c, existing).doc.blocks.single.done, isFalse);
    });

    test('tiến độ việc chỉ đếm việc có chữ', () async {
      final (c, _, n) = await open(existing);
      n.insertAfter('b', DocBlockKind.task); // việc trống
      n.toggleDone('b');
      final d = st(c, existing).doc;
      expect(d.taskTotal, 1);
      expect(d.taskDone, 1);
    });
  });

  group('tự lưu', () {
    test('nhiều lần sửa liên tiếp gộp thành một lần lưu với nội dung mới nhất', () async {
      final (c, repo, n) = await open(existing);
      n.setText('a', 'x');
      n.setText('a', 'xy');
      n.setText('a', 'xyz');
      expect(st(c, existing).save, SaveStatus.saving);
      expect(repo.saved, isEmpty, reason: 'chưa tới hạn debounce');
      await settleFor(const Duration(milliseconds: 800));
      await waitUntil(() => repo.saved.isNotEmpty && st(c, existing).save == SaveStatus.saved);
      expect(repo.saved, hasLength(1));
      expect(repo.saved.single.blocks.first.text, 'xyz');
      expect(st(c, existing).save, SaveStatus.saved);
    });

    test('flush lưu ngay, không chờ debounce', () async {
      final (c, repo, n) = await open(existing);
      n.setTitle('Lưu ngay');
      await n.flush();
      expect(repo.saved.single.title, 'Lưu ngay');
      expect(st(c, existing).save, SaveStatus.saved);
    });

    test('ngoại tuyến: lưu trên máy và hiện "chờ đồng bộ"', () async {
      final (c, repo, n) = await open(existing, offline: true);
      n.setTitle('Offline');
      await n.flush();
      expect(repo.saved, hasLength(1));
      expect(st(c, existing).save, SaveStatus.pending);
    });

    test('lỗi lưu: giữ nguyên chữ, trạng thái failed, thử lại thành công', () async {
      final (c, repo, n) = await open(existing);
      repo.fail = true;
      n.setTitle('Không mất');
      await n.flush();
      expect(st(c, existing).save, SaveStatus.failed);
      expect(st(c, existing).doc.title, 'Không mất');
      repo.fail = false;
      await n.retrySave();
      expect(st(c, existing).save, SaveStatus.saved);
      expect(repo.saved.single.title, 'Không mất');
    });
  });

  group('ghi chú mới', () {
    const a = EditorArgs();
    test('còn trống thì không bao giờ tạo, dù đóng hay chờ', () async {
      final (c, repo, n) = await open(a);
      n.setText(st(c, a).doc.blocks.first.id, '   ');
      await wait();
      await n.close();
      expect(repo.creates, 0);
      expect(repo.saved, isEmpty);
    });

    test('gõ chữ thì tạo một lần rồi các lần sau là lưu; id được giữ', () async {
      final (c, repo, n) = await open(a);
      n.setTitle('Tiêu đề');
      await n.flush();
      expect(repo.creates, 1);
      expect(st(c, a).doc.id, 'new1');
      n.setTitle('Tiêu đề 2');
      await n.flush();
      expect(repo.creates, 1);
      expect(repo.saved.single.title, 'Tiêu đề 2');
    });

    test('đã tạo rồi xóa hết chữ rồi thoát thì bỏ ghi chú', () async {
      final (c, repo, n) = await open(a);
      n.setTitle('Tạm');
      await n.flush();
      n.setTitle('');
      await n.close();
      expect(repo.discards, 1);
      expect(repo.docs.containsKey('new1'), isFalse);
      expect(st(c, a).doc.isEmpty, isTrue);
    });

    test('mẫu còn nguyên chữ mẫu thì được tạo (không phải ghi chú trống)', () async {
      const t = EditorArgs(start: 'template', templateId: 'todo');
      final (_, repo, n) = await open(t);
      await n.flush();
      // flush chỉ lưu khi có thay đổi; mẫu chưa sửa thì chưa tạo, sửa một chữ là tạo
      expect(repo.creates, 0);
      n.setTitle('Tuần này');
      await n.flush();
      expect(repo.creates, 1);
    });
  });

  group('quyền', () {
    for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
      test('${role.name} không sửa được, không có lần lưu nào', () async {
        final (c, repo, n) = await open(existing, role: role);
        expect(() => n.setTitle('x'), throwsA(isA<DocumentException>()));
        expect(() => n.setText('a', 'x'), throwsA(isA<DocumentException>()));
        expect(() => n.toggleDone('b'), throwsA(isA<DocumentException>()));
        expect(() => n.insertAfter('a', DocBlockKind.task), throwsA(isA<DocumentException>()));
        expect(() => n.remove('a'), throwsA(isA<DocumentException>()));
        expect(() => n.move('a', 1), throwsA(isA<DocumentException>()));
        await wait();
        expect(repo.saved, isEmpty);
        expect(st(c, existing).doc.title, 'Cũ');
      });
    }

    test('editor, admin, owner sửa được', () async {
      for (final role in [WorkspaceRole.editor, WorkspaceRole.admin, WorkspaceRole.owner]) {
        final (c, _, n) = await open(existing, role: role);
        n.setTitle('ok ${role.name}');
        expect(st(c, existing).doc.title, 'ok ${role.name}');
      }
    });
  });

  group('thoát khi đang có lần lưu chạy dở (không mất chữ)', () {
    test('gõ thêm trong lúc lưu rồi thoát ngay: nội dung cuối cùng vẫn vào repository', () async {
      final (c, repo, n) = await open(existing);
      repo.latency = const Duration(milliseconds: 300);
      n.setTitle('Lần một');
      await wait(750); // debounce xong, lần lưu đầu đang chạy (300 ms)
      expect(repo.saved, isEmpty, reason: 'lần lưu đầu chưa xong');
      n.setTitle('Lần hai - gõ thêm trong lúc lưu');
      final ok = await n.close();
      expect(ok, isTrue);
      expect(repo.docs['n1']!.title, 'Lần hai - gõ thêm trong lúc lưu');
      expect(st(c, existing).save, SaveStatus.saved);
    });

    test('gõ nhiều lần liên tiếp trong lúc lưu: lưu lặp tới khi hết thay đổi, không có hai lần lưu song song', () async {
      final (_, repo, n) = await open(existing);
      repo.latency = const Duration(milliseconds: 200);
      n.setTitle('a');
      final f1 = n.flush();
      n.setTitle('ab');
      final f2 = n.flush();
      n.setTitle('abc');
      await Future.wait([f1, f2, n.flush()]);
      expect(repo.docs['n1']!.title, 'abc');
    });

    test('flush không còn thay đổi thì không lưu thêm', () async {
      final (_, repo, n) = await open(existing);
      await n.flush();
      expect(repo.saved, isEmpty);
    });
  });

  group('thoát khi lưu lỗi hoặc xung đột', () {
    test('close trả false khi lưu lỗi và giữ nguyên chữ; trả true khi ổn', () async {
      final (c, repo, n) = await open(existing);
      repo.fail = true;
      n.setTitle('Chưa lưu');
      expect(await n.close(), isFalse);
      expect(st(c, existing).doc.title, 'Chưa lưu');
      expect(st(c, existing).save, SaveStatus.failed);
      repo.fail = false;
      await n.retrySave();
      expect(await n.close(), isTrue);
    });

    test('close không bỏ ghi chú mới khi lưu lỗi', () async {
      const a = EditorArgs();
      final (c, repo, n) = await open(a);
      repo.fail = true;
      n.setTitle('Nháp');
      expect(await n.close(), isFalse);
      expect(repo.discards, 0);
      expect(st(c, a).doc.title, 'Nháp');
    });
  });

  group('xung đột phiên bản', () {
    test('save mang revision cũ thì báo xung đột, giữ chữ của mình, chưa ghi đè', () async {
      final (c, repo, n) = await open(existing);
      repo.docs['n1'] = repo.docs['n1']!.copyWith(title: 'Máy khác', revision: 5);
      n.setTitle('Của tôi');
      await n.flush();
      expect(st(c, existing).save, SaveStatus.conflict);
      expect(st(c, existing).doc.title, 'Của tôi');
      expect(repo.docs['n1']!.title, 'Máy khác', reason: 'không ghi đè im lặng');
      expect(n.remote!.revision, 5);
      expect(await n.close(), isFalse);
    });

    test('giữ bản của tôi: ghi đè lên revision mới nhất', () async {
      final (c, repo, n) = await open(existing);
      repo.docs['n1'] = repo.docs['n1']!.copyWith(title: 'Máy khác', revision: 5);
      n.setTitle('Của tôi');
      await n.flush();
      await n.resolveConflict(keepMine: true);
      expect(repo.docs['n1']!.title, 'Của tôi');
      expect(repo.docs['n1']!.revision, 6);
      expect(st(c, existing).save, SaveStatus.saved);
      expect(n.remote, isNull);
    });

    test('dùng bản mới: thay nội dung bằng bản từ máy chủ, bỏ chữ của mình', () async {
      final (c, repo, n) = await open(existing);
      repo.docs['n1'] = repo.docs['n1']!.copyWith(title: 'Máy khác', revision: 5);
      n.setTitle('Của tôi');
      await n.flush();
      await n.resolveConflict(keepMine: false);
      expect(st(c, existing).doc.title, 'Máy khác');
      expect(st(c, existing).doc.revision, 5);
      expect(st(c, existing).save, SaveStatus.saved);
      expect(await n.close(), isTrue);
    });

    test('revision được cập nhật sau mỗi lần lưu nên các lần lưu liên tiếp không tự xung đột', () async {
      final (c, repo, n) = await open(existing);
      n.setTitle('1');
      await n.flush();
      n.setTitle('2');
      await n.flush();
      n.setTitle('3');
      await n.flush();
      expect(st(c, existing).save, SaveStatus.saved);
      expect(repo.docs['n1']!.revision, 4);
      expect(st(c, existing).doc.revision, 4);
    });
  });
}
