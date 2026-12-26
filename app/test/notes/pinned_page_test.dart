import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_notes_repository.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/recent_notes_providers.dart';
import 'package:best_note/data/repositories/note_actions_repository.dart';
import 'package:best_note/features/notes/pinned_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

/// Năm ghi chú đầu coi như vừa mở (dải "Mở gần đây" chỉ hiện ghi chú đã mở, Q253).
class _Opened extends RecentNotesNotifier {
  @override
  List<String> build() => ['n1', 'n2', 'n3', 'n4', 'n5'];
}

/// Bản từ chối mọi lần ghim như khi đã đủ 5 (để thử thông báo giới hạn trên giao diện).
class _Full implements NoteActionsRepository {
  @override
  Future<void> pin(String id) async => throw const NoteActionException.pinLimit();
  @override
  Future<void> unpin(String id) async {}
  @override
  Future<void> moveToFolder(String id, String folderId) async {}
  @override
  Future<void> setTags(String id, List<String> tagIds) async {}
  @override
  Future<void> setStyle(String id, {required int colorIndex, required String icon}) async {}
  @override
  Future<String> duplicate(String id) async => '';
  @override
  Future<void> trash(String id) async {}
}

/// SCR-NOTE-PINNED: ghim (≤5) + mở gần đây + tất cả ghi chú; trạng thái rỗng.
Future<void> pump(WidgetTester tester, {WorkspaceRole role = WorkspaceRole.owner, bool empty = false, bool full = false, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      currentRoleProvider.overrideWith(() => _Role(role)),
      recentNotesProvider.overrideWith(_Opened.new),
      if (empty) notesRepositoryProvider.overrideWithValue(const FakeNotesRepository(FakeNotesScenario.empty)),
      if (full) noteActionsRepositoryProvider.overrideWithValue(_Full()),
    ],
    child: MaterialApp(
      theme: buildTheme(Brightness.light),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: const PinnedPage(),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
}

Future<void> tapPin(WidgetTester tester, String label) async {
  final f = find.bySemanticsLabel(label).first;
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
  // Danh sách dựng lười: cuộn về đầu để tiêu đề và bộ đếm được dựng lại trước khi kiểm.
  await tester.drag(find.byType(ListView).first, const Offset(0, 3000));
  await tester.pump();
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: hiện mục Đã ghim (2/5), Mở gần đây, Tất cả ghi chú và gợi ý', (tester) async {
    await pump(tester);
    expect(find.text('Ghim và Gần đây'), findsOneWidget);
    expect(find.text('Đã ghim'), findsOneWidget);
    expect(find.text('2/5'), findsOneWidget);
    expect(find.text('Mở gần đây'), findsOneWidget);
    expect(find.text('Tất cả ghi chú'), findsOneWidget);
    expect(find.text('Chạm biểu tượng ghim trên thẻ để ghim hoặc bỏ ghim. Ghim tối đa 5 ghi chú.'), findsOneWidget);
    await unmount(tester);
  });

  testWidgets('ghim thêm một ghi chú: đếm 3/5, báo "Đã ghim" kèm Hoàn tác; hoàn tác về 2/5', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    await tapPin(tester, 'Ghim Danh sách việc tuần này');
    expect(find.text('3/5'), findsOneWidget);
    expect(find.text('Đã ghim'), findsWidgets);
    expect(find.text('Hoàn tác'), findsOneWidget);
    await tester.tap(find.text('Hoàn tác'));
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('2/5'), findsOneWidget);
    h.dispose();
    await unmount(tester);
  });

  testWidgets('bỏ ghim: đếm 1/5 và báo "Đã bỏ ghim"', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    await tapPin(tester, 'Bỏ ghim Họp kế hoạch quý 4');
    expect(find.text('1/5'), findsOneWidget);
    expect(find.text('Đã bỏ ghim'), findsOneWidget);
    h.dispose();
    await unmount(tester);
  });

  testWidgets('đủ 5 ghim: đếm báo đã đầy; ghim thêm bị từ chối kèm hướng dẫn', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester, full: true);
    await tapPin(tester, 'Ghim Danh sách việc tuần này');
    expect(find.text('Đã ghim đủ 5 ghi chú. Bỏ ghim một ghi chú để ghim thêm.'), findsOneWidget);
    expect(find.text('2/5'), findsOneWidget);
    h.dispose();
    await unmount(tester);
  });

  testWidgets('ghim đến 5/5 thì đếm hiện 5/5', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    for (final t in ['Danh sách việc tuần này', 'Ý tưởng: ghi chú theo giọng nói', '顧客インタビューまとめ']) {
      await tapPin(tester, 'Ghim $t');
    }
    expect(find.text('5/5'), findsOneWidget);
    h.dispose();
    await unmount(tester);
  });

  testWidgets('người xem vẫn ghim được (ghim là riêng của mỗi người)', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester, role: WorkspaceRole.viewer);
    await tapPin(tester, 'Ghim Danh sách việc tuần này');
    expect(find.text('3/5'), findsOneWidget);
    h.dispose();
    await unmount(tester);
  });

  testWidgets('rỗng: giải thích và nút Về danh sách', (tester) async {
    await pump(tester, empty: true);
    expect(find.text('Chưa có ghi chú nào gần đây'), findsOneWidget);
    expect(find.text('Các ghi chú bạn mở sẽ hiện ở đây để quay lại nhanh.'), findsOneWidget);
    expect(find.text('Về danh sách'), findsOneWidget);
    expect(find.text('Đã ghim'), findsNothing);
    await unmount(tester);
  });

  testWidgets('ở 200% không tràn (mặc định và rỗng)', (tester) async {
    await pump(tester, scale: 2);
    expect(tester.takeException(), isNull);
    await pump(tester, empty: true, scale: 2);
    expect(tester.takeException(), isNull);
    await unmount(tester);
  });
}
