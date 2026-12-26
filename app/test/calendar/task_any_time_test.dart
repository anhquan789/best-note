import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/core/utils/zoned_time.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/features/calendar/widgets/day_tasks.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Q300: đặt giờ bất kỳ cho việc (ngoài lưới 06:00 đến 21:30).
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final l = lookupAppLocalizations(const Locale('vi'));
final _now = DateTime(2026, 12, 26, 9);
const _tz = 'Asia/Ho_Chi_Minh';

void main() {
  setUpAll(loadTestFonts);
  late FakeTasksRepository repo;
  late ProviderContainer c;

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 6; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  List<DayTask> tasks() => c.read(tasksProvider).requireValue.tasks;
  int? minutes(String id) => tasks().firstWhere((t) => t.id == id).minutesIn(_tz);

  Future<BuildContext> boot(WidgetTester tester, {List<DayTask> extra = const []}) async {
    await tester.binding.setSurfaceSize(const Size(402, 1400));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    repo = FakeTasksRepository();
    late BuildContext context;
    await tester.pumpWidget(ProviderScope(
      key: UniqueKey(),
      overrides: [tasksRepositoryProvider.overrideWithValue(repo), currentRoleProvider.overrideWith(_Owner.new), clockProvider.overrideWithValue(() => _now)],
      child: MaterialApp(
        theme: buildTheme(Brightness.light),
        home: Scaffold(body: Consumer(builder: (ctx, ref, _) {
          context = ctx;
          final data = ref.watch(tasksProvider).asData?.value;
          return ListView(children: [for (final t in data?.tasks ?? const <DayTask>[]) TaskLine(key: ValueKey(t.id), task: t, labels: ref.watch(calendarLabelsProvider), canEdit: true)]);
        })),
      ),
    ));
    c = ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    await settle(tester);
    for (final t in extra) {
      final done = repo.create(t);
      await settle(tester);
      await done;
    }
    if (extra.isNotEmpty) {
      c.invalidate(tasksProvider);
      await settle(tester);
    }
    return context;
  }

  Future<void> close(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 6));
  }

  Future<void> pick(WidgetTester tester, String hour, String minute) async {
    expect(find.byKey(const Key('time-which-end')), findsNothing, reason: 'việc chỉ có một giờ');
    await tester.ensureVisible(find.byKey(Key('hour-$hour')));
    await tester.tap(find.byKey(Key('hour-$hour')));
    await settle(tester);
    await tester.ensureVisible(find.byKey(Key('min-$minute')));
    await tester.tap(find.byKey(Key('min-$minute')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('time-done')));
    await settle(tester);
  }

  testWidgets('bảng sửa: Giờ khác đặt được 22:00, lưu đúng', (tester) async {
    await boot(tester);
    await tester.tap(find.byKey(const Key('task-open-t2')));
    await settle(tester);
    await tester.tap(find.byKey(const Key('task-time-other')));
    await settle(tester);
    await pick(tester, '22', '00');
    await tester.tap(find.byKey(const Key('task-save')));
    await settle(tester);
    expect(minutes('t2'), 22 * 60);
    await close(tester);
  });

  testWidgets('bảng đặt giờ: Giờ khác đặt được 09:15', (tester) async {
    final context = await boot(tester);
    showTaskTimeSheet(context, tasks().firstWhere((t) => t.id == 't2')).ignore();
    await settle(tester);
    await tester.tap(find.text(l.dayOtherTime));
    await settle(tester);
    await pick(tester, '09', '15');
    expect(minutes('t2'), 9 * 60 + 15);
    await close(tester);
  });

  testWidgets('bảng thêm việc: đặt giờ ngay khi tạo', (tester) async {
    final context = await boot(tester);
    showAddTask(context, _now).ignore();
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Gọi khuya');
    await tester.tap(find.text(l.dayOtherTime));
    await settle(tester);
    await pick(tester, '23', '45');
    await tester.tap(find.text(l.dayAdd));
    await settle(tester);
    expect(tasks().firstWhere((t) => t.title == 'Gọi khuya').minutesIn(_tz), 23 * 60 + 45);
    await close(tester);
  });

  testWidgets('giờ lẻ đang có (ví dụ nhập từ tệp) hiện được chọn', (tester) async {
    final context = await boot(tester, extra: [DayTask.timed(id: 'le', title: 'Giờ lẻ', dueUtc: utcFromWall(DateTime(2026, 12, 26, 9, 10), _tz), tz: _tz)]);
    showTaskTimeSheet(context, tasks().firstWhere((t) => t.id == 'le')).ignore();
    await settle(tester);
    expect(tester.getSemantics(find.text('09:10').last).flagsCollection.isSelected.toBoolOrNull(), isTrue);
    await close(tester);
  });

  testWidgets('trình đọc màn hình bấm được ô giờ và ô Giờ khác', (tester) async {
    final context = await boot(tester);
    showTaskTimeSheet(context, tasks().firstWhere((t) => t.id == 't2')).ignore();
    await settle(tester);
    for (final text in ['09:00', l.dayOtherTime]) {
      expect(tester.getSemantics(find.text(text)), isSemantics(label: text, isButton: true, hasTapAction: true), reason: text);
    }
    await close(tester);
  });

  testWidgets('bảng thêm việc: chữ phóng to 200% trên máy hẹp, đã chọn giờ vẫn không tràn', (tester) async {
    final context = await boot(tester);
    await tester.binding.setSurfaceSize(const Size(320, 900));
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    showAddTask(context, _now).ignore();
    await settle(tester);
    await tester.tap(find.text(l.dayOtherTime));
    await settle(tester);
    await tester.tap(find.byKey(const Key('time-done')));
    await settle(tester);
    expect(find.text(l.dayRemoveTime), findsOneWidget);
    expect(tester.takeException(), isNull);
    await close(tester);
  });
}
