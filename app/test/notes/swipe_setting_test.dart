import 'package:flutter/semantics.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/providers/scoped_settings_providers.dart';
import 'package:best_note/data/settings/gesture_prefs.dart';
import 'package:best_note/data/fake/fake_trash_repository.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:best_note/features/notes/notes_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Trash extends FakeTrashRepository {
  final restored = <String>[];
  @override
  Future<void> restore(String id) async => restored.add(id);
}

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

GesturePrefs _prefs(SwipeAction l, SwipeAction r) => GesturePrefs(swipeLeft: l, swipeRight: r, longPress: LongPressAction.select, fab: FabAction.note, haptics: true, sounds: false);

const _title = 'Danh sách việc tuần này';

/// Q77: danh sách ghi chú đọc cài đặt vuốt của SCR-SET-GESTURES (vuốt trái/phải đổi hành động, có Hoàn tác như menu).
Future<void> _pump(WidgetTester tester, {required SwipeAction left, required SwipeAction right, WorkspaceRole role = WorkspaceRole.owner, double scale = 1, Brightness b = Brightness.light, _Trash? trash}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [currentRoleProvider.overrideWith(() => _Role(role)), gesturePrefsProvider.overrideWithValue(_prefs(left, right)), if (trash != null) trashRepositoryProvider.overrideWithValue(trash)],
    child: MaterialApp(
      theme: buildTheme(b),
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale)), child: c!),
      home: const Scaffold(body: NotesPage()),
    ),
  ));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump();
  await tester.scrollUntilVisible(find.text(_title), 200, scrollable: find.byType(Scrollable).first);
  await tester.pump();
}

Future<void> _settle(WidgetTester tester) async {
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

Future<void> _show(WidgetTester tester, String text) async {
  tester.state<ScrollableState>(find.byType(Scrollable).first).position.jumpTo(0);
  await tester.pump();
  await tester.scrollUntilVisible(find.text(text), 200, scrollable: find.byType(Scrollable).first);
  await tester.pump();
}

Future<void> _swipe(WidgetTester tester, {required bool toLeft}) async {
  await tester.drag(find.text(_title), Offset(toLeft ? -300 : 300, 0));
  await _settle(tester);
}

Future<void> _unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: vuốt trái xóa vào thùng rác; Hoàn tác khôi phục ghi chú', (tester) async {
    final trash = _Trash();
    await _pump(tester, left: SwipeAction.trash, right: SwipeAction.pin, trash: trash);
    await _swipe(tester, toLeft: true);
    await _settle(tester); // danh sách giữ nguyên trong lúc đọc lại (kho giả trễ 300 ms)
    expect(find.text(_title), findsNothing);
    expect(find.text('Đã chuyển vào thùng rác'), findsOneWidget);
    expect(trash.restored, isEmpty);
    await _settle(tester);
    await tester.tap(find.text('Hoàn tác'));
    await _settle(tester);
    expect(trash.restored, hasLength(1), reason: 'Hoàn tác khôi phục đúng ghi chú vừa xóa');
    await _unmount(tester);
  });

  testWidgets('mặc định: vuốt phải ghim, ghi chú vẫn còn trong danh sách', (tester) async {
    await _pump(tester, left: SwipeAction.trash, right: SwipeAction.pin);
    await _swipe(tester, toLeft: false);
    expect(find.text('Đã ghim — chỉ bạn thấy'), findsOneWidget);
    await _show(tester, _title);
    expect(find.text(_title), findsOneWidget);
    await _unmount(tester);
  });

  testWidgets('đổi cài đặt: vuốt trái thành ghim, vuốt phải thành xóa', (tester) async {
    await _pump(tester, left: SwipeAction.pin, right: SwipeAction.trash);
    await _swipe(tester, toLeft: true);
    expect(find.text('Đã ghim — chỉ bạn thấy'), findsOneWidget);
    expect(find.text('Đã chuyển vào thùng rác'), findsNothing);
    ScaffoldMessenger.of(tester.element(find.byType(NotesPage))).hideCurrentSnackBar();
    await _settle(tester);
    await tester.scrollUntilVisible(find.text('Menu tiệc cuối năm'), 200, scrollable: find.byType(Scrollable).first);
    await tester.drag(find.text('Menu tiệc cuối năm'), const Offset(300, 0));
    await _settle(tester);
    await _settle(tester); // danh sách giữ nguyên trong lúc đọc lại (kho giả trễ 300 ms)
    expect(find.text('Đã chuyển vào thùng rác'), findsOneWidget);
    expect(find.text('Menu tiệc cuối năm'), findsNothing);
    await _unmount(tester);
  });

  testWidgets('"Giữ nguyên": vuốt bên đó không làm gì', (tester) async {
    await _pump(tester, left: SwipeAction.none, right: SwipeAction.none);
    await _swipe(tester, toLeft: true);
    await _swipe(tester, toLeft: false);
    expect(find.text(_title), findsOneWidget);
    expect(find.byType(SnackBar), findsNothing);
    await _unmount(tester);
  });

  testWidgets('chuyển thư mục: vuốt mở bảng chọn thư mục rồi báo tên thư mục', (tester) async {
    await _pump(tester, left: SwipeAction.move, right: SwipeAction.none);
    await _swipe(tester, toLeft: true);
    await _settle(tester);
    await tester.tap(find.byKey(const Key('folder-f2')));
    await _settle(tester);
    expect(find.text('Đã chuyển vào “Ý tưởng sản phẩm”'), findsOneWidget);
    await _show(tester, _title);
    expect(find.text(_title), findsOneWidget);
    await _unmount(tester);
  });

  for (final r in [WorkspaceRole.commenter, WorkspaceRole.viewer]) {
    testWidgets('${r.name}: Xóa bị khóa thì vuốt thành "Giữ nguyên", Ghim vẫn dùng được; cài đặt đã lưu không đổi', (tester) async {
      await _pump(tester, left: SwipeAction.trash, right: SwipeAction.pin, role: r);
      await _swipe(tester, toLeft: true);
      expect(find.text(_title), findsOneWidget);
      expect(find.byType(SnackBar), findsNothing);
      await _swipe(tester, toLeft: false);
      expect(find.text('Đã ghim — chỉ bạn thấy'), findsOneWidget);
      await _unmount(tester);
    });
  }

  testWidgets('trình đọc màn hình: mỗi bên vuốt có hành động tùy chỉnh đúng tên', (tester) async {
    final h = tester.ensureSemantics();
    await _pump(tester, left: SwipeAction.trash, right: SwipeAction.pin);
    final data = tester.getSemantics(find.bySemanticsLabel(RegExp(_title)).first).getSemanticsData();
    final labels = data.customSemanticsActionIds?.map((id) => CustomSemanticsAction.getAction(id)!.label).toSet() ?? {};
    expect(labels, containsAll(['Xóa', 'Ghim / bỏ ghim']));
    h.dispose();
    await _unmount(tester);
  });

  testWidgets('200% và nền tối: kéo dở dòng không tràn', (tester) async {
    await _pump(tester, left: SwipeAction.trash, right: SwipeAction.pin, scale: 2, b: Brightness.dark);
    final g = await tester.startGesture(tester.getCenter(find.text(_title)));
    await g.moveBy(const Offset(-120, 0));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await g.moveBy(const Offset(240, 0));
    await tester.pump();
    expect(tester.takeException(), isNull);
    await g.up();
    await _settle(tester);
    await _unmount(tester);
  });
}
