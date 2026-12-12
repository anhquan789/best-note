import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/fake/fake_app_lock_service.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/security/app_lock.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/features/search/search_logic.dart';
import 'package:best_note/data/providers/app_lock_providers.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

NoteItem item(String id, String title, String preview) => NoteItem(id: id, title: title, preview: preview, time: NoteTime.none, pinned: false, folderId: '', tagIds: const [], by: const NoteUser('A', 'A', 0), collab: 0, colorIndex: 0);

class _Notes implements NotesRepository {
  @override
  Future<NotesSnapshot> loadNotes() async => NotesSnapshot(notes: [item('n1', 'Lương nhân sự', 'bảng lương tháng 12 bí mật'), item('n2', 'Họp tuần', 'bảng phân công tháng 12'), item('n3', 'Ý tưởng', 'bảng ý tưởng')]);
}

const on = NoteLockSettings(enabled: true);

Future<(ProviderContainer, FakeAppLockService)> make({Map<String, Object> prefs = const {}, bool release = false}) async {
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  final svc = FakeAppLockService();
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(sp),
    notesRepositoryProvider.overrideWithValue(_Notes()),
    releaseModeProvider.overrideWithValue(release),
    appLockServiceProvider.overrideWithValue(release ? null : svc),
  ]);
  addTearDown(c.dispose);
  return (c, svc);
}

/// Khóa từng ghi chú: lưu bền, ẩn xem trước ở danh sách/tìm kiếm, phiên mở khóa phản ứng với giao diện.
void main() {
  test('cấu hình lưu bền: đặt rồi mở lại vẫn còn; tắt khóa thì bỏ mục', () async {
    final (c, _) = await make();
    c.read(noteLockSettingsProvider.notifier).set('n1', const NoteLockSettings(enabled: true, relock: NoteRelock.fiveMinutes));
    final sp = c.read(sharedPreferencesProvider)!;
    final c2 = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(sp)]);
    addTearDown(c2.dispose);
    expect(c2.read(noteLockSettingsProvider.notifier).of('n1').relock, NoteRelock.fiveMinutes);
    expect(c2.read(noteLockSettingsProvider.notifier).of('n9').enabled, isFalse);
    c.read(noteLockSettingsProvider.notifier).set('n1', const NoteLockSettings());
    expect(c.read(noteLockSettingsProvider), isEmpty);
    final c3 = ProviderContainer(overrides: [sharedPreferencesProvider.overrideWithValue(sp)]);
    addTearDown(c3.dispose);
    expect(c3.read(noteLockSettingsProvider), isEmpty);
  });

  test('danh sách: ghi chú khóa + ẩn xem trước có preview rỗng và cờ locked; tiêu đề giữ nguyên; ghi chú khác nguyên vẹn', () async {
    final (c, _) = await make();
    c.read(noteLockSettingsProvider.notifier).set('n1', on);
    final notes = (await c.read(notesProvider.future)).notes;
    final n1 = notes.firstWhere((n) => n.id == 'n1');
    expect((n1.preview, n1.locked, n1.title), ('', true, 'Lương nhân sự'));
    expect(notes.firstWhere((n) => n.id == 'n2').preview, 'bảng phân công tháng 12');
    expect(notes.firstWhere((n) => n.id == 'n2').locked, isFalse);
  });

  test('khóa nhưng không ẩn xem trước: giữ preview, vẫn đánh dấu locked', () async {
    final (c, _) = await make();
    c.read(noteLockSettingsProvider.notifier).set('n1', const NoteLockSettings(enabled: true, hidePreview: false));
    final n1 = (await c.read(notesProvider.future)).notes.firstWhere((n) => n.id == 'n1');
    expect((n1.preview, n1.locked), ('bảng lương tháng 12 bí mật', true));
  });

  test('TÌM KIẾM không lộ nội dung ghi chú khóa: từ trong nội dung không khớp, tiêu đề vẫn khớp; ghi chú khác tìm bình thường', () async {
    final (c, _) = await make();
    c.read(noteLockSettingsProvider.notifier).set('n1', on);
    final notes = (await c.read(notesProvider.future)).notes;
    expect(searchNotes(notes, 'bi mat').map((h) => h.note.id), isEmpty);
    expect(searchNotes(notes, 'thang 12').map((h) => h.note.id), ['n2']);
    expect(searchNotes(notes, 'luong').map((h) => h.note.id), ['n1']);
    expect(searchNotes(notes, 'luong').single.bodyRanges, isEmpty);
  });

  test('đổi cấu hình thì danh sách cập nhật theo (bật/tắt khóa)', () async {
    final (c, _) = await make();
    c.listen(notesProvider, (_, _) {});
    c.read(noteLockSettingsProvider.notifier).set('n1', on);
    expect((await c.read(notesProvider.future)).notes.firstWhere((n) => n.id == 'n1').locked, isTrue);
    c.read(noteLockSettingsProvider.notifier).set('n1', const NoteLockSettings());
    expect((await c.read(notesProvider.future)).notes.firstWhere((n) => n.id == 'n1').locked, isFalse);
  });

  group('phiên mở khóa', () {
    test('chưa bật khóa thì không khóa; bật rồi khóa; mở khóa thành công thì mở; khóa lại ngay thì khóa', () async {
      final (c, _) = await make();
      c.listen(noteIsLockedProvider('n1'), (_, _) {});
      expect(c.read(noteIsLockedProvider('n1')), isFalse);
      c.read(noteLockSettingsProvider.notifier).set('n1', on);
      expect(c.read(noteIsLockedProvider('n1')), isTrue);
      expect(await c.read(noteLockActionsProvider).unlock('n1'), UnlockResult.success);
      expect(c.read(noteIsLockedProvider('n1')), isFalse);
      c.read(noteLockActionsProvider).lockNow('n1');
      expect(c.read(noteIsLockedProvider('n1')), isTrue);
    });
    test('xác thực hỏng thì vẫn khóa', () async {
      final (c, svc) = await make();
      c.listen(noteIsLockedProvider('n1'), (_, _) {});
      c.read(noteLockSettingsProvider.notifier).set('n1', on);
      svc.results = [AuthOutcome.failed];
      expect(await c.read(noteLockActionsProvider).unlock('n1'), UnlockResult.failed);
      expect(c.read(noteIsLockedProvider('n1')), isTrue);
    });
    test('app vào nền khóa lại ghi chú đặt "Ngay"', () async {
      final (c, _) = await make();
      c.listen(noteIsLockedProvider('n1'), (_, _) {});
      c.read(noteLockSettingsProvider.notifier).set('n1', const NoteLockSettings(enabled: true, relock: NoteRelock.immediately));
      await c.read(noteLockActionsProvider).unlock('n1');
      expect(c.read(noteIsLockedProvider('n1')), isFalse);
      c.read(noteLockActionsProvider).onBackgrounded();
      expect(c.read(noteIsLockedProvider('n1')), isTrue);
    });
  });

  test('bản release chưa có dịch vụ xác thực: khóa ghi chú chưa khả dụng', () async {
    final (c, _) = await make(release: true);
    expect(c.read(noteLockAvailableProvider), isFalse);
    final (c2, _) = await make();
    expect(c2.read(noteLockAvailableProvider), isTrue);
  });
}
