import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/note_view_providers.dart';
import 'package:best_note/features/editor/note_collapse_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

const doc = NoteDocument(id: 'x', title: 'Onboarding', blocks: [
  DocBlock(id: 'p0', kind: DocBlockKind.paragraph, text: 'Mở đầu ghi chú'),
  DocBlock(id: 'h1', kind: DocBlockKind.heading, text: 'Ngày 1'),
  DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'Tạo email'),
  DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'Cấp laptop'),
  DocBlock(id: 'h2', kind: DocBlockKind.heading, text: 'Ngày 2'),
  DocBlock(id: 'c', kind: DocBlockKind.task, text: 'Gặp team'),
]);

Future<ProviderContainer> pump(WidgetTester tester, {NoteDocument d = doc, SharedPreferences? prefs}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final c = ProviderContainer(overrides: [
    noteViewDocProvider('x').overrideWith((ref) async => d),
    sharedPreferencesProvider.overrideWithValue(prefs),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (context, w) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: w!),
      home: const Scaffold(body: NoteCollapsePage(noteId: 'x')),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return c;
}

/// SCR-NOTE-COLLAPSE: gập/mở theo tiêu đề, mở/gập tất cả, nhớ trạng thái trên máy.
void main() {
  testWidgets('mặc định mở hết: thấy phần mở đầu và nội dung các mục, không có nhãn "dòng ẩn"', (tester) async {
    await pump(tester);
    expect(find.text('Mở đầu ghi chú'), findsOneWidget);
    expect(find.text('Tạo email'), findsOneWidget);
    expect(find.text('Gặp team'), findsOneWidget);
    expect(find.textContaining('dòng ẩn'), findsNothing);
  });

  testWidgets('chạm tiêu đề gập mục (ẩn nội dung, hiện "2 dòng ẩn"), chạm lại thì mở', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('section-h1')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Tạo email'), findsNothing);
    expect(find.text('Cấp laptop'), findsNothing);
    expect(find.text('2 dòng ẩn'), findsOneWidget);
    expect(find.text('Gặp team'), findsOneWidget, reason: 'mục khác không bị ảnh hưởng');
    expect(find.text('Mở đầu ghi chú'), findsOneWidget, reason: 'phần mở đầu không gập được');
    await tester.tap(find.byKey(const Key('section-h1')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Tạo email'), findsOneWidget);
  });

  testWidgets('Gập tất cả rồi Mở tất cả', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('collapse-collapse-all')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Tạo email'), findsNothing);
    expect(find.text('Gặp team'), findsNothing);
    expect(find.text('1 dòng ẩn'), findsOneWidget);
    await tester.tap(find.byKey(const Key('collapse-expand-all')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.text('Tạo email'), findsOneWidget);
    expect(find.text('Gặp team'), findsOneWidget);
  });

  testWidgets('trạng thái gập được lưu trên máy và khôi phục ở lần mở sau', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    await pump(tester, prefs: prefs);
    await tester.tap(find.byKey(const Key('section-h2')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(prefs.getStringList(collapsedPrefKey('x')), ['h2']);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 1));
    await pump(tester, prefs: prefs);
    expect(find.text('Gặp team'), findsNothing);
    expect(find.text('Tạo email'), findsOneWidget);
  });

  testWidgets('mở lại hết thì xóa khóa đã lưu', (tester) async {
    SharedPreferences.setMockInitialValues({collapsedPrefKey('x'): ['h1']});
    final prefs = await SharedPreferences.getInstance();
    await pump(tester, prefs: prefs);
    await tester.tap(find.byKey(const Key('collapse-expand-all')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(prefs.containsKey(collapsedPrefKey('x')), isFalse);
  });

  testWidgets('tiêu đề đã bị xóa khỏi ghi chú: trạng thái cũ được dọn, mục còn lại vẫn hiện', (tester) async {
    SharedPreferences.setMockInitialValues({collapsedPrefKey('x'): ['gone']});
    final prefs = await SharedPreferences.getInstance();
    await pump(tester, prefs: prefs);
    await tester.pump(const Duration(milliseconds: 100));
    expect(prefs.containsKey(collapsedPrefKey('x')), isFalse);
    expect(find.text('Tạo email'), findsOneWidget);
  });

  testWidgets('ghi chú chưa có tiêu đề: báo chưa có mục nào để gập', (tester) async {
    await pump(tester, d: const NoteDocument(id: 'x', title: '', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph, text: 'chỉ có đoạn')]));
    expect(find.text('Chưa có mục nào để gập'), findsOneWidget);
    expect(find.byKey(const Key('collapse-collapse-all')), findsNothing);
  });

  testWidgets('ghi chú đã gập vẫn có nhãn trợ năng "Mở mục …" cho tiêu đề', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    await tester.tap(find.byKey(const Key('section-h1')));
    await tester.pump(const Duration(milliseconds: 100));
    expect(find.bySemanticsLabel('Mở mục Ngày 1'), findsOneWidget);
    expect(find.bySemanticsLabel('Gập mục Ngày 2'), findsOneWidget);
    h.dispose();
  });
}
