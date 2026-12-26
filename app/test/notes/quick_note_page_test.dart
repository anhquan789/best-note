import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/widgets/app_widgets.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/editor_providers.dart';
import 'package:best_note/data/repositories/note_documents_repository.dart';
import 'package:best_note/features/notes/quick_note_page.dart';
import 'package:best_note/data/providers/sync_providers.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  _Offline(this.v);
  final bool v;
  @override
  bool build() => v;
}

class SpyDocs implements NoteDocumentsRepository {
  SpyDocs({this.fail = false});
  final bool fail;
  final created = <NoteDocument>[];
  final discarded = <String>[];
  @override
  Future<NoteDocument> create(NoteDocument draft) async {
    if (fail) throw const DocumentException('lỗi');
    final d = draft.copyWith(id: 'q1', revision: 1);
    created.add(d);
    return d;
  }

  @override
  Future<void> discard(String id) async => discarded.add(id);
  @override
  Future<NoteDocument> load(String id) => throw UnimplementedError();
  @override
  Future<NoteDocument> save(NoteDocument doc) => throw UnimplementedError();
}

late SharedPreferences prefs;

/// SCR-NOTE-QUICK: ghi nhanh một ý, nháp giữ lại, trạng thái chỉ-xem và ngoại tuyến.
Future<SpyDocs> pump(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, bool offline = false, bool fail = false, String? draft, double scale = 1}) async {
  SharedPreferences.setMockInitialValues({'quick.draft': ?draft});
  prefs = await SharedPreferences.getInstance();
  final docs = SpyDocs(fail: fail);
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      sharedPreferencesProvider.overrideWithValue(prefs),
      currentRoleProvider.overrideWith(() => _Role(role)),
      offlineProvider.overrideWith(() => _Offline(offline)),
      syncBlockProvider.overrideWithValue(SyncBlock.none), // đồng bộ đang chạy: giữ câu hứa đồng bộ (chưa chạy được: sync/offline_copy_truth_test.dart)
      noteDocumentsRepositoryProvider.overrideWithValue(docs),
    ],
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: const QuickNotePage(),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
  return docs;
}

Future<void> type(WidgetTester tester, String text) async {
  await tester.enterText(find.byKey(const Key('quick-text')), text);
  await tester.pump();
}

Future<void> wait(WidgetTester tester, [int ms = 800]) async {
  await tester.pump(Duration(milliseconds: ms));
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

Finder save() => find.byKey(const Key('quick-save'));

void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: tiêu đề, ô nhập, bộ đếm 0, nút Lưu bị khóa khi chưa có chữ', (tester) async {
    await pump(tester);
    expect(find.text('Ghi chú nhanh'), findsWidgets);
    expect(find.byKey(const Key('quick-text')), findsOneWidget);
    expect(find.text('0 ký tự · 0 từ'), findsOneWidget);
    expect(tester.widget<PillButton>(find.descendant(of: save(), matching: find.byType(PillButton))).onTap, isNull);
    await unmount(tester);
  });

  testWidgets('gõ chữ: đếm ký tự/từ; "Đang lưu…" rồi "Đã lưu tự động" sau 600 ms, nháp vào prefs', (tester) async {
    await pump(tester);
    await type(tester, 'Mua sữa');
    expect(find.text('7 ký tự · 2 từ'), findsOneWidget);
    expect(find.text('Đang lưu…'), findsOneWidget);
    expect(prefs.getString('quick.draft'), isNull);
    await wait(tester);
    expect(find.text('Đã lưu tự động'), findsOneWidget);
    expect(prefs.getString('quick.draft'), 'Mua sữa');
    await unmount(tester);
  });

  testWidgets('mở lại: nháp cũ được nạp vào ô nhập', (tester) async {
    await pump(tester, draft: 'ý tưởng dở');
    expect(find.text('ý tưởng dở'), findsOneWidget);
    expect(find.text('10 ký tự · 3 từ'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('nút chèn: Công việc, Gạch đầu dòng (xuống dòng khi cần)', (tester) async {
    await pump(tester);
    await tester.tap(find.text('☐ Công việc'));
    await tester.pump();
    expect(find.text('☐ '), findsOneWidget);
    await type(tester, 'Mua sữa');
    await tester.ensureVisible(find.text('• Gạch đầu dòng'));
    await tester.pump();
    await tester.tap(find.text('• Gạch đầu dòng'));
    await tester.pump();
    expect(find.byKey(const Key('quick-text')), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('quick-text'))).controller!.text, 'Mua sữa\n• ');
    await unmount(tester);
  });

  testWidgets('đóng: giữ nháp và báo "Đã giữ nội dung cho lần sau"', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    await type(tester, 'chưa xong');
    await tester.tap(find.bySemanticsLabel('Đóng'));
    await wait(tester, 100);
    expect(prefs.getString('quick.draft'), 'chưa xong');
    expect(find.text('Đã giữ nội dung cho lần sau'), findsOneWidget);
    h.dispose();
    await unmount(tester);
  });

  testWidgets('lưu: tạo ghi chú (tiêu đề = dòng đầu), xóa nháp, hiện màn Đã lưu với 3 nút', (tester) async {
    final docs = await pump(tester);
    await type(tester, 'Mua sữa\nGọi anh Hùng');
    await wait(tester);
    await tester.tap(save());
    await wait(tester, 600);
    expect(docs.created.single.title, 'Mua sữa');
    expect(docs.created.single.blocks.length, 2);
    expect(prefs.getString('quick.draft'), isNull);
    expect(find.text('Đã lưu'), findsOneWidget);
    expect(find.textContaining('“Mua sữa”'), findsOneWidget);
    for (final s in ['Ghi thêm', 'Mở ghi chú để sửa tiếp', 'Xong']) {
      expect(find.text(s), findsOneWidget, reason: s);
    }
    expect(find.text('Đã lưu ghi chú nhanh'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('đã lưu rồi đóng bằng nút X: không giữ lại nháp trùng với ghi chú vừa tạo (Q312)', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    await type(tester, 'Ý mới');
    await wait(tester);
    await tester.tap(save());
    await wait(tester, 600);
    expect(prefs.getString('quick.draft'), isNull, reason: 'vừa lưu xong');
    await tester.tap(find.bySemanticsLabel('Đóng'));
    await wait(tester, 100);
    expect(prefs.getString('quick.draft'), isNull, reason: 'sau khi đóng');
    h.dispose();
    await unmount(tester);
  });

  testWidgets('hoàn tác sau khi lưu: bỏ ghi chú vừa tạo và trả lại nội dung', (tester) async {
    final docs = await pump(tester);
    await type(tester, 'Mua sữa');
    await tester.tap(save());
    await wait(tester, 600);
    await tester.tap(find.text('Hoàn tác'));
    await wait(tester, 300);
    expect(docs.discarded, ['q1']);
    expect(tester.widget<TextField>(find.byKey(const Key('quick-text'))).controller!.text, 'Mua sữa');
    await unmount(tester);
  });

  testWidgets('Ghi thêm: quay lại ô nhập trống', (tester) async {
    await pump(tester);
    await type(tester, 'Mua sữa');
    await tester.tap(save());
    await wait(tester, 600);
    await tester.tap(find.text('Ghi thêm'));
    await wait(tester, 100);
    expect(tester.widget<TextField>(find.byKey(const Key('quick-text'))).controller!.text, '');
    await unmount(tester);
  });

  testWidgets('lưu lỗi: giữ nguyên nội dung và báo lỗi', (tester) async {
    await pump(tester, fail: true);
    await type(tester, 'Mua sữa');
    await tester.tap(save());
    await wait(tester, 600);
    expect(find.text('Chưa lưu được. Nội dung vẫn được giữ.'), findsOneWidget);
    expect(tester.widget<TextField>(find.byKey(const Key('quick-text'))).controller!.text, 'Mua sữa');
    await unmount(tester);
  });

  testWidgets('xóa nội dung có Hoàn tác', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    await type(tester, 'Mua sữa');
    await tester.tap(find.bySemanticsLabel('Xóa nội dung'));
    await wait(tester, 100);
    expect(tester.widget<TextField>(find.byKey(const Key('quick-text'))).controller!.text, '');
    expect(find.text('Đã xóa nội dung'), findsOneWidget);
    await tester.tap(find.text('Hoàn tác'));
    await wait(tester, 100);
    expect(tester.widget<TextField>(find.byKey(const Key('quick-text'))).controller!.text, 'Mua sữa');
    h.dispose();
    await unmount(tester);
  });

  for (final r in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
    testWidgets('${r.name}: không có ô nhập, hiện lời giải thích chỉ-xem và nút Về danh sách', (tester) async {
      await pump(tester, role: r);
      expect(find.byKey(const Key('quick-text')), findsNothing);
      expect(find.text('Không gian này chỉ cho xem'), findsOneWidget);
      expect(find.text('Về danh sách'), findsOneWidget);
      await unmount(tester);
    });
  }

  testWidgets('ngoại tuyến: hiện biểu ngữ và màn Đã lưu nói sẽ đồng bộ sau', (tester) async {
    await pump(tester, offline: true);
    expect(find.text('Ngoại tuyến — lưu trên máy, đồng bộ khi có mạng'), findsOneWidget);
    await type(tester, 'Mua sữa');
    await tester.tap(save());
    await wait(tester, 600);
    expect(find.textContaining('Sẽ đồng bộ khi có mạng.'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ở 200% không tràn (nhập, đã lưu, chỉ-xem)', (tester) async {
    await pump(tester, scale: 2);
    await type(tester, 'Mua sữa');
    expect(tester.takeException(), isNull);
    await tester.tap(save());
    await wait(tester, 600);
    expect(tester.takeException(), isNull);
    await pump(tester, role: WorkspaceRole.viewer, scale: 2);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
