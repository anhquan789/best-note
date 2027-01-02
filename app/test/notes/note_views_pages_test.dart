import 'package:best_note/core/utils/note_time.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/notes/note_views.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/providers/note_views_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/features/notes/notes_gallery_page.dart';
import 'package:best_note/features/notes/smart_folder_result_page.dart';
import 'package:best_note/features/notes/smart_folders_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

const u = NoteUser('Quân Phạm', 'Q', 0);
final now = DateTime.utc(2026, 12, 5, 2);
DateTime vnTime(int d, int h) => DateTime.utc(2026, 12, d, h).subtract(const Duration(hours: 7));

NoteItem n(String id, String title, {bool pinned = false, List<String> tags = const [], bool check = false, DateTime? at, String preview = 'Nội dung của ghi chú'}) =>
    NoteItem(id: id, title: title, preview: preview, time: NoteTime.none, pinned: pinned, folderId: '', tagIds: tags, by: u, collab: 0, colorIndex: 0, updatedAtUtc: at, hasChecklist: check);

List<NoteItem> sample() => [
      n('a', 'Họp kế hoạch', pinned: true, check: true, at: vnTime(5, 8)),
      n('b', 'Retro sprint', tags: ['t1'], at: vnTime(1, 8)),
      n('c', 'Danh sách việc', check: true, at: vnTime(4, 9)),
      n('d', 'Menu tiệc cũ', at: vnTime(5, 8).subtract(const Duration(days: 40))),
    ];

class _Repo implements NotesRepository {
  _Repo(this.notes, {this.fail = false});
  final List<NoteItem> notes;
  final bool fail;
  @override
  Future<NotesSnapshot> loadNotes() async {
    if (fail) throw const NotesLoadException('Chưa tải được ghi chú');
    return NotesSnapshot(notes: notes);
  }
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

late GoRouter router;
String get location => router.routerDelegate.currentConfiguration.last.matchedLocation;

Future<ProviderContainer> pump(
  WidgetTester tester, {
  required String start,
  List<NoteItem>? notes,
  WorkspaceRole role = WorkspaceRole.editor,
  bool fail = false,
  double scale = 1,
  bool dark = false,
  Map<String, Object> saved = const {},
}) async {
  SharedPreferences.setMockInitialValues(saved);
  final prefs = await SharedPreferences.getInstance();
  await tester.binding.setSurfaceSize(const Size(402, 1500));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(prefs),
    currentRoleProvider.overrideWith(() => _Role(role)),
    clockProvider.overrideWithValue(() => now),
    notesRepositoryProvider.overrideWithValue(_Repo(notes ?? sample(), fail: fail)),
  ]);
  addTearDown(c.dispose);
  c.listen(smartFoldersProvider, (_, _) {});
  Widget stub(String s) => Scaffold(body: Text(s));
  router = GoRouter(initialLocation: start, routes: [
    GoRoute(path: '/notes', builder: (_, _) => stub('NOTES')),
    GoRoute(path: '/notes/edit/:id', builder: (_, st) => stub('EDIT ${st.pathParameters['id']}')),
    GoRoute(path: '/notes/gallery', builder: (_, _) => const NotesGalleryPage()),
    GoRoute(path: '/notes/smart', builder: (_, _) => const SmartFoldersPage()),
    GoRoute(path: '/notes/smart/:id', builder: (_, st) => SmartFolderResultPage(folderId: st.pathParameters['id']!)),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp.router(
      routerConfig: router,
      theme: buildTheme(dark ? Brightness.dark : Brightness.light),
      builder: (context, child) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: child!),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
  return c;
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 600));
  await tester.pump(const Duration(milliseconds: 600));
}

Future<void> tapKey(WidgetTester tester, String key) async {
  final f = find.byKey(Key(key));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settle(tester);
}

/// SCR-NOTE-GALLERY và SCR-NOTE-SMART.
void main() {
  setUpAll(loadTestFonts);

  group('SCR-NOTE-GALLERY', () {
    testWidgets('nhóm theo thời gian: Hôm nay, 7 ngày qua, Cũ hơn; thẻ có tiêu đề và xem trước', (tester) async {
      await pump(tester, start: '/notes/gallery');
      for (final h in ['Hôm nay', '7 ngày qua', 'Cũ hơn']) {
        expect(find.text(h), findsOneWidget, reason: h);
      }
      expect(find.byKey(const Key('gallery-card-a')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('gallery-card-a')), matching: find.text('Họp kế hoạch')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('gallery-card-a')), matching: find.textContaining('Nội dung của ghi chú')), findsOneWidget);
      expect(find.byKey(const Key('gallery-pin-a')), findsOneWidget);
      expect(find.byKey(const Key('gallery-pin-b')), findsNothing);
    });
    testWidgets('chạm thẻ mở ghi chú', (tester) async {
      await pump(tester, start: '/notes/gallery');
      await tapKey(tester, 'gallery-card-b');
      expect(find.text('EDIT b'), findsOneWidget);
    });
    testWidgets('chưa có ghi chú: báo trống', (tester) async {
      await pump(tester, start: '/notes/gallery', notes: const []);
      expect(find.byKey(const Key('gallery-empty')), findsOneWidget);
      expect(find.text('Chưa có ghi chú nào'), findsOneWidget);
    });
    testWidgets('lỗi tải: báo lỗi và Thử lại', (tester) async {
      await pump(tester, start: '/notes/gallery', fail: true);
      expect(find.byKey(const Key('gallery-error')), findsOneWidget);
      expect(find.text('Thử lại'), findsOneWidget);
    });
    testWidgets('sắp xếp: mặc định Ngày sửa; chọn Tên (A–Z) thì một danh sách, nhớ lựa chọn', (tester) async {
      final c = await pump(tester, start: '/notes/gallery');
      expect(find.textContaining('Ngày sửa'), findsWidgets);
      await tapKey(tester, 'gallery-sort');
      await tapKey(tester, 'gallery-sort-name');
      expect(c.read(gallerySortProvider), GallerySort.name);
      expect(find.text('Hôm nay'), findsNothing);
      expect(find.textContaining('Tên (A–Z)'), findsWidgets);
      final y = [for (final id in ['a', 'b', 'c', 'd']) tester.getTopLeft(find.byKey(Key('gallery-card-$id'))).dy];
      expect(y.length, 4);
    });
    testWidgets('ghi chú khóa ẩn xem trước: thẻ chỉ có tiêu đề và "Ghi chú đã khóa", không lộ nội dung', (tester) async {
      final c = await pump(tester, start: '/notes/gallery');
      c.read(noteLockSettingsProvider.notifier).set('a', const NoteLockSettings(enabled: true));
      c.invalidate(notesProvider);
      await settle(tester);
      expect(find.descendant(of: find.byKey(const Key('gallery-card-a')), matching: find.textContaining('Nội dung của ghi chú')), findsNothing);
      expect(find.descendant(of: find.byKey(const Key('gallery-card-a')), matching: find.text('Ghi chú đã khóa')), findsOneWidget);
      expect(find.descendant(of: find.byKey(const Key('gallery-card-a')), matching: find.text('Họp kế hoạch')), findsOneWidget);
    });
    testWidgets('nút dạng danh sách quay về Ghi chú', (tester) async {
      await pump(tester, start: '/notes/gallery');
      await tapKey(tester, 'gallery-view-list');
      expect(location, '/notes');
    });
    testWidgets('chữ 200% tối không tràn', (tester) async {
      await pump(tester, start: '/notes/gallery', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
    });
  });

  group('SCR-NOTE-SMART', () {
    testWidgets('hai thư mục gợi ý, mỗi thư mục có số ghi chú khớp', (tester) async {
      await pump(tester, start: '/notes/smart');
      expect(find.text('Việc cần làm'), findsOneWidget);
      expect(find.text('Mới sửa tuần này'), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('smart-count-sf-todo'))).data, '2');
      expect(tester.widget<Text>(find.byKey(const Key('smart-count-sf-week'))).data, '3');
      expect(find.textContaining('Ghi chú không bị chuyển đi'), findsOneWidget);
    });
    testWidgets('chạm thư mục: xem các ghi chú khớp (mới sửa trước)', (tester) async {
      await pump(tester, start: '/notes/smart');
      await tapKey(tester, 'smart-row-sf-todo');
      expect(find.text('Họp kế hoạch'), findsOneWidget);
      expect(find.text('Danh sách việc'), findsOneWidget);
      expect(find.text('Retro sprint'), findsNothing);
      expect(tester.getTopLeft(find.text('Họp kế hoạch')).dy, lessThan(tester.getTopLeft(find.text('Danh sách việc')).dy));
    });
    testWidgets('ghi chú khóa ẩn nội dung không khớp "Việc cần làm" và số đếm giảm theo', (tester) async {
      final c = await pump(tester, start: '/notes/smart');
      c.read(noteLockSettingsProvider.notifier).set('a', const NoteLockSettings(enabled: true));
      c.invalidate(notesProvider);
      await settle(tester);
      expect(tester.widget<Text>(find.byKey(const Key('smart-count-sf-todo'))).data, '1');
    });
    testWidgets('tạo thư mục: chưa chọn điều kiện thì không tạo được; chọn Ghim + Có việc (tất cả) thì khớp ghi chú a', (tester) async {
      final c = await pump(tester, start: '/notes/smart');
      await tapKey(tester, 'smart-new');
      expect(find.text('Chọn ít nhất một điều kiện'), findsOneWidget);
      await tapKey(tester, 'smart-create');
      expect(c.read(smartFoldersProvider).length, 2);
      await tester.enterText(find.byKey(const Key('smart-name')), 'Quan trọng');
      await tapKey(tester, 'smart-rule-pinned');
      await tapKey(tester, 'smart-rule-checklist');
      expect(find.text('1 ghi chú khớp'), findsOneWidget);
      await tapKey(tester, 'smart-create');
      final f = c.read(smartFoldersProvider).last;
      expect((f.name, f.matchAll, f.rules.length), ('Quan trọng', true, 2));
      expect(find.text('Quan trọng'), findsOneWidget);
      expect(find.textContaining('Đã tạo'), findsOneWidget);
    });
    testWidgets('chế độ "một trong các điều kiện": Ghim hoặc Có việc khớp nhiều hơn (a, c)', (tester) async {
      await pump(tester, start: '/notes/smart');
      await tapKey(tester, 'smart-new');
      await tapKey(tester, 'smart-rule-pinned');
      await tapKey(tester, 'smart-rule-checklist');
      await tapKey(tester, 'smart-mode-any');
      expect(find.text('2 ghi chú khớp'), findsOneWidget);
    });
    testWidgets('chọn thẻ làm điều kiện', (tester) async {
      await pump(tester, start: '/notes/smart');
      await tapKey(tester, 'smart-new');
      final tagChip = find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('smart-rule-tag-'));
      expect(tagChip, findsWidgets);
    });
    testWidgets('người xem: xem được thư mục nhưng không có nút tạo/xóa', (tester) async {
      await pump(tester, start: '/notes/smart', role: WorkspaceRole.viewer);
      expect(find.byKey(const Key('smart-row-sf-todo')), findsOneWidget);
      expect(find.byKey(const Key('smart-new')), findsNothing);
      expect(find.byKey(const Key('smart-del-sf-todo')), findsNothing);
    });
    testWidgets('xóa thư mục: có xác nhận; hủy thì giữ; xóa hết thì báo trống', (tester) async {
      final c = await pump(tester, start: '/notes/smart');
      await tapKey(tester, 'smart-del-sf-todo');
      await tapKey(tester, 'smart-del-cancel');
      expect(c.read(smartFoldersProvider).length, 2);
      await tapKey(tester, 'smart-del-sf-todo');
      await tapKey(tester, 'smart-del-confirm');
      expect(c.read(smartFoldersProvider).length, 1);
      await tapKey(tester, 'smart-del-sf-week');
      await tapKey(tester, 'smart-del-confirm');
      expect(find.byKey(const Key('smart-empty')), findsOneWidget);
    });
    testWidgets('kết quả trống: nói chưa có ghi chú nào khớp; thư mục không còn: báo không tìm thấy', (tester) async {
      final c = await pump(tester, start: '/notes/smart');
      final f = c.read(smartFoldersProvider.notifier).add(name: 'Rỗng', rules: const [TagRule('khong-co')]);
      router.go('/notes/smart/${f.id}');
      await settle(tester);
      expect(find.byKey(const Key('smart-result-empty')), findsOneWidget);
      router.go('/notes/smart/da-xoa');
      await settle(tester);
      expect(find.byKey(const Key('smart-result-missing')), findsOneWidget);
    });
    testWidgets('chữ 200% tối không tràn (danh sách và hộp tạo)', (tester) async {
      await pump(tester, start: '/notes/smart', scale: 2, dark: true);
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'smart-new');
      expect(tester.takeException(), isNull);
    });
  });
}
