import 'dart:ui';

import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/errors/err_code.dart';
import 'package:best_note/data/fake/fake_calendar_repository.dart';
import 'package:best_note/data/fake/fake_folders_repository.dart';
import 'package:best_note/data/fake/fake_share_repository.dart';
import 'package:best_note/data/fake/fake_tags_repository.dart';
import 'package:best_note/data/fake/fake_templates_repository.dart';
import 'package:best_note/data/fake/fake_trash_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/folder.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/models/share_link.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:best_note/data/providers/calendar_providers.dart';
import 'package:best_note/data/providers/folders_providers.dart';
import 'package:best_note/data/providers/share_providers.dart';
import 'package:best_note/data/providers/tags_providers.dart';
import 'package:best_note/data/providers/templates_providers.dart';
import 'package:best_note/data/providers/trash_providers.dart';
import 'package:best_note/data/repositories/calendar_repository.dart';
import 'package:best_note/data/repositories/folders_repository.dart';
import 'package:best_note/data/repositories/share_repository.dart';
import 'package:best_note/data/repositories/tags_repository.dart';
import 'package:best_note/data/repositories/templates_repository.dart';
import 'package:best_note/data/repositories/trash_repository.dart';
import 'package:best_note/data/tasks/note_tasks.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:best_note/l10n/error_l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';

/// Q61 lát 3: các nhánh ném lỗi có mã `ErrCode` mà test cũ chưa chạy tới (repository gặp lỗi lạ, hàm thuần sai đầu vào).
/// Mỗi ca kiểm đúng mã (so `message` với `ErrCode.x.msg`) và bản dịch en/ja qua `errMsg`.
class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Lỗi lạ (không phải `*Exception`) từ tầng lưu: provider phải đổi thành thông báo có mã, không để lộ lỗi gốc.
class _Boom implements Exception {
  @override
  String toString() => 'boom';
}

class _BoomFolders extends FakeFoldersRepository {
  @override
  Future<Folder> create(String name, int colorIndex) => throw _Boom();
}

class _BoomTags extends FakeTagsRepository {
  @override
  Future<Tag> create(String name, int colorIndex) => throw _Boom();
}

class _BoomTemplates extends FakeTemplatesRepository {
  @override
  Future<NoteTemplate> create(String name, List<TemplateBlock> blocks) => throw _Boom();
}

class _BoomTrash extends FakeTrashRepository {
  @override
  Future<void> undoRestore(String id) => throw _Boom();
}

class _BoomCalendar extends FakeCalendarRepository {
  @override
  Future<CalendarEvent> updateEvent(CalendarEvent e) => throw _Boom();
  @override
  Future<void> deleteEvent(String id, {required int revision}) => throw _Boom();
  @override
  Future<CalendarEvent> createEvent(CalendarEvent d) => throw _Boom();
}

class _BoomShare extends FakeShareRepository {
  @override
  Future<ShareLink> createMemberLink(String noteId) => throw _Boom();
}

void main() {
  final en = lookupAppLocalizations(const Locale('en')), ja = lookupAppLocalizations(const Locale('ja'));

  void expectCoded(Object e, ErrCode c) {
    expect(e.toString(), c.msg, reason: c.name);
    expect(en.errMsg(c.msg), en.errText(c));
    expect(ja.errMsg(c.msg), ja.errText(c));
    expect(en.errMsg(c.msg), isNot(c.msg));
  }

  ProviderContainer make(List<Override> o) {
    final c = ProviderContainer(overrides: [currentRoleProvider.overrideWith(_Owner.new), ...o]);
    addTearDown(c.dispose);
    return c;
  }

  test('thư mục: repository lỗi lạ khi tạo → FolderException(actionFailed)', () async {
    final c = make([foldersRepositoryProvider.overrideWithValue(_BoomFolders())]);
    await c.read(foldersProvider.future);
    await expectLater(c.read(foldersProvider.notifier).create('Mới', 1), throwsA(isA<FolderException>().having((e) => e.message, 'message', ErrCode.actionFailed.msg)));
    expectCoded(FolderException(ErrCode.actionFailed.msg), ErrCode.actionFailed);
  });

  test('thẻ: repository lỗi lạ khi tạo → TagException(actionFailed)', () async {
    final c = make([tagsRepositoryProvider.overrideWithValue(_BoomTags())]);
    await c.read(tagsProvider.future);
    await expectLater(c.read(tagsProvider.notifier).create('thẻ-mới'), throwsA(isA<TagException>().having((e) => e.message, 'message', ErrCode.actionFailed.msg)));
  });

  test('mẫu: repository lỗi lạ khi tạo → TemplateException(actionFailed)', () async {
    final c = make([templatesRepositoryProvider.overrideWithValue(_BoomTemplates())]);
    await c.read(templatesProvider.future);
    await expectLater(c.read(templatesProvider.notifier).create('Mẫu mới', const [TemplateBlock(TemplateBlockKind.paragraph, 'a')]), throwsA(isA<TemplateException>().having((e) => e.message, 'message', ErrCode.actionFailed.msg)));
  });

  test('thùng rác: hoàn tác khôi phục gặp lỗi lạ → TrashException(undoFailed)', () async {
    final c = make([trashRepositoryProvider.overrideWithValue(_BoomTrash())]);
    c.listen(trashProvider, (_, _) {});
    final list = await c.read(trashProvider.future);
    await expectLater(c.read(trashProvider.notifier).undoRestore([list.first]), throwsA(isA<TrashException>().having((e) => e.message, 'message', ErrCode.undoFailed.msg)));
  });

  test('chia sẻ: tạo liên kết thành viên gặp lỗi lạ → ShareException(actionFailed)', () async {
    final c = make([shareRepositoryProvider.overrideWithValue(_BoomShare())]);
    await c.read(shareProvider('n1').future);
    await expectLater(c.read(shareProvider('n1').notifier).ensureMemberLink(), throwsA(isA<ShareException>().having((e) => e.message, 'message', ErrCode.actionFailed.msg)));
  });

  test('lịch: sửa, xóa, khôi phục gặp lỗi lạ → CalendarException(eventSaveFailed/eventDeleteFailed/eventRestoreFailed)', () async {
    final c = make([calendarRepositoryProvider.overrideWithValue(_BoomCalendar())]);
    c.listen(calendarProvider, (_, _) {});
    final data = await c.read(calendarProvider.future);
    final ev = data.events.first;
    final n = c.read(calendarProvider.notifier);
    await expectLater(n.edit(ev.copyWith(title: 'Đổi tên')), throwsA(isA<CalendarException>().having((e) => e.message, 'message', ErrCode.eventSaveFailed.msg)));
    await expectLater(n.delete(ev.id, revision: ev.revision), throwsA(isA<CalendarException>().having((e) => e.message, 'message', ErrCode.eventDeleteFailed.msg)));
    await expectLater(n.restore(ev), throwsA(isA<CalendarException>().having((e) => e.message, 'message', ErrCode.eventRestoreFailed.msg)));
  });

  test('taskFromBlock: có cả hạn theo ngày và hạn có giờ → NoteTaskException(onePeriodType)', () {
    final doc = NoteDocument(id: 'n1', title: 't', blocks: const [DocBlock(id: 'b', kind: DocBlockKind.task, text: 'Việc')]);
    Object? err;
    try {
      taskFromBlock(doc, 'b', id: 'x', members: const {}, dueDate: DateTime.utc(2026, 12, 5), dueUtc: DateTime.utc(2026, 12, 5, 3), tz: 'UTC');
    } catch (e) {
      err = e;
    }
    expect(err, isA<NoteTaskException>());
    expectCoded(err!, ErrCode.onePeriodType);
  });

  test('mọi mã dùng trong các nhánh trên có bản dịch en/ja khác tiếng Việt', () {
    for (final c in [ErrCode.actionFailed, ErrCode.undoFailed, ErrCode.onePeriodType, ErrCode.eventSaveFailed, ErrCode.eventDeleteFailed, ErrCode.eventRestoreFailed]) {
      expectCoded(FolderException(c.msg), c);
    }
  });
}
