import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/db/note_record.dart';
import 'package:best_note/data/repositories/note_actions_repository.dart';
import 'package:best_note/data/export/json_export.dart';
import 'package:best_note/data/export/workspace_archive.dart';
import 'package:best_note/data/export/zip_store.dart';
import 'package:best_note/data/fake/in_memory_doc_store.dart';
import 'package:best_note/data/firebase/firestore_remote_gateway.dart';
import 'package:best_note/data/import/note_import.dart';
import 'package:best_note/data/import/note_importer.dart';
import 'package:best_note/data/models/folder.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/models/note_template.dart';
import 'package:best_note/data/models/tag.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/import_providers.dart';
import 'package:best_note/data/sync/pull_engine.dart';
import 'package:best_note/data/sync/sync_engine.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Q353: nhập lại bản sao lưu JSON giữ ghim, ngày sửa, mô tả/biểu tượng/màu của mẫu, thư mục và thẻ trống.
final _now = DateTime.utc(2026, 12, 20, 9);
final _old = DateTime.utc(2025, 3, 4, 5, 6);

NoteRecord _note(String id, {bool pinned = false, DateTime? updatedAt}) => NoteRecord(
      doc: NoteDocument(id: id, title: 'G $id', blocks: [DocBlock(id: '$id-b', kind: DocBlockKind.paragraph, text: 'x')]),
      updatedAt: updatedAt ?? _old,
      pinned: pinned,
    );

NoteTemplate _template({String description = 'Dùng cho họp tuần', String icon = 'calendar', int colorIndex = 5, String name = 'Họp'}) =>
    NoteTemplate(id: 'm1', name: name, description: description, icon: icon, colorIndex: colorIndex, custom: true, blocks: const [TemplateBlock(TemplateBlockKind.heading, 'Đầu')]);

ImportPreview _preview({List<NoteRecord> notes = const [], List<Folder> folders = const [], List<Tag> tags = const [], List<NoteTemplate> templates = const []}) => parseNoteImport(
      'x.zip',
      zipStore(buildArchive(WorkspaceExport(workspaceName: 'W', exportedAt: _now, notes: notes, folders: folders, tags: tags, templates: templates), include: const ExportInclude(), format: ExportFormat.json)),
    );

Future<ProviderContainer> _container() async {
  SharedPreferences.setMockInitialValues({});
  final c = ProviderContainer(overrides: [
    useLocalDataProvider.overrideWithValue(true),
    clockProvider.overrideWithValue(() => _now),
    sharedPreferencesProvider.overrideWithValue(await SharedPreferences.getInstance()),
  ]);
  addTearDown(c.dispose);
  return c;
}

Future<(ProviderContainer, AppDatabase, ImportResult)> _import(ImportPreview p, {Future<void> Function(AppDatabase db)? before}) async {
  final c = await _container();
  final db = c.read(appDatabaseProvider);
  await before?.call(db);
  return (c, db, await c.read(noteImporterProvider).run(p));
}

Future<Map<String, NoteRecord>> _byTitle(AppDatabase db) async => {for (final n in await db.notes.listActive()) n.doc.title: n};

final _folder = const Folder(id: 'f1', name: 'Trống', count: 0, colorIndex: 4);
final _tag = const Tag(id: 't1', name: 'chưadùng', count: 0, colorIndex: 2);

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();

  test('giữ ghim và ngày sửa, kể cả ghi chú có màu và thẻ (các bước ghi sau không đè ngày)', () async {
    final styled = NoteRecord(doc: _note('b').doc, updatedAt: _old, colorIndex: 3, tagIds: const ['t1']);
    final (_, db, _) = await _import(_preview(notes: [_note('a', pinned: true), styled], tags: [_tag]));
    final got = await _byTitle(db);
    expect(got['G a']!.pinned, isTrue);
    expect(got['G b']!.pinned, isFalse);
    expect(got['G a']!.updatedAt, _old);
    expect(got['G b']!.updatedAt, _old);
  });

  test('ngày sửa ở tương lai thì lấy giờ lúc nhập', () async {
    final (_, db, _) = await _import(_preview(notes: [_note('a', updatedAt: DateTime.utc(2030))]));
    expect((await db.notes.listActive()).single.updatedAt, _now);
  });

  test('ngày sửa vô lý trong tệp lạ (trước 1970) thì lấy giờ lúc nhập', () async {
    final (_, db, _) = await _import(_preview(notes: [_note('a', updatedAt: DateTime.utc(1)), _note('b', updatedAt: DateTime.utc(1969, 12, 31))]));
    expect({for (final n in await db.notes.listActive()) n.updatedAt}, {_now});
  });

  test('không ghim quá mức cho phép, tính cả ghi chú đang ghim sẵn', () async {
    final (_, db, _) = await _import(
      _preview(notes: [for (var i = 0; i < 7; i++) _note('$i', pinned: true)]),
      before: (db) => db.notes.insert(_note('co-san', pinned: true)),
    );
    expect((await db.notes.listActive()).where((n) => n.pinned), hasLength(NoteActionsRepository.maxPinned));
  });

  test('mẫu giữ mô tả, biểu tượng, màu; giá trị lạ về mặc định và mô tả quá dài bị cắt', () async {
    final (_, db, _) = await _import(_preview(templates: [_template(), _template(name: 'Lạ', icon: '../x', colorIndex: 99, description: 'd' * 5000)]));
    final got = {for (final t in await db.templates.all()) t.name: t};
    expect((got['Họp']!.description, got['Họp']!.icon, got['Họp']!.colorIndex), ('Dùng cho họp tuần', 'calendar', 5));
    expect((got['Lạ']!.icon, got['Lạ']!.colorIndex), ('star', 3));
    expect(got['Lạ']!.description.length, 500);
  });

  test('thư mục và thẻ không có ghi chú vẫn được tạo; trùng tên thì dùng cái đang có', () async {
    final (_, db, result) = await _import(
      _preview(folders: [_folder, const Folder(id: 'f2', name: 'sẵn', count: 0, colorIndex: 1)], tags: [_tag], templates: [_template()]),
      before: (db) => db.folders.insert(const Folder(id: 'co', name: 'Sẵn', count: 0, colorIndex: 7)),
    );
    expect({for (final f in await db.folders.all()) f.name: f.colorIndex}, {'Sẵn': 7, 'Trống': 4});
    expect({for (final t in await db.tags.all()) t.name: t.colorIndex}, {'chưadùng': 2});
    expect((result.createdFolderIds.length, result.createdTagIds.length), (1, 1));
  });

  test('hoàn tác gỡ sạch cả thư mục, thẻ, mẫu, ghi chú ghim', () async {
    final (c, db, result) = await _import(_preview(notes: [_note('a', pinned: true)], folders: [_folder], tags: [_tag], templates: [_template()]));
    await c.read(noteImporterProvider).undo(result);
    expect(await db.notes.listActive(), isEmpty);
    expect(await db.folders.all(), isEmpty);
    expect(await db.tags.all(), isEmpty);
    expect(await db.templates.all(), isEmpty);
    expect((await db.outbox.counts()).pending, 0);
  });

  test('đồng bộ gửi đúng giá trị của mẫu, thư mục, thẻ; kéo lại không đè ghim và ngày sửa trên máy nhập', () async {
    final (_, db, _) = await _import(_preview(notes: [_note('a', pinned: true)], folders: [_folder], tags: [_tag], templates: [_template()]));
    final store = InMemoryDocStore();
    final gateway = FirestoreRemoteGateway(store: store, uid: 'u1');
    await gateway.ensurePersonalWorkspace('Nhà');
    final report = await SyncEngine(db: db, gateway: gateway, now: () => _now, jitter: () => 0.5).syncOnce();
    expect((report.rejected, report.failed), (0, 0));
    final base = 'workspaces/p_u1';
    final templateId = (await db.templates.all()).single.id;
    final template = await store.get('$base/templates/$templateId');
    expect((template!['description'], template['icon'], template['colorIndex']), ('Dùng cho họp tuần', 'calendar', 5));
    await PullEngine(db: db, store: store, uid: 'u1').pull();
    final note = (await db.notes.listActive()).single;
    expect((note.pinned, note.updatedAt), (true, _old));
  });
}
