import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/utils/attachment_rules.dart';
import 'package:best_note/data/fake/fake_attachments_repository.dart';
import 'package:best_note/data/fake/fake_file_picker.dart';
import 'package:best_note/data/models/note_attachment.dart';
import 'package:best_note/data/providers/attachments_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/repositories/attachments_repository.dart';
import 'package:best_note/data/repositories/file_picker_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

/// Repository thất bại theo yêu cầu, để thử hoàn lại khi lỗi.
class _Failing extends FakeAttachmentsRepository {
  _Failing() : super(seed: false);
  bool fail = false;
  @override
  Future<void> remove(String id) async {
    if (fail) throw StateError('mất mạng');
    return super.remove(id);
  }

  @override
  Future<void> retry(String id) async {
    if (fail) throw StateError('mất mạng');
    return super.retry(id);
  }
}

Future<(ProviderContainer, _Failing)> open({WorkspaceRole role = WorkspaceRole.owner}) async {
  final repo = _Failing();
  final c = ProviderContainer(overrides: [
    attachmentsRepositoryProvider.overrideWithValue(repo),
    currentRoleProvider.overrideWith(() => _Role(role)),
  ]);
  addTearDown(c.dispose);
  c.listen(attachmentsProvider('n1'), (_, _) {});
  await c.read(attachmentsProvider('n1').future);
  return (c, repo);
}

List<NoteAttachment> items(ProviderContainer c) => c.read(attachmentsProvider('n1')).requireValue;

void main() {
  test('ban đầu rỗng, nạp theo ghi chú', () async {
    final (c, _) = await open();
    expect(items(c), isEmpty);
  });

  test('thêm: hiện ngay trong danh sách và trả về tệp', () async {
    final (c, _) = await open();
    final a = await c.read(attachmentsProvider('n1').notifier).add(name: 'Bao-gia.pdf', sizeBytes: 100);
    expect(items(c).map((e) => e.id), [a.id]);
  });

  test('thêm tệp không hợp lệ: ném AttachmentException và danh sách không đổi', () async {
    final (c, _) = await open();
    final n = c.read(attachmentsProvider('n1').notifier);
    await expectLater(n.add(name: 'x.exe', sizeBytes: 10), throwsA(isA<AttachmentException>().having((e) => e.problem, 'problem', AttachmentProblem.typeNotAllowed)));
    await expectLater(n.add(name: 'a.pdf', sizeBytes: attachmentMaxBytes + 1), throwsA(isA<AttachmentException>()));
    expect(items(c), isEmpty);
  });

  test('gỡ: biến mất ngay (lạc quan); lỗi thì hoàn lại đúng vị trí và ném lỗi', () async {
    final (c, repo) = await open();
    final n = c.read(attachmentsProvider('n1').notifier);
    final a = await n.add(name: 'a.pdf', sizeBytes: 10);
    final b = await n.add(name: 'b.pdf', sizeBytes: 10);
    final f = n.remove(a.id);
    expect(items(c).map((e) => e.id), [b.id]);
    await f;
    repo.fail = true;
    await expectLater(n.remove(b.id), throwsA(isA<StateError>()));
    expect(items(c).map((e) => e.id), [b.id]);
  });

  test('thử lại tệp thất bại: về chờ tải lên', () async {
    final (c, repo) = await open();
    final n = c.read(attachmentsProvider('n1').notifier);
    final a = await n.add(name: 'a.pdf', sizeBytes: 10);
    await repo.markFailed(a.id);
    c.invalidate(attachmentsProvider('n1'));
    await c.read(attachmentsProvider('n1').future);
    expect(items(c).single.status, AttachmentStatus.failed);
    await n.retry(a.id);
    expect(items(c).single.status, AttachmentStatus.local);
  });

  for (final role in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
    test('${role.name} không thêm/gỡ/thử lại được, dù gọi trực tiếp notifier', () async {
      final (c, repo) = await open(role: role);
      final n = c.read(attachmentsProvider('n1').notifier);
      final seeded = await repo.add('n1', name: 'a.pdf', sizeBytes: 10);
      c.invalidate(attachmentsProvider('n1'));
      await c.read(attachmentsProvider('n1').future);
      await expectLater(n.add(name: 'b.pdf', sizeBytes: 10), throwsA(isA<AttachmentDeniedException>()));
      await expectLater(n.remove(seeded.id), throwsA(isA<AttachmentDeniedException>()));
      await expectLater(n.retry(seeded.id), throwsA(isA<AttachmentDeniedException>()));
      expect(items(c).length, 1);
      expect((await repo.list('n1')).length, 1);
    });
  }

  for (final role in [WorkspaceRole.editor, WorkspaceRole.admin, WorkspaceRole.owner]) {
    test('${role.name} thêm được', () async {
      final (c, _) = await open(role: role);
      await c.read(attachmentsProvider('n1').notifier).add(name: 'a.pdf', sizeBytes: 10);
      expect(items(c).length, 1);
    });
  }

  group('bộ chọn tệp', () {
    test('bản giả: lần lượt các tệp mẫu (có cả tệp quá cỡ và loại bị từ chối)', () async {
      final p = FakeFilePicker();
      final names = [for (var i = 0; i < FakeFilePicker.samples.length; i++) (await p.pickFile())!.name];
      expect(names, FakeFilePicker.samples.map((e) => e.name));
      expect((await p.pickFile())!.name, FakeFilePicker.samples.first.name, reason: 'quay vòng');
    });
    test('bản giả: ảnh và máy ảnh; từ chối quyền thì ném PickerDeniedException', () async {
      final p = FakeFilePicker();
      expect((await p.pickImages()).single.name, FakeFilePicker.photos.first.name);
      expect((await p.takePhoto())!.name, startsWith('IMG_'));
      p.denied = true;
      await expectLater(p.pickImages(), throwsA(isA<PickerDeniedException>()));
      await expectLater(p.takePhoto(), throwsA(isA<PickerDeniedException>()));
    });
    test('ảnh mẫu đều là ảnh hợp lệ theo luật tệp', () {
      for (final f in FakeFilePicker.photos) {
        expect(checkAttachment(name: f.name, sizeBytes: f.sizeBytes), isNull, reason: f.name);
        expect(isImageName(f.name), isTrue);
      }
    });
    test('release có bộ chọn thật (không null, không phải bản giả), debug/test có bản giả', () {
      final dbg = ProviderContainer();
      addTearDown(dbg.dispose);
      expect(dbg.read(filePickerProvider), isA<FakeFilePicker>());
      final rel = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(true)]);
      addTearDown(rel.dispose);
      expect(rel.read(filePickerProvider), isNotNull);
      expect(rel.read(filePickerProvider), isNot(isA<FakeFilePicker>()));
    });
  });
}
