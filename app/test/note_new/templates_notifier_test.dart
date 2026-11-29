import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/models/builtin_templates.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/repositories/templates_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class FlakyTemplates implements TemplatesRepository {
  FlakyTemplates({this.fail = false});
  bool fail;
  final calls = <String>[];
  // Repository chỉ trả mẫu của team; mẫu có sẵn do notifier ghép vào.
  final List<NoteTemplate> items = [
    NoteTemplate(id: 'c1', name: 'Mẫu team', description: '', icon: 'star', colorIndex: 3, blocks: builtInTemplates.first.blocks, custom: true),
  ];

  void _check(String n) {
    if (fail) throw const TemplateException('Mất mạng');
    calls.add(n);
  }

  @override
  Future<List<NoteTemplate>> load() async => items;
  @override
  Future<NoteTemplate> create(String name, List<TemplateBlock> blocks) async {
    _check('create:$name');
    return NoteTemplate(id: 'n', name: name, description: '', icon: 'star', colorIndex: 3, blocks: blocks, custom: true);
  }

  @override
  Future<void> rename(String id, String name) async => _check('rename:$id:$name');
  @override
  Future<void> delete(String id) async => _check('delete:$id');
  @override
  Future<void> restore(NoteTemplate t, {required int index}) async => _check('restore:${t.id}@$index');
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<(ProviderContainer, FlakyTemplates)> make({bool fail = false, WorkspaceRole role = WorkspaceRole.owner}) async {
  final repo = FlakyTemplates(fail: fail);
  final c = ProviderContainer(overrides: [templatesRepositoryProvider.overrideWithValue(repo), currentRoleProvider.overrideWith(() => _Role(role))]);
  addTearDown(c.dispose);
  c.listen(templatesProvider, (_, _) {});
  await c.read(templatesProvider.future);
  return (c, repo);
}

List<String> names(ProviderContainer c) => c.read(templatesProvider).requireValue.map((t) => t.name).toList();

void main() {
  group('validateTemplateName', () {
    final existing = [builtInTemplates.first];
    test('rỗng, quá dài (đếm theo ký tự), trùng, hợp lệ', () {
      expect(validateTemplateName('  ', existing), 'Hãy nhập tên mẫu');
      expect(validateTemplateName('a' * 41, existing), 'Tên tối đa 40 ký tự, đang dư 1');
      expect(validateTemplateName('😀' * 40, existing), isNull);
      expect(validateTemplateName('  HỌP ', existing), 'Đã có mẫu tên này');
      expect(validateTemplateName('Họp', existing, exceptId: 'meeting'), isNull);
      expect(validateTemplateName('Họp 1-1', existing), isNull);
    });
  });

  test('tạo, đổi tên, xóa và hoàn tác', () async {
    final (c, repo) = await make();
    final n = c.read(templatesProvider.notifier);
    final created = await n.create(' Họp 1-1 ', builtInTemplates.first.blocks);
    expect(created.name, 'Họp 1-1');
    expect(names(c).last, 'Họp 1-1');
    await n.rename('c1', 'Mẫu team mới');
    expect(names(c), contains('Mẫu team mới'));
    final removed = await n.delete('c1');
    expect(names(c), isNot(contains('Mẫu team mới')));
    await n.undoDelete(removed.template, removed.index);
    expect(names(c), contains('Mẫu team mới'));
    expect(repo.calls, containsAllInOrder(['create:Họp 1-1', 'rename:c1:Mẫu team mới', 'delete:c1', 'restore:c1@0']));
  });

  test('mẫu có sẵn không đổi tên hay xóa được', () async {
    final (c, repo) = await make();
    final n = c.read(templatesProvider.notifier);
    await expectLater(n.rename('meeting', 'Khác'), throwsA(isA<TemplateException>()));
    await expectLater(n.delete('retro'), throwsA(isA<TemplateException>()));
    expect(repo.calls, isEmpty);
  });

  test('tên không hợp lệ bị chặn trong notifier', () async {
    final (c, repo) = await make();
    final n = c.read(templatesProvider.notifier);
    await expectLater(n.create('', const []), throwsA(isA<TemplateException>()));
    await expectLater(n.create('họp', const []), throwsA(isA<TemplateException>()));
    await expectLater(n.rename('c1', 'RETRO'), throwsA(isA<TemplateException>()));
    expect(repo.calls, isEmpty);
  });

  group('repository lỗi: hoàn lại danh sách', () {
    for (final (name, run) in <(String, Future<Object?> Function(TemplatesNotifier))>[
      ('create', (n) => n.create('Mới', const [])),
      ('rename', (n) => n.rename('c1', 'Đổi')),
      ('delete', (n) => n.delete('c1')),
      ('undoDelete', (n) => n.undoDelete(builtInTemplates.first.copyWith(name: 'Tạm'), 5)),
    ]) {
      test(name, () async {
        final (c, repo) = await make(fail: true);
        final before = names(c);
        await expectLater(run(c.read(templatesProvider.notifier)), throwsA(isA<TemplateException>()));
        expect(names(c), before);
        expect(repo.calls, isEmpty);
      });
    }
  });

  group('quyền trong notifier', () {
    for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
      test('${role.name} không tạo/sửa/xóa được', () async {
        final (c, repo) = await make(role: role);
        final n = c.read(templatesProvider.notifier);
        await expectLater(n.create('Mới', const []), throwsA(isA<TemplateException>()));
        await expectLater(n.rename('c1', 'Đổi'), throwsA(isA<TemplateException>()));
        await expectLater(n.delete('c1'), throwsA(isA<TemplateException>()));
        expect(repo.calls, isEmpty);
      });
    }

    test('editor, admin, owner thì được', () async {
      for (final role in [WorkspaceRole.editor, WorkspaceRole.admin, WorkspaceRole.owner]) {
        final (c, _) = await make(role: role);
        await c.read(templatesProvider.notifier).create('Mới ${role.name}', const []);
        expect(names(c).last, 'Mới ${role.name}');
      }
    });
  });

  group('mẫu có sẵn là nội dung sản phẩm, không phụ thuộc repository', () {
    test('luôn có đúng 4 mẫu có sẵn ở đầu danh sách, kể cả khi repository trống', () async {
      final (c, repo) = await make();
      repo.items.clear();
      c.invalidate(templatesProvider);
      await c.read(templatesProvider.future);
      final list = c.read(templatesProvider).requireValue;
      expect(list.map((t) => t.id), ['meeting', 'retro', 'todo', 'minutes']);
      expect(list.every((t) => !t.custom), isTrue);
    });

    test('mẫu của team nằm sau mẫu có sẵn; repository lỡ trả mẫu "có sẵn" thì bị bỏ', () async {
      final (c, repo) = await make();
      repo.items.add(builtInTemplates.first); // custom == false: không được nhân đôi
      c.invalidate(templatesProvider);
      await c.read(templatesProvider.future);
      final list = c.read(templatesProvider).requireValue;
      expect(list.map((t) => t.id), ['meeting', 'retro', 'todo', 'minutes', 'c1']);
    });

    test('4 mẫu có sẵn có nội dung', () {
      expect(builtInTemplates, hasLength(4));
      for (final t in builtInTemplates) {
        expect(t.blocks, isNotEmpty, reason: t.id);
        expect(t.name, isNotEmpty);
      }
    });
  });

  group('hoàn tác xóa trả mẫu về đúng vị trí', () {
    test('mẫu ở giữa trở lại giữa, không xuống cuối', () async {
      final (c, repo) = await make();
      final n = c.read(templatesProvider.notifier);
      await n.create('Hai', const []);
      await n.create('Ba', const []);
      final ids = c.read(templatesProvider).requireValue.map((t) => t.id).toList();
      expect(ids, ['meeting', 'retro', 'todo', 'minutes', 'c1', 'n', 'n']);
      final removed = await n.delete('c1'); // mẫu team đầu tiên (chỉ số 4)
      expect(removed.index, 4);
      await n.undoDelete(removed.template, removed.index);
      expect(c.read(templatesProvider).requireValue.map((t) => t.name).toList().sublist(4), ['Mẫu team', 'Hai', 'Ba']);
      expect(repo.calls.last, 'restore:c1@0');
    });

    test('chỉ số lạc quá giới hạn thì kẹp vào sau mẫu có sẵn / cuối danh sách', () async {
      final (c, _) = await make();
      final n = c.read(templatesProvider.notifier);
      final removed = await n.delete('c1');
      await n.undoDelete(removed.template.copyWith(name: 'Lại'), 0); // 0 sẽ chèn lên trên mẫu có sẵn nếu không kẹp
      expect(names(c).first, 'Họp', reason: 'mẫu có sẵn vẫn ở đầu');
      expect(names(c)[4], 'Lại');
    });
  });
}
