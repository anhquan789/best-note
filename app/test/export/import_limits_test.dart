import 'dart:convert';

import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/export/import_limits.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/export/zip_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart' show FirestoreRemoteGateway;
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/sync/payloads.dart';
import 'package:flutter_test/flutter_test.dart';

/// Q345: màn xuất phải biết trước phần nào bộ nhập sẽ không nhận. Mỗi ngưỡng thử ở đúng mức và mức + 1, rồi cho chính bộ nhập đọc gói
/// xuất ra để hai bên không lệch nhau.
final _at = DateTime.utc(2026, 11, 21);

NoteRecord _note(int i, {String text = 'x', String? title, bool trashed = false}) => NoteRecord(
      doc: NoteDocument(id: 'n$i', title: title ?? 'G $i', blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: text)]),
      updatedAt: _at,
      deletedAt: trashed ? _at : null,
    );

WorkspaceExport _data({List<NoteRecord> notes = const [], int events = 0, int tasks = 0, int templates = 0}) => WorkspaceExport(
      workspaceName: 'W',
      exportedAt: _at,
      notes: notes,
      events: [for (var i = 0; i < events; i++) CalendarEvent.allDay(id: 'e$i', title: 'S', startDate: _at)],
      tasks: [for (var i = 0; i < tasks; i++) DayTask.dated(id: 't$i', title: 'V', dueDate: _at)],
      templates: [for (var i = 0; i < templates; i++) NoteTemplate(id: 'm$i', name: 'M', description: '', icon: '', colorIndex: 0, blocks: const [], custom: true)],
    );

List<(ImportLimit, int, int)> _issues(WorkspaceExport e, {ExportFormat format = ExportFormat.json, ExportInclude include = const ExportInclude(), Set<String> hidden = const {}}) =>
    [for (final i in importLimitIssues(e, include: include, format: format, hiddenNoteIds: hidden)) (i.limit, i.count, i.max)];

ImportPreview _import(WorkspaceExport e, {ExportFormat format = ExportFormat.json}) =>
    parseNoteImport('x.zip', zipStore(buildArchive(e, include: const ExportInclude(), format: format)));

Matcher _rejected(ImportError error) => throwsA(isA<ImportException>().having((e) => e.error, 'error', error));

/// Ghi chú một khối có payload đúng [bytes] byte khi bộ nhập đo.
NoteRecord _sized(int bytes) {
  int size(int n) => utf8.encode(jsonEncode(documentPayload(NoteDocument(id: '', title: 'To', blocks: [DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'a' * n)])))).length;
  return _note(0, title: 'To', text: 'a' * (bytes - size(0)));
}

void main() {
  for (final format in ExportFormat.values) {
    test('ghi chú: đúng $maxImportNotes thì không báo, thêm một thì báo (${format.name})', () {
      final ok = _data(notes: [for (var i = 0; i < maxImportNotes; i++) _note(i)]);
      expect(_issues(ok, format: format), isEmpty);
      expect(_import(ok, format: format).notes, hasLength(maxImportNotes));
      final over = _data(notes: [...ok.notes, _note(maxImportNotes)]);
      expect(_issues(over, format: format), [(ImportLimit.notes, maxImportNotes + 1, maxImportNotes)]);
      expect(() => _import(over, format: format), _rejected(ImportError.tooMany));
    });
  }

  test('ghi chú trong thùng rác, ghi chú bị che và ghi chú không chọn xuất thì không tính', () {
    final e = _data(notes: [for (var i = 0; i < maxImportNotes; i++) _note(i), _note(maxImportNotes, trashed: true), _note(maxImportNotes + 1)]);
    expect(_issues(e, hidden: {'n${maxImportNotes + 1}'}), isEmpty);
    expect(_issues(e, include: const ExportInclude(notes: false)), isEmpty);
  });

  test('sự kiện, việc, mẫu: đúng ngưỡng thì không báo, thêm một thì báo', () {
    final ok = _data(events: maxImportEvents, tasks: maxImportTasks, templates: maxImportTemplates);
    expect(_issues(ok), isEmpty);
    expect(_import(ok).events, hasLength(maxImportEvents));
    final over = _data(events: maxImportEvents + 1, tasks: maxImportTasks + 1, templates: maxImportTemplates + 1);
    expect(_issues(over), [
      (ImportLimit.events, maxImportEvents + 1, maxImportEvents),
      (ImportLimit.tasks, maxImportTasks + 1, maxImportTasks),
      (ImportLimit.templates, maxImportTemplates + 1, maxImportTemplates),
    ]);
    expect(() => _import(over), _rejected(ImportError.tooManyItems));
    // Bỏ chọn lịch thì sự kiện không vào tệp; bản chỉ đọc được (Markdown) thì bộ nhập không đọc mục lịch và mẫu.
    expect(_issues(over, include: const ExportInclude(events: false)).map((i) => i.$1), [ImportLimit.tasks, ImportLimit.templates]);
    expect(_issues(over, format: ExportFormat.readable), isEmpty);
  });

  for (final format in ExportFormat.values) {
    test('ghi chú quá lớn: đúng ngưỡng thì không báo, hơn một byte thì báo (${format.name})', () {
      const max = FirestoreRemoteGateway.noteMaxBytes;
      final over = _data(notes: [_sized(max + (format == ExportFormat.readable ? 200 : 1)), _note(1)]);
      expect(_issues(over, format: format), [(ImportLimit.hugeNotes, 1, max ~/ 1024)]);
      expect(_import(over, format: format).tooLarge, 1);
      final ok = _data(notes: [_sized(max - (format == ExportFormat.readable ? 200 : 0))]);
      expect(_issues(ok, format: format), isEmpty);
      expect(_import(ok, format: format).tooLarge, 0);
    });
  }

  test('số tệp trong gói zip: đúng $maxImportZipEntries thì không báo, thêm một thì báo', () {
    // Gói "cả hai": mỗi ghi chú một tệp .md, cộng du-lieu.json và tệp hướng dẫn.
    const full = maxImportZipEntries - 2;
    final ok = _data(notes: [_note(0), for (var i = 1; i < full; i++) _note(i, trashed: true)]);
    expect(_issues(ok, format: ExportFormat.both), isEmpty);
    expect(_import(ok, format: ExportFormat.both).notes, hasLength(1));
    final over = _data(notes: [...ok.notes, _note(full, trashed: true)]);
    expect(_issues(over, format: ExportFormat.both), [(ImportLimit.zipEntries, maxImportZipEntries + 1, maxImportZipEntries)]);
    expect(() => _import(over, format: ExportFormat.both), _rejected(ImportError.tooMany));
    expect(_issues(over, format: ExportFormat.json), isEmpty, reason: 'bản JSON chỉ có hai tệp');
  });
}
