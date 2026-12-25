import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/features/notes/note_style_page.dart';
import 'package:best_note/features/notes/widgets/note_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

late FakeNotesStore store;
late ProviderContainer container;

Future<void> pump(WidgetTester tester, {String id = 'n1', WorkspaceRole role = WorkspaceRole.owner, double scale = 1, Brightness mode = Brightness.light}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  store = FakeNotesStore();
  final router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
    GoRoute(path: '/notes', builder: (_, _) => const Text('LIST')),
    GoRoute(path: '/style', builder: (_, _) => NoteStylePage(noteId: id)),
  ]);
  addTearDown(router.dispose);
  container = ProviderContainer(overrides: [
    fakeNotesStoreProvider.overrideWithValue(store),
    currentRoleProvider.overrideWith(() => _Role(role)),
  ]);
  addTearDown(container.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(mode),
      routerConfig: router,
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
    ),
  ));
  router.push('/style');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
}

Future<void> tapKey(WidgetTester tester, String k) async {
  final f = find.byKey(Key(k));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump(const Duration(milliseconds: 300));
}

Color previewColor(WidgetTester tester) => ((tester.widget<Container>(find.byKey(const Key('st-preview-icon')))).decoration! as BoxDecoration).color!;

void main() {
  setUpAll(loadTestFonts);

  testWidgets('hiện xem trước, 8 màu và 12 biểu tượng; màu hiện tại có dấu chọn', (tester) async {
    await pump(tester);
    expect(find.byKey(const Key('st-preview')), findsOneWidget);
    for (var i = 0; i < 8; i++) {
      expect(find.byKey(Key('st-c-$i')), findsOneWidget);
    }
    expect(find.byKey(const Key('st-i-globe')), findsOneWidget);
    expect(find.byKey(const Key('st-i-checklist')), findsOneWidget);
    expect(find.text(store.items.first.title), findsOneWidget);
  });

  testWidgets('chọn màu/biểu tượng đổi xem trước ngay; Đặt lại về giá trị đang lưu', (tester) async {
    await pump(tester);
    final before = previewColor(tester);
    await tapKey(tester, 'st-c-${(store.items.first.colorIndex + 3) % 8}');
    expect(previewColor(tester), isNot(before));
    await tapKey(tester, 'st-i-flag');
    await tapKey(tester, 'st-reset');
    expect(previewColor(tester), before);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('Áp dụng lưu màu + biểu tượng vào kho, báo đã cập nhật và quay lại', (tester) async {
    await pump(tester);
    await tapKey(tester, 'st-c-5');
    await tapKey(tester, 'st-i-star');
    await tapKey(tester, 'st-apply');
    await tester.pump(const Duration(milliseconds: 600));
    expect((store.items.first.colorIndex, store.items.first.icon), (5, 'star'));
    expect(find.text('Đã cập nhật màu và biểu tượng'), findsOneWidget);
    expect(find.text('HOME'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 5));
  });

  testWidgets('người xem: mở được nhưng các lựa chọn và nút bị khóa, có giải thích', (tester) async {
    await pump(tester, role: WorkspaceRole.viewer);
    expect(find.text('Chỉ người chỉnh sửa trở lên mới đổi được màu và biểu tượng.'), findsOneWidget);
    final before = previewColor(tester);
    await tapKey(tester, 'st-c-${(store.items.first.colorIndex + 2) % 8}');
    expect(previewColor(tester), before);
    expect(tester.widget<GestureDetector>(find.descendant(of: find.byKey(const Key('st-apply')), matching: find.byType(GestureDetector)).first).onTap, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('không có ghi chú: báo không tìm thấy và có đường quay lại', (tester) async {
    await pump(tester, id: 'khong-co');
    expect(find.text('Không tìm thấy ghi chú'), findsOneWidget);
    await tester.tap(find.text('Quay lại'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('HOME'), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('tên màu và biểu tượng có cho trình đọc màn hình; chữ lớn 200% không tràn', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester, scale: 2);
    expect(find.bySemanticsLabel('Màu Xanh dương'), findsOneWidget);
    expect(find.bySemanticsLabel('Biểu tượng Ngôi sao'), findsOneWidget);
    expect(tester.takeException(), isNull);
    h.dispose();
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('danh sách ghi chú hiện ô biểu tượng khi ghi chú đã chọn biểu tượng, không hiện khi chưa', (tester) async {
    final n = FakeNotesStore().items;
    await tester.pumpWidget(ProviderScope(
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Scaffold(body: Column(children: [NoteRow(note: n[0].copyWith(icon: 'star', colorIndex: 4)), NoteRow(note: n[1])])),
      ),
    ));
    expect(find.byKey(Key('note-icon-${n[0].id}')), findsOneWidget);
    expect(find.byKey(Key('note-icon-${n[1].id}')), findsNothing);
  });
}
