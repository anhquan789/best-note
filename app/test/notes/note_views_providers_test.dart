import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/notes/note_views.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/providers/note_views_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const u = NoteUser('Quân Phạm', 'Q', 0);
final now = DateTime.utc(2026, 12, 5, 2);
DateTime vnTime(int d, int h) => DateTime.utc(2026, 12, d, h).subtract(const Duration(hours: 7));

NoteItem n(String id, {bool pinned = false, List<String> tags = const [], bool check = false, DateTime? at, String preview = 'nội dung'}) =>
    NoteItem(id: id, title: id.toUpperCase(), preview: preview, time: NoteTime.none, pinned: pinned, folderId: '', tagIds: tags, by: u, collab: 0, colorIndex: 0, updatedAtUtc: at, hasChecklist: check);

class _Repo implements NotesRepository {
  _Repo(this.notes);
  final List<NoteItem> notes;
  @override
  Future<NotesSnapshot> loadNotes() async => NotesSnapshot(notes: notes);
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

Future<(ProviderContainer, SharedPreferences)> boot({WorkspaceRole role = WorkspaceRole.editor, Map<String, Object> saved = const {}, List<NoteItem>? notes}) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  return (_make(prefs, role: role, notes: notes), prefs);
}

ProviderContainer _make(SharedPreferences prefs, {WorkspaceRole role = WorkspaceRole.editor, List<NoteItem>? notes}) {
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    currentRoleProvider.overrideWith(() => _Role(role)),
    clockProvider.overrideWithValue(() => now),
    notesRepositoryProvider.overrideWithValue(_Repo(notes ?? [n('a', pinned: true, check: true, at: vnTime(5, 8)), n('b', tags: ['t1'], at: vnTime(1, 8)), n('c', at: vnTime(4, 9), check: true)])),
  ]);
  addTearDown(c.dispose);
  c.listen(smartFoldersProvider, (_, _) {});
  return c;
}

Future<void> flush() => Future<void>.delayed(Duration.zero);

void main() {
  group('thư mục thông minh', () {
    test('chưa lưu gì: có hai thư mục gợi ý hợp lệ (Việc cần làm, Mới sửa tuần này)', () async {
      final (c, _) = await boot();
      final names = c.read(smartFoldersProvider).map((f) => f.name).toList();
      expect(names, ['Việc cần làm', 'Mới sửa tuần này']);
      for (final f in c.read(smartFoldersProvider)) {
        expect(validateSmartFolder(name: f.name, rules: f.rules), isNull);
      }
    });
    test('tạo thư mục: tên đã chuẩn hóa, lưu bền, container mới đọc lại đúng', () async {
      final (c, prefs) = await boot();
      final f = c.read(smartFoldersProvider.notifier).add(name: '  Ưu   tiên ', rules: const [TagRule('t1'), PinnedRule()], matchAll: false);
      expect(f.name, 'Ưu tiên');
      await flush();
      final c2 = _make(prefs);
      c2.read(smartFoldersProvider);
      final back = c2.read(smartFoldersProvider).firstWhere((x) => x.id == f.id);
      expect((back.name, back.matchAll), ('Ưu tiên', false));
      expect(back.rules, const [TagRule('t1'), PinnedRule()]);
    });
    test('tên rỗng: dùng tên mặc định', () async {
      final (c, _) = await boot();
      expect(c.read(smartFoldersProvider.notifier).add(name: '  ', rules: const [PinnedRule()]).name, 'Thư mục thông minh');
    });
    test('không hợp lệ bị từ chối, danh sách không đổi', () async {
      final (c, _) = await boot();
      final nf = c.read(smartFoldersProvider.notifier);
      final before = c.read(smartFoldersProvider).length;
      void expectErr(void Function() f, SmartFolderError e) => expect(f, throwsA(isA<SmartFolderException>().having((x) => x.error, 'error', e)));
      expectErr(() => nf.add(name: 'X', rules: const []), SmartFolderError.noRules);
      expectErr(() => nf.add(name: 'a' * 41, rules: const [PinnedRule()]), SmartFolderError.nameTooLong);
      expectErr(() => nf.add(name: 'X', rules: const [EditedWithinRule(0)]), SmartFolderError.badDays);
      expectErr(() => nf.add(name: 'X', rules: [EditedBetweenRule(DateTime(2026, 12, 5), DateTime(2026, 12, 1))]), SmartFolderError.badRange);
      expect(c.read(smartFoldersProvider).length, before);
    });
    test('người xem và người bình luận không tạo/xóa được', () async {
      for (final r in [WorkspaceRole.viewer, WorkspaceRole.commenter]) {
        final (c, _) = await boot(role: r);
        final nf = c.read(smartFoldersProvider.notifier);
        expect(() => nf.add(name: 'X', rules: const [PinnedRule()]), throwsA(isA<SmartFolderException>().having((x) => x.error, 'error', SmartFolderError.forbidden)), reason: '$r');
        expect(() => nf.remove(c.read(smartFoldersProvider).first.id), throwsA(isA<SmartFolderException>()), reason: '$r');
      }
    });
    test('xóa thư mục; xóa mã không có: notFound', () async {
      final (c, _) = await boot();
      final nf = c.read(smartFoldersProvider.notifier);
      final id = c.read(smartFoldersProvider).first.id;
      nf.remove(id);
      expect(c.read(smartFoldersProvider).any((f) => f.id == id), isFalse);
      expect(() => nf.remove('khong-co'), throwsA(isA<SmartFolderException>().having((x) => x.error, 'error', SmartFolderError.notFound)));
    });
    test('xóa hết rồi mở lại: vẫn rỗng (không tự đặt lại gợi ý)', () async {
      final (c, prefs) = await boot();
      final nf = c.read(smartFoldersProvider.notifier);
      for (final f in List.of(c.read(smartFoldersProvider))) {
        nf.remove(f.id);
      }
      await flush();
      expect(_make(prefs).read(smartFoldersProvider), isEmpty);
    });
    test('giới hạn số thư mục', () async {
      final (c, _) = await boot();
      final nf = c.read(smartFoldersProvider.notifier);
      while (c.read(smartFoldersProvider).length < smartFolderMax) {
        nf.add(name: 'F${c.read(smartFoldersProvider).length}', rules: const [PinnedRule()]);
      }
      expect(() => nf.add(name: 'thừa', rules: const [PinnedRule()]), throwsA(isA<SmartFolderException>().having((x) => x.error, 'error', SmartFolderError.limit)));
    });
    test('dữ liệu lưu hỏng: về hai thư mục gợi ý, không sập; mục hỏng bị bỏ', () async {
      final (c, _) = await boot(saved: {'pref.smartFolders': '{hỏng'});
      expect(c.read(smartFoldersProvider).length, 2);
      final (d, _) = await boot(saved: {'pref.smartFolders': '[{"id":"x","name":"X","rules":[{"type":"pinned"}]},{"id":1},"rác"]'});
      expect(d.read(smartFoldersProvider).map((f) => f.id).toList(), ['x']);
    });
    test('ghi chú khớp: thư mục "Việc cần làm" (checklist) trả đúng ghi chú, mới sửa trước', () async {
      final (c, _) = await boot();
      final id = c.read(smartFoldersProvider).firstWhere((f) => f.name == 'Việc cần làm').id;
      final r = await c.read(smartFolderNotesProvider(id).future);
      expect(r.map((e) => e.id).toList(), ['a', 'c']);
    });
    test('"Mới sửa tuần này" theo ngày lịch người xem', () async {
      final (c, _) = await boot();
      final id = c.read(smartFoldersProvider).firstWhere((f) => f.name == 'Mới sửa tuần này').id;
      expect((await c.read(smartFolderNotesProvider(id).future)).map((e) => e.id).toList(), ['a', 'c', 'b']);
    });
    test('mã thư mục không có: danh sách rỗng', () async {
      final (c, _) = await boot();
      expect(await c.read(smartFolderNotesProvider('khong-co').future), isEmpty);
    });
    test('ghi chú khóa ẩn nội dung: không khớp "Việc cần làm" dù có checklist và xem trước bị che', () async {
      final (c, _) = await boot();
      c.read(noteLockSettingsProvider.notifier).set('a', const NoteLockSettings(enabled: true));
      final id = c.read(smartFoldersProvider).firstWhere((f) => f.name == 'Việc cần làm').id;
      final r = await c.read(smartFolderNotesProvider(id).future);
      expect(r.map((e) => e.id).toList(), ['c']);
    });
    test('ghi chú khóa vẫn thuộc thư mục theo ghim/thẻ nhưng xem trước bị che', () async {
      final (c, _) = await boot();
      c.read(noteLockSettingsProvider.notifier).set('a', const NoteLockSettings(enabled: true));
      final f = c.read(smartFoldersProvider.notifier).add(name: 'Ghim', rules: const [PinnedRule()]);
      final r = await c.read(smartFolderNotesProvider(f.id).future);
      expect(r.single.id, 'a');
      expect(cardHidesContent(r.single), isTrue);
    });
  });

  group('sắp xếp thư viện', () {
    test('mặc định theo ngày sửa; đổi thì nhớ trên máy', () async {
      final (c, prefs) = await boot();
      expect(c.read(gallerySortProvider), GallerySort.edited);
      c.read(gallerySortProvider.notifier).set(GallerySort.name);
      await flush();
      expect(_make(prefs).read(gallerySortProvider), GallerySort.name);
    });
    test('giá trị lưu lạ về mặc định', () async {
      final (c, _) = await boot(saved: {'pref.gallerySort': 'la'});
      expect(c.read(gallerySortProvider), GallerySort.edited);
    });
  });
}
