import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_folders_repository.dart';
import 'package:best_note/data/fake/fake_tags_repository.dart';
import 'package:best_note/data/fake/fake_tasks_repository.dart';
import 'package:best_note/data/fake/fake_templates_repository.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/providers/tasks_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/features/calendar/calendar_event_edit_page.dart';
import 'package:best_note/features/calendar/widgets/day_tasks.dart';
import 'package:best_note/features/folders/folders_page.dart';
import 'package:best_note/features/notes/templates_page.dart';
import 'package:best_note/features/tags/tags_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/error_l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

/// Q289: máy khác xóa đúng mục đang sửa thì bấm Lưu phải báo rõ, không báo đã lưu, không mất chữ.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

final l = lookupAppLocalizations(const Locale('vi'));
final _now = DateTime(2026, 10, 26, 10, 40);

class _Tasks extends FakeTasksRepository {
  final gone = <String>{};
  @override
  Future<TasksData> load({required DateTime today, required DateTime from, required DateTime to}) async {
    final d = await super.load(today: today, from: from, to: to);
    return TasksData(tasks: [for (final t in d.tasks) if (!gone.contains(t.id)) t], from: d.from, to: d.to);
  }
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 5; i++) {
    await tester.pump(const Duration(milliseconds: 400));
  }
}

Future<ProviderContainer> boot(WidgetTester tester, Widget home, List overrides) async {
  await tester.binding.setSurfaceSize(const Size(402, 1400));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final router = GoRouter(routes: [
    GoRoute(path: '/', builder: (_, _) => Scaffold(body: home)),
    GoRoute(path: '/calendar', builder: (_, _) => const Scaffold(body: Text('LỊCH'))),
  ]);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [currentRoleProvider.overrideWith(_Owner.new), clockProvider.overrideWithValue(() => _now), reminderCoordinatorProvider.overrideWithValue(null), ...overrides],
    child: MaterialApp.router(theme: buildTheme(Brightness.light), routerConfig: router),
  ));
  await settle(tester);
  return ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
}

/// Bản kéo về đã xóa mục: kho đổi rồi các danh sách đọc lại.
Future<void> remoteDelete(WidgetTester tester, ProviderContainer c, Future<void> Function() delete) async {
  final done = delete();
  await settle(tester);
  await done;
  c.read(localWriteTickProvider.notifier).bump();
  await settle(tester);
}

Future<void> close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

Future<T> wait<T>(WidgetTester tester, Future<T> f) async {
  await settle(tester);
  return f;
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('sự kiện: chữ đang gõ còn nguyên, Lưu báo đã bị xóa, tạo lại thành sự kiện mới', (tester) async {
    final repo = FakeCalendarRepository();
    final data = await wait(tester, repo.load(_now));
    final old = data.events.firstWhere((e) => !e.isRecurring && !e.allDay);
    final c = await boot(tester, CalendarEventEditPage(eventId: old.id), [calendarRepositoryProvider.overrideWithValue(repo)]);
    await tester.enterText(find.byType(TextField).first, 'Tên tôi vừa gõ');
    await remoteDelete(tester, c, () => repo.deleteEvent(old.id, revision: old.revision));
    expect(find.text('Tên tôi vừa gõ'), findsOneWidget, reason: 'form không bị thay bằng màn "không tìm thấy"');
    await tester.tap(find.text(l.calSaveEvent));
    await settle(tester);
    expect(find.text(l.errEventNotFoundDeleted), findsOneWidget);
    expect(find.text(l.calSavedChanges), findsNothing);
    var events = (await wait(tester, repo.load(_now))).events;
    expect(events.where((e) => e.title == 'Tên tôi vừa gõ'), isEmpty, reason: 'không lặng lẽ tạo lại');
    await tester.tap(find.byKey(const Key('event-recreate')));
    await settle(tester);
    events = (await wait(tester, repo.load(_now))).events;
    final made = events.singleWhere((e) => e.title == 'Tên tôi vừa gõ');
    expect(made.id, isNot(old.id));
    expect(made.startUtc, old.startUtc);
    await close(tester);
  });

  testWidgets('sự kiện: tạo lại cũng kiểm tên như Lưu', (tester) async {
    final repo = FakeCalendarRepository();
    final data = await wait(tester, repo.load(_now));
    final old = data.events.firstWhere((e) => !e.isRecurring && !e.allDay);
    final c = await boot(tester, CalendarEventEditPage(eventId: old.id), [calendarRepositoryProvider.overrideWithValue(repo)]);
    await remoteDelete(tester, c, () => repo.deleteEvent(old.id, revision: old.revision));
    await tester.tap(find.text(l.calSaveEvent));
    await settle(tester);
    final before = (await wait(tester, repo.load(_now))).events.length;
    await tester.enterText(find.byType(TextField).first, '  ');
    await tester.tap(find.byKey(const Key('event-recreate')));
    await settle(tester);
    expect((await wait(tester, repo.load(_now))).events.length, before);
    expect(find.text(l.errMsg(validateEventTitle('')!)), findsOneWidget, reason: 'báo ngay dưới ô tên');
    expect(find.text(l.errEventNotFoundDeleted), findsOneWidget, reason: 'vẫn biết vì sao có nút tạo lại');
    await close(tester);
  });

  testWidgets('sự kiện: xóa xong mà danh sách chưa kịp đọc lại thì kho báo, vẫn cho tạo lại', (tester) async {
    final repo = FakeCalendarRepository();
    final old = (await wait(tester, repo.load(_now))).events.firstWhere((e) => !e.isRecurring && !e.allDay);
    await boot(tester, CalendarEventEditPage(eventId: old.id), [calendarRepositoryProvider.overrideWithValue(repo)]);
    await tester.enterText(find.byType(TextField).first, 'Tên tôi vừa gõ');
    final gone = repo.deleteEvent(old.id, revision: old.revision);
    await settle(tester);
    await gone;
    await tester.tap(find.text(l.calSaveEvent));
    await settle(tester);
    expect(find.text(l.errEventNotFoundElsewhere), findsOneWidget);
    expect(find.byKey(const Key('event-recreate')), findsOneWidget);
    expect(find.text('Tên tôi vừa gõ'), findsOneWidget);
    await close(tester);
  });

  testWidgets('thư mục: Lưu báo đã bị xóa, giữ chữ, không báo đã lưu', (tester) async {
    final repo = FakeFoldersRepository();
    final c = await boot(tester, const FoldersPage(), [foldersRepositoryProvider.overrideWithValue(repo)]);
    await tester.tap(find.bySemanticsLabel(l.foldersActionsLabel('Khách hàng')));
    await settle(tester);
    await tester.tap(find.text(l.foldersActRename));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Đối tác');
    await remoteDelete(tester, c, () => repo.delete('f3', notesToTrash: false));
    await tester.tap(find.text(l.foldersSave));
    await settle(tester);
    expect(find.text(l.errItemDeletedElsewhere), findsOneWidget);
    expect(find.text('Đối tác'), findsOneWidget);
    expect(find.text(l.foldersSaved), findsNothing);
    expect((await wait(tester, repo.load())).map((f) => f.id), isNot(contains('f3')));
    await close(tester);
  });

  testWidgets('thẻ: Lưu báo đã bị xóa, giữ chữ, không báo đã lưu', (tester) async {
    final repo = FakeTagsRepository();
    final c = await boot(tester, const TagsPage(), [tagsRepositoryProvider.overrideWithValue(repo)]);
    final tag = (await wait(tester, repo.load())).first;
    await tester.tap(find.bySemanticsLabel(l.tagsEditLabel(tag.name)));
    await settle(tester);
    await tester.enterText(find.byType(TextField).last, 'tên-mới');
    await remoteDelete(tester, c, () => repo.delete(tag.id));
    await tester.tap(find.text(l.tagsSave));
    await settle(tester);
    expect(find.text(l.errItemDeletedElsewhere), findsOneWidget);
    expect(find.text('tên-mới'), findsOneWidget);
    expect(find.text(l.tagsSaved), findsNothing);
    await close(tester);
  });

  testWidgets('mẫu: Lưu tên mới báo đã bị xóa, giữ chữ', (tester) async {
    final repo = FakeTemplatesRepository();
    final c = await boot(tester, const TemplatesPage(), [templatesRepositoryProvider.overrideWithValue(repo)]);
    final list = await wait(tester, repo.load());
    final made = await wait(tester, repo.create('Mẫu của tôi', list.first.blocks));
    c.read(localWriteTickProvider.notifier).bump();
    await settle(tester);
    final index = c.read(templatesProvider).requireValue.indexWhere((t) => t.id == made.id);
    for (var i = 0; i < index; i++) {
      await tester.tap(find.bySemanticsLabel(l.tplNext));
      await settle(tester);
    }
    await tester.tap(find.bySemanticsLabel(l.tplActions('Mẫu của tôi')));
    await settle(tester);
    await tester.tap(find.text(l.tplRename));
    await settle(tester);
    await tester.enterText(find.byType(TextField), 'Tên mẫu mới');
    await remoteDelete(tester, c, () => repo.delete(made.id));
    await tester.tap(find.text(l.tplSave));
    await settle(tester);
    expect(find.text(l.errItemDeletedElsewhere), findsOneWidget);
    expect(find.text('Tên mẫu mới'), findsOneWidget);
    expect(find.text(l.tplRenamed), findsNothing);
    await close(tester);
  });

  testWidgets('việc: bảng đặt giờ của việc đã bị xóa thì báo rõ, không tạo lại (đã đúng sẵn)', (tester) async {
    final repo = _Tasks();
    late BuildContext context;
    final c = await boot(tester, Builder(builder: (ctx) {
      context = ctx;
      return const SizedBox();
    }), [tasksRepositoryProvider.overrideWithValue(repo)]);
    final sub = c.listen(tasksProvider, (_, _) {});
    await settle(tester);
    final task = c.read(tasksProvider).requireValue.tasks.first;
    showTaskTimeSheet(context, task).ignore();
    await settle(tester);
    repo.gone.add(task.id);
    c.read(localWriteTickProvider.notifier).bump();
    await settle(tester);
    await tester.tap(find.text(l.dayRemoveTime));
    await settle(tester);
    expect(find.text(l.errTaskNotFoundDeleted), findsOneWidget);
    expect(c.read(tasksProvider).requireValue.tasks.where((t) => t.id == task.id), isEmpty);
    sub.close();
    await close(tester);
  });
}
