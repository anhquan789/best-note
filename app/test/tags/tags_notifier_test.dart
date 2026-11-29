import 'dart:async';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/repositories/tags_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

class FlakyTags implements TagsRepository {
  FlakyTags({this.fail = false});
  bool fail;
  bool slow = false;
  final _gate = Completer<void>();
  void release() => _gate.complete();
  final calls = <String>[];
  List<Tag> items = const [
    Tag(id: 'a', name: 'kế-hoạch', colorIndex: 0, count: 2),
    Tag(id: 'b', name: 'retro', colorIndex: 1, count: 1),
  ];

  void _check(String n) {
    if (fail) throw const TagException('Mất mạng');
    calls.add(n);
  }

  @override
  Future<List<Tag>> load() async => items;
  @override
  Future<Tag> create(String name, int colorIndex) async {
    if (slow) await _gate.future;
    _check('create:$name');
    return Tag(id: 'n', name: name, colorIndex: colorIndex, count: 0);
  }

  @override
  Future<void> update(String id, {required String name, required int colorIndex}) async => _check('update:$id:$name');
  @override
  Future<void> delete(String id) async => _check('delete:$id');
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class CountingNotes extends FakeNotesRepository {
  int loads = 0;
  @override
  Future<NotesSnapshot> loadNotes() {
    loads++;
    return super.loadNotes();
  }
}

Future<(ProviderContainer, FlakyTags)> make({bool fail = false, WorkspaceRole role = WorkspaceRole.owner, List<Override> extra = const []}) async {
  final repo = FlakyTags(fail: fail);
  final c = ProviderContainer(overrides: [tagsRepositoryProvider.overrideWithValue(repo), currentRoleProvider.overrideWith(() => _Role(role)), ...extra]);
  addTearDown(c.dispose);
  await c.read(tagsProvider.future);
  return (c, repo);
}

List<String> names(ProviderContainer c) => c.read(tagsProvider).requireValue.map((t) => t.name).toList();

void main() {
  const existing = [Tag(id: 'a', name: 'kế-hoạch', colorIndex: 0, count: 1)];

  group('chuẩn hóa và kiểm tên', () {
    test('bỏ #, khoảng trắng và gạch dưới thành gạch ngang, chữ thường', () {
      expect(normalizeTagName('  #Kế Hoạch_Q4 '), 'kế-hoạch-q4');
      expect(normalizeTagName('設計'), '設計');
    });

    test('rỗng, quá dài (đếm theo ký tự), trùng, hợp lệ', () {
      expect(validateTagName('  # ', existing), 'Hãy nhập tên thẻ');
      expect(validateTagName('a' * 25, existing), 'Tên tối đa 24 ký tự, đang dư 1');
      expect(validateTagName('😀' * 24, existing), isNull);
      expect(validateTagName('😀' * 25, existing), isNotNull);
      expect(validateTagName('#Kế Hoạch', existing), 'Đã có thẻ này');
      expect(validateTagName('kế-hoạch', existing, exceptId: 'a'), isNull);
      expect(validateTagName('mới', existing), isNull);
    });
  });

  test('tạo (chuẩn hóa tên, chọn màu theo thứ tự), sửa, xóa', () async {
    final (c, repo) = await make();
    final n = c.read(tagsProvider.notifier);
    final t = await n.create(' #Khách Hàng ');
    expect(t.name, 'khách-hàng');
    expect(names(c), ['kế-hoạch', 'retro', 'khách-hàng']);
    await n.edit('b', 'Retro Mới', 4);
    expect(c.read(tagsProvider).requireValue[1].name, 'retro-mới');
    await n.delete('a');
    expect(names(c), ['retro-mới', 'khách-hàng']);
    expect(repo.calls, containsAll(['create:khách-hàng', 'update:b:retro-mới', 'delete:a']));
  });

  test('tên không hợp lệ bị chặn trong notifier, không gọi repository', () async {
    final (c, repo) = await make();
    final n = c.read(tagsProvider.notifier);
    await expectLater(n.create('  '), throwsA(isA<TagException>()));
    await expectLater(n.create('#Retro'), throwsA(isA<TagException>()));
    await expectLater(n.edit('a', 'retro', 0), throwsA(isA<TagException>()));
    expect(repo.calls, isEmpty);
    expect(names(c), ['kế-hoạch', 'retro']);
  });

  group('repository lỗi: hoàn lại danh sách', () {
    for (final (name, run) in <(String, Future<Object?> Function(TagsNotifier))>[
      ('create', (n) => n.create('mới')),
      ('edit', (n) => n.edit('a', 'đổi', 2)),
      ('delete', (n) => n.delete('a')),
    ]) {
      test(name, () async {
        final (c, repo) = await make(fail: true);
        await expectLater(run(c.read(tagsProvider.notifier)), throwsA(isA<TagException>()));
        expect(names(c), ['kế-hoạch', 'retro']);
        expect(repo.calls, isEmpty);
      });
    }
  });

  test('tạo khi danh sách đổi trong lúc chờ: ghép vào danh sách hiện tại', () async {
    final repo = FlakyTags()..slow = true;
    final c = ProviderContainer(overrides: [tagsRepositoryProvider.overrideWithValue(repo), currentRoleProvider.overrideWith(() => _Role(WorkspaceRole.owner))]);
    addTearDown(c.dispose);
    await c.read(tagsProvider.future);
    final n = c.read(tagsProvider.notifier);
    final creating = n.create('mới');
    await n.edit('a', 'kế-hoạch-2', 3); // đổi trong lúc chờ
    repo.release();
    await creating;
    expect(names(c), ['kế-hoạch-2', 'retro', 'mới']);
  });

  group('quyền được kiểm trong notifier', () {
    for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
      test('${role.name} không tạo/sửa/xóa được, repository không bị gọi', () async {
        final (c, repo) = await make(role: role);
        final n = c.read(tagsProvider.notifier);
        await expectLater(n.create('mới'), throwsA(isA<TagException>()));
        await expectLater(n.edit('a', 'đổi', 0), throwsA(isA<TagException>()));
        await expectLater(n.delete('a'), throwsA(isA<TagException>()));
        expect(repo.calls, isEmpty);
      });
    }

    test('editor, admin, owner thì được', () async {
      for (final role in [WorkspaceRole.editor, WorkspaceRole.admin, WorkspaceRole.owner]) {
        final (c, _) = await make(role: role);
        await c.read(tagsProvider.notifier).create('mới-${role.name}');
        expect(names(c).last, 'mới-${role.name}');
      }
    });
  });

  group('xóa thẻ làm mới danh sách ghi chú', () {
    test('notesProvider tải lại sau khi xóa thành công, không đổi khi lỗi', () async {
      final notes = CountingNotes();
      final (c, _) = await make(extra: [notesRepositoryProvider.overrideWithValue(notes)]);
      final sub = c.listen(notesProvider, (_, _) {});
      await c.read(notesProvider.future);
      expect(notes.loads, 1);
      await c.read(tagsProvider.notifier).delete('a');
      await c.read(notesProvider.future);
      expect(notes.loads, 2);
      sub.close();

      final notes2 = CountingNotes();
      final (c2, _) = await make(fail: true, extra: [notesRepositoryProvider.overrideWithValue(notes2)]);
      final sub2 = c2.listen(notesProvider, (_, _) {});
      await c2.read(notesProvider.future);
      await expectLater(c2.read(tagsProvider.notifier).delete('a'), throwsA(isA<TagException>()));
      expect(notes2.loads, 1);
      sub2.close();
    });
  });
}
