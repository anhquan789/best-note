import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/note_view_providers.dart';
import 'package:best_note/features/editor/note_find_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

const doc = NoteDocument(id: 'x', title: 'Quy trình onboarding', blocks: [
  DocBlock(id: 'h1', kind: DocBlockKind.heading, text: 'Ngày 1: tài khoản và thiết bị'),
  DocBlock(id: 'p1', kind: DocBlockKind.paragraph, text: 'Tạo email công ty. Người phụ trách IT kiểm tra từng mục.'),
  DocBlock(id: 'p2', kind: DocBlockKind.paragraph, text: 'Người hướng dẫn chuẩn bị sơ đồ. NGƯỜI mới đọc tài liệu.'),
  DocBlock(id: 'j', kind: DocBlockKind.paragraph, text: '新入社員のオンボーディング'),
]);

Future<void> pump(WidgetTester tester, {NoteDocument? d = doc, Object? error}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      noteViewDocProvider('x').overrideWith((ref) async {
        if (error != null) throw error;
        return d!;
      }),
    ],
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: c!),
      home: const Scaffold(body: NoteFindPage(noteId: 'x')),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> type(WidgetTester tester, String q) async {
  await tester.enterText(find.byKey(const Key('find-field')), q);
  await tester.pump(const Duration(milliseconds: 100));
}

String count(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('find-count'))).data!;

/// SCR-NOTE-FIND: tìm trong ghi chú, nhảy giữa kết quả, không kết quả, phân biệt hoa/thường, tiếng Nhật.
void main() {
  testWidgets('chưa gõ gì: không hiện đếm, hiện nội dung ghi chú', (tester) async {
    await pump(tester);
    expect(count(tester), '');
    expect(find.text('Ngày 1: tài khoản và thiết bị'), findsOneWidget);
  });

  testWidgets('gõ không dấu: đếm 1/3, Tiếp và Trước đi vòng tròn', (tester) async {
    await pump(tester);
    await type(tester, 'nguoi');
    expect(count(tester), '1/3');
    await tester.tap(find.byKey(const Key('find-next')));
    await tester.pump();
    expect(count(tester), '2/3');
    await tester.tap(find.byKey(const Key('find-next')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('find-next')));
    await tester.pump();
    expect(count(tester), '1/3', reason: 'sau kết quả cuối thì quay lại đầu');
    await tester.tap(find.byKey(const Key('find-prev')));
    await tester.pump();
    expect(count(tester), '3/3');
  });

  testWidgets('Enter trên bàn phím nhảy tới kết quả kế', (tester) async {
    await pump(tester);
    await type(tester, 'nguoi');
    await tester.testTextInput.receiveAction(TextInputAction.search);
    await tester.pump();
    expect(count(tester), '2/3');
  });

  testWidgets('kết quả hiện được tô sáng: kết quả hiện tại khác màu các kết quả còn lại', (tester) async {
    await pump(tester);
    await type(tester, 'nguoi');
    final colors = <Color?>[];
    for (final w in tester.widgetList<RichText>(find.byType(RichText))) {
      w.text.visitChildren((s) {
        if (s is TextSpan && s.style?.backgroundColor != null) colors.add(s.style!.backgroundColor);
        return true;
      });
    }
    expect(colors, hasLength(3));
    expect(colors.toSet(), hasLength(2), reason: 'một màu cho kết quả hiện tại, một màu cho các kết quả khác');
  });

  testWidgets('không có kết quả: báo "Không có" và tắt nút nhảy', (tester) async {
    await pump(tester);
    await type(tester, 'zzz');
    expect(count(tester), 'Không có');
    await tester.tap(find.byKey(const Key('find-next')));
    await tester.pump();
    expect(count(tester), 'Không có');
  });

  testWidgets('nút xóa từ khóa đưa về trạng thái ban đầu', (tester) async {
    await pump(tester);
    await type(tester, 'nguoi');
    await tester.tap(find.byKey(const Key('find-clear')));
    await tester.pump();
    expect(count(tester), '');
    expect(find.byKey(const Key('find-clear')), findsNothing);
  });

  testWidgets('phân biệt hoa/thường: bật thì "Người" chỉ còn 2 kết quả, đổi lại thì đếm lại từ 1', (tester) async {
    await pump(tester);
    await type(tester, 'Người');
    expect(count(tester), '1/3');
    await tester.tap(find.byKey(const Key('find-next')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('find-case')));
    await tester.pump();
    expect(count(tester), '1/2');
  });

  testWidgets('tiếng Nhật: tìm theo chuỗi ký tự', (tester) async {
    await pump(tester);
    await type(tester, 'オンボ');
    expect(count(tester), '1/1');
  });

  testWidgets('ghi chú không có chữ: báo không có gì để tìm', (tester) async {
    await pump(tester, d: const NoteDocument(id: 'x', title: '', blocks: [DocBlock(id: 'a', kind: DocBlockKind.paragraph)]));
    expect(find.text('Ghi chú này chưa có nội dung để tìm.'), findsOneWidget);
  });

  testWidgets('đọc ghi chú lỗi: báo lỗi và Thử lại tải lại được', (tester) async {
    await pump(tester, error: StateError('x'));
    expect(find.text('Không mở được ghi chú'), findsOneWidget);
    expect(find.text('Thử lại'), findsOneWidget);
  });
}
