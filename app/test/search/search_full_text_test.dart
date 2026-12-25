import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/db/app_database.dart';
import 'package:best_note/data/drift/drift_notes_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/database_providers.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/search/note_bodies.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/features/search/search_page.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../data/db/db_helper.dart';
import '../support/test_fonts.dart';

/// Q252: tìm trong toàn bộ nội dung ghi chú (Drift thật), không chỉ 140 ký tự đầu.
const _head = 'Mở đầu biên bản.';
final _filler = List.filled(40, 'nội dung dài dòng không liên quan').join(' ');

List<DocBlock> _long(String id, String tail) => [
      DocBlock(id: '$id-1', kind: DocBlockKind.paragraph, text: '$_head $_filler'),
      DocBlock(id: '$id-2', kind: DocBlockKind.paragraph, text: _filler),
      DocBlock(id: '$id-3', kind: DocBlockKind.paragraph, text: tail),
    ];

Future<ProviderContainer> _open(WidgetTester tester, AppDatabase db, {Future<NoteBodies> Function()? bodies}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(ProviderScope(
    overrides: [
      useLocalDataProvider.overrideWithValue(true),
      appDatabaseProvider.overrideWithValue(db),
      baseDatabaseProvider.overrideWithValue(db),
      notesRepositoryProvider.overrideWithValue(DriftNotesRepository(db)),
      if (bodies != null) noteBodiesProvider.overrideWith((ref) => bodies()),
    ],
    child: MaterialApp(
      locale: const Locale('vi'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      theme: buildTheme(Brightness.light),
      home: const Scaffold(body: SearchPage()),
    ),
  ));
  await _settle(tester);
  return ProviderScope.containerOf(tester.element(find.byType(SearchPage)));
}

Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.pump(const Duration(milliseconds: 200));
  }
}

Future<void> _type(WidgetTester tester, String q) async {
  await tester.enterText(find.byType(TextField), q);
  await _settle(tester);
}

Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

Finder _shown(String s) => find.textContaining(s, findRichText: true);

/// Đoạn trích của kết quả có tô sáng đúng [part].
bool _marked(WidgetTester tester, String part) {
  var found = false;
  for (final r in tester.widgetList<RichText>(find.byType(RichText))) {
    r.text.visitChildren((s) {
      if (s is TextSpan && s.text == part && s.style?.backgroundColor != null) found = true;
      return true;
    });
  }
  return found;
}

void main() {
  setUpAll(loadTestFonts);

  testWidgets('từ ở cuối ghi chú dài: tìm ra khi gõ có dấu và không dấu; đoạn trích quanh chỗ khớp, có tô sáng', (tester) async {
    final db = memoryDb();
    await db.notes.insert(note('n1', title: 'Biên bản', blocks: _long('n1', 'Chốt thanh toán đợt cuối.')));
    await _open(tester, db);
    for (final q in ['thanh toán', 'thanh toan']) {
      await _type(tester, q);
      expect(_shown('Biên bản'), findsOneWidget, reason: q);
      expect(_shown('đợt cuối'), findsOneWidget, reason: 'đoạn trích quanh chỗ khớp ($q)');
      expect(_shown(_head), findsNothing, reason: 'không phải đầu ghi chú');
      expect(_marked(tester, 'thanh'), isTrue, reason: q);
    }
    await _close(tester);
  });

  testWidgets('tiếng Nhật ở cuối ghi chú dài', (tester) async {
    final db = memoryDb();
    await db.notes.insert(note('n1', title: 'Biên bản', blocks: _long('n1', '来週の予算会議を準備する。')));
    await _open(tester, db);
    await _type(tester, '予算会議');
    expect(_shown('を準備する'), findsOneWidget);
    expect(_marked(tester, '予算会議'), isTrue);
    await _close(tester);
  });

  testWidgets('ghi chú khóa: chỉ khớp tiêu đề, không trích nội dung (kể cả khi cho hiện xem trước)', (tester) async {
    final db = memoryDb();
    await db.notes.insert(note('k', title: 'Sổ riêng', blocks: _long('k', 'mật khẩu két sắt là 1234')));
    await db.notes.insert(note('k2', title: 'Sổ hở', blocks: [const DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'chìa khóa dưới thảm')]));
    final c = await _open(tester, db);
    c.read(noteLockSettingsProvider.notifier).set('k', const NoteLockSettings(enabled: true));
    c.read(noteLockSettingsProvider.notifier).set('k2', const NoteLockSettings(enabled: true, hidePreview: false));
    await _settle(tester);
    for (final q in ['két sắt', 'chìa khóa']) {
      await _type(tester, q);
      expect(_shown('Sổ '), findsNothing, reason: q);
    }
    await _type(tester, 'sổ');
    expect(_shown('Sổ riêng'), findsOneWidget);
    expect(_shown('Sổ hở'), findsOneWidget);
    for (final secret in [_head, 'két sắt', 'chìa khóa']) {
      expect(_shown(secret), findsNothing, reason: secret);
    }
    await _close(tester);
  });

  testWidgets('thùng rác và không gian khác không hiện', (tester) async {
    final db = memoryDb();
    await db.notes.insert(note('rac', title: 'Đã xóa', blocks: _long('rac', 'kho báu')));
    await db.notes.softDelete('rac', by: 'u1', at: DateTime.utc(2026, 12, 1));
    await AppDatabase.view(db, 'khong-gian-khac').notes.insert(note('xa', title: 'Nơi khác', blocks: _long('xa', 'kho báu')));
    await db.notes.insert(note('n1', title: 'Của tôi', blocks: _long('n1', 'kho báu')));
    await _open(tester, db);
    await _type(tester, 'kho báu');
    expect(_shown('Của tôi'), findsOneWidget);
    expect(_shown('Đã xóa'), findsNothing);
    expect(_shown('Nơi khác'), findsNothing);
    await _close(tester);
  });

  testWidgets('ghi chú sửa khi đang mở Tìm kiếm thì kết quả theo nội dung mới', (tester) async {
    final db = memoryDb();
    await db.notes.insert(note('n1', title: 'Biên bản', blocks: _long('n1', 'bản cũ')));
    final c = await _open(tester, db);
    await _type(tester, 'bổ sung sau');
    expect(_shown('Biên bản'), findsNothing);
    await db.notes.upsert(note('n1', title: 'Biên bản', blocks: _long('n1', 'bổ sung sau'), revision: 2));
    c.read(localWriteTickProvider.notifier).bump();
    await _settle(tester);
    expect(_shown('Biên bản'), findsOneWidget);
    await _close(tester);
  });

  testWidgets('nạp toàn văn bị lỗi: báo lỗi và cho thử lại, không nói "không có kết quả"', (tester) async {
    final db = memoryDb();
    await db.notes.insert(note('n1', title: 'Biên bản', blocks: _long('n1', 'kho báu')));
    var broken = true;
    await _open(tester, db, bodies: () async => broken ? throw StateError('hỏng') : NoteBodies({'n1': 'kho báu'}));
    await _type(tester, 'kho báu');
    expect(_shown('Không có kết quả'), findsNothing);
    expect(find.text('Chưa tìm được lúc này'), findsOneWidget);
    broken = false;
    await tester.tap(find.text('Thử lại'));
    await _settle(tester);
    expect(_shown('Biên bản'), findsOneWidget);
    await _close(tester);
  });
}
