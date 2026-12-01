import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

/// Repository tuân theo hợp đồng: dùng id máy khách, tạo lại cùng id trả bản đang lưu (không ghi đè).
class _Repo implements NoteDocumentsRepository {
  final docs = <String, NoteDocument>{};
  final createdIds = <String>[];

  /// Số lần create đầu tiên sẽ ném lỗi TRƯỚC khi lưu (mất mạng khi gửi).
  var failBefore = 0;

  /// Số lần create đầu tiên sẽ lưu rồi mới ném lỗi (máy chủ đã nhận, phản hồi bị mất).
  var failAfter = 0;

  @override
  Future<NoteDocument> load(String id) async => docs[id] ?? (throw const DocumentException('không có'));

  @override
  Future<NoteDocument> create(NoteDocument d) async {
    createdIds.add(d.id);
    if (failBefore > 0) {
      failBefore--;
      throw const DocumentException('mất mạng');
    }
    final cur = docs[d.id];
    final out = cur ?? d.copyWith(revision: d.revision + 1);
    docs[d.id] = out;
    if (failAfter > 0) {
      failAfter--;
      throw const DocumentException('mất phản hồi');
    }
    return out;
  }

  @override
  Future<NoteDocument> save(NoteDocument d) async {
    final cur = docs[d.id];
    if (cur == null) throw const DocumentException('không có');
    if (cur.revision != d.revision) throw DocumentException.conflict(cur);
    return docs[d.id] = d.copyWith(revision: d.revision + 1);
  }

  @override
  Future<void> discard(String id) async => docs.remove(id);
}

class _Role extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

const _args = EditorArgs();

Future<(ProviderContainer, _Repo, EditorNotifier)> _open({String Function()? ids}) async {
  final repo = _Repo();
  final c = ProviderContainer(overrides: [
    noteDocumentsRepositoryProvider.overrideWithValue(repo),
    currentRoleProvider.overrideWith(_Role.new),
    if (ids != null) noteIdProvider.overrideWithValue(ids),
  ]);
  addTearDown(c.dispose);
  c.listen(editorProvider(_args), (_, _) {});
  await c.read(editorProvider(_args).future);
  return (c, repo, c.read(editorProvider(_args).notifier));
}

EditorState _st(ProviderContainer c) => c.read(editorProvider(_args)).requireValue;

void main() {
  test('bản nháp mới có ngay id UUID do máy khách sinh; vẫn là "mới" vì chưa lưu', () async {
    final (c, repo, _) = await _open();
    expect(_st(c).doc.id, matches(RegExp(r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$')));
    expect(_st(c).isNew, isTrue);
    expect(repo.docs, isEmpty);
  });

  test('hai bản nháp khác nhau có id khác nhau', () async {
    final (c1, _, _) = await _open();
    final (c2, _, _) = await _open();
    expect(_st(c1).doc.id, isNot(_st(c2).doc.id));
  });

  test('bản nháp trống không được tạo dù đã có id', () async {
    final (c, repo, n) = await _open(ids: () => 'id-1');
    await n.flush();
    await n.close();
    expect(repo.createdIds, isEmpty);
    expect(repo.docs, isEmpty);
  });

  test('gõ chữ thì tạo bằng đúng id đó, lần sau là lưu (không tạo lại), id không đổi', () async {
    final (c, repo, n) = await _open(ids: () => 'id-1');
    n.setTitle('A');
    await n.flush();
    expect(repo.createdIds, ['id-1']);
    expect(_st(c).isNew, isFalse);
    n.setTitle('B');
    await n.flush();
    expect(repo.createdIds, ['id-1']);
    expect(repo.docs['id-1']!.title, 'B');
    expect(_st(c).doc.id, 'id-1');
  });

  test('tạo lỗi (mất mạng) rồi thử lại: dùng lại CÙNG id, kết quả đúng một ghi chú', () async {
    final (c, repo, n) = await _open(ids: () => 'id-1');
    repo.failBefore = 1;
    n.setTitle('A');
    await n.flush();
    expect(_st(c).save, SaveStatus.failed);
    expect(_st(c).isNew, isTrue);
    await n.retrySave();
    expect(repo.createdIds, ['id-1', 'id-1']);
    expect(repo.docs.keys, ['id-1']);
    expect(_st(c).save, SaveStatus.saved);
    expect(_st(c).isNew, isFalse);
  });

  test('máy chủ đã nhận nhưng phản hồi bị mất: thử lại không tạo trùng và khớp revision đã lưu', () async {
    final (c, repo, n) = await _open(ids: () => 'id-1');
    repo.failAfter = 1;
    n.setTitle('A');
    await n.flush();
    expect(_st(c).save, SaveStatus.failed);
    await n.retrySave();
    expect(repo.docs.keys, ['id-1']);
    expect(_st(c).save, SaveStatus.saved);
    expect(_st(c).doc.revision, repo.docs['id-1']!.revision);
    // sửa tiếp không bị xung đột giả
    n.setTitle('B');
    await n.flush();
    expect(_st(c).save, SaveStatus.saved);
    expect(repo.docs['id-1']!.title, 'B');
  });
}
