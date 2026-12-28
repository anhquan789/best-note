import 'package:best_note/core/utils/note_time.dart';
import 'dart:async';
import 'dart:convert';

import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/export/markdown.dart';
import 'package:best_note/data/export/note_export.dart';
import 'package:best_note/data/fake/fake_app_lock_service.dart';
import 'package:best_note/data/fake/fake_note_file_sink.dart';
import 'package:best_note/data/models/note.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/app_lock_providers.dart';
import 'package:best_note/data/providers/export_providers.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/providers/note_view_providers.dart';
import 'package:best_note/data/providers/notes_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/repositories/notes_repository.dart';
import 'package:best_note/data/security/app_lock.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/features/editor/note_export_page.dart';
import 'package:best_note/features/editor/note_lock_gate.dart';
import 'package:best_note/features/editor/note_lock_page.dart';
import 'package:best_note/features/notes/widgets/note_row.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

const doc = NoteDocument(id: 'n1', title: 'Họp kế hoạch quý 4', blocks: [
  DocBlock(id: 'a', kind: DocBlockKind.heading, text: 'Mục tiêu'),
  DocBlock(id: 'b', kind: DocBlockKind.paragraph, text: 'Ra bản beta trước 15/12.'),
  DocBlock(id: 'c', kind: DocBlockKind.task, text: 'Gửi báo giá', done: true),
]);

NoteItem item(String id) => NoteItem(id: id, title: 'Họp kế hoạch quý 4', preview: 'nội dung bí mật', time: NoteTime.none, pinned: false, folderId: '', tagIds: const [], by: const NoteUser('A', 'A', 0), collab: 0, colorIndex: 0);

class _Notes implements NotesRepository {
  @override
  Future<NotesSnapshot> loadNotes() async => NotesSnapshot(notes: [item('n1')]);
}

/// Bảng chia sẻ mở lâu (người dùng chưa chọn xong).
class _HeldSink extends FakeNoteFileSink {
  final gate = Completer<void>();
  @override
  Future<bool> share(ExportedNote file, {Rect? origin}) async {
    final r = await super.share(file, origin: origin);
    await gate.future;
    return r;
  }
}

late FakeAppLockService svc;
late FakeNoteFileSink sink;
late ProviderContainer container;

Future<void> pumpWith(WidgetTester tester, Widget home, {bool release = false, Map<String, Object> prefs = const {}, double scale = 1, Object? docError, FakeNoteFileSink? useSink}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  SharedPreferences.setMockInitialValues(prefs);
  final sp = await SharedPreferences.getInstance();
  svc = FakeAppLockService();
  sink = useSink ?? FakeNoteFileSink();
  container = ProviderContainer(overrides: [
    sharedPreferencesProvider.overrideWithValue(sp),
    notesRepositoryProvider.overrideWithValue(_Notes()),
    releaseModeProvider.overrideWithValue(release),
    appLockServiceProvider.overrideWithValue(release ? null : svc),
    noteFileSinkProvider.overrideWithValue(release ? null : sink),
    clockProvider.overrideWithValue(() => DateTime.utc(2026, 12, 4, 9)),
    noteViewDocProvider('n1').overrideWith((ref) async {
      if (docError != null) throw docError;
      return doc;
    }),
  ]);
  addTearDown(container.dispose);
  final router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
    GoRoute(path: '/page', builder: (_, _) => home),
    GoRoute(path: '/notes', builder: (_, _) => const Scaffold(body: Text('LIST'))),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: container,
    child: MaterialApp.router(
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      routerConfig: router,
      builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    ),
  ));
  router.push('/page');
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> tapKey(WidgetTester tester, String k) async {
  final f = find.byKey(Key(k));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await tester.pump(const Duration(milliseconds: 300));
  await tester.pump(const Duration(milliseconds: 300));
}

Future<void> unmount(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 5));
}

void main() {
  setUpAll(loadTestFonts);

  group('SCR-NOTE-EXPORT', () {
    testWidgets('mặc định: chọn Markdown, PDF bị khóa kèm giải thích, nhắc dùng được khi ngoại tuyến', (tester) async {
      await pumpWith(tester, const NoteExportPage(noteId: 'n1'));
      expect(find.text('Họp kế hoạch quý 4'), findsOneWidget);
      expect(find.byKey(const Key('ex-pdf-note')), findsOneWidget);
      await tapKey(tester, 'ex-fmt-pdf');
      expect(find.byKey(const Key('ex-ok')), findsNothing);
      expect(find.text('Tạo ngay trên máy, dùng được khi ngoại tuyến.'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('Tạo tệp Markdown: hiện tên tệp, dung lượng, xem trước; Chia sẻ đưa đúng tệp tới nơi chia sẻ; đọc lại được bằng bộ đọc Markdown', (tester) async {
      await pumpWith(tester, const NoteExportPage(noteId: 'n1'));
      await tapKey(tester, 'ex-create');
      expect(find.byKey(const Key('ex-ok')), findsOneWidget);
      expect(find.textContaining('hop-ke-hoach-quy-4.md'), findsOneWidget);
      expect(find.byKey(const Key('ex-preview')), findsOneWidget);
      await tapKey(tester, 'ex-share');
      expect(sink.shared, hasLength(1));
      final back = markdownToNote(utf8.decode(sink.shared.single.bytes));
      expect([for (final b in back.doc.blocks) (b.kind, b.text, b.done)], [for (final b in doc.blocks) (b.kind, b.text, b.done)]);
      expect(find.text('Đã chuyển tệp tới hộp thoại chia sẻ'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('chọn Văn bản: tệp .txt; Xuất lại với tùy chọn khác quay về màn chọn', (tester) async {
      await pumpWith(tester, const NoteExportPage(noteId: 'n1'));
      await tapKey(tester, 'ex-fmt-text');
      await tapKey(tester, 'ex-create');
      expect(find.textContaining('hop-ke-hoach-quy-4.txt'), findsOneWidget);
      await tapKey(tester, 'ex-again');
      expect(find.byKey(const Key('ex-create')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('bấm Chia sẻ hai lần khi bảng chia sẻ đang mở: chỉ mở một bảng (Q392)', (tester) async {
      final held = _HeldSink();
      await pumpWith(tester, const NoteExportPage(noteId: 'n1'), useSink: held);
      await tapKey(tester, 'ex-create');
      await tapKey(tester, 'ex-share');
      await tapKey(tester, 'ex-share');
      expect(held.shared, hasLength(1));
      held.gate.complete();
      await tester.pump(const Duration(milliseconds: 100));
      await tapKey(tester, 'ex-share');
      expect(held.shared, hasLength(2));
      await unmount(tester);
    });

    testWidgets('chia sẻ thất bại: báo lỗi; bản release chưa có nơi chia sẻ: báo chưa khả dụng, không có nút Chia sẻ', (tester) async {
      await pumpWith(tester, const NoteExportPage(noteId: 'n1'));
      sink.succeed = false;
      await tapKey(tester, 'ex-create');
      await tapKey(tester, 'ex-share');
      expect(find.text('Chưa chia sẻ được tệp.'), findsOneWidget);
      await unmount(tester);
      await pumpWith(tester, const NoteExportPage(noteId: 'n1'), release: true);
      await tapKey(tester, 'ex-create');
      expect(find.byKey(const Key('ex-share-unavailable')), findsOneWidget);
      expect(find.byKey(const Key('ex-share')), findsNothing);
      await unmount(tester);
    });

    testWidgets('lỗi tải ghi chú: báo lỗi và có nút Thử lại; chữ lớn 200% không tràn', (tester) async {
      await pumpWith(tester, const NoteExportPage(noteId: 'n1'), docError: Exception('x'));
      expect(find.text('Không mở được ghi chú'), findsOneWidget);
      await unmount(tester);
      await pumpWith(tester, const NoteExportPage(noteId: 'n1'), scale: 2);
      await tapKey(tester, 'ex-create');
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  });

  group('SCR-NOTE-LOCK (cài đặt)', () {
    testWidgets('bật khóa lưu bền; hiện ẩn xem trước và khóa lại sau; chọn 5 phút được lưu', (tester) async {
      await pumpWith(tester, const NoteLockPage(noteId: 'n1'));
      expect(find.byKey(const Key('nl-hide')), findsNothing);
      await tapKey(tester, 'nl-switch');
      expect(container.read(noteLockSettingsProvider)['n1']!.enabled, isTrue);
      expect(find.byKey(const Key('nl-hide')), findsOneWidget);
      await tapKey(tester, 'nl-relock-fiveMinutes');
      expect(container.read(noteLockSettingsProvider)['n1']!.relock, NoteRelock.fiveMinutes);
      await tapKey(tester, 'nl-hide');
      expect(container.read(noteLockSettingsProvider)['n1']!.hidePreview, isFalse);
      await unmount(tester);
    });

    testWidgets('Q162: ghi chú khóa hiện nhãn "Chỉ ở máy này" (không đồng bộ); chưa khóa thì không có nhãn', (tester) async {
      await pumpWith(tester, const NoteLockPage(noteId: 'n1'));
      expect(find.byKey(const Key('nl-local-only')), findsNothing);
      await tapKey(tester, 'nl-switch');
      expect(find.byKey(const Key('nl-local-only')), findsOneWidget);
      expect(find.textContaining('Chỉ ở máy này'), findsOneWidget);
      expect(find.textContaining('không được đồng bộ lên tài khoản'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('bật khóa khi đang xem ghi chú: không bị khóa văng ngay (đã coi là mở)', (tester) async {
      await pumpWith(tester, const NoteLockPage(noteId: 'n1'));
      await tapKey(tester, 'nl-switch');
      expect(container.read(noteIsLockedProvider('n1')), isFalse);
      await unmount(tester);
    });

    testWidgets('tắt khóa phải xác nhận: Giữ khóa thì còn, Tắt khóa thì bỏ', (tester) async {
      await pumpWith(tester, const NoteLockPage(noteId: 'n1'), prefs: {'pref.noteLocks': jsonEncode({'n1': const NoteLockSettings(enabled: true).toJson()})});
      await tapKey(tester, 'nl-switch');
      expect(find.text('Tắt khóa ghi chú này?'), findsOneWidget);
      await tapKey(tester, 'nl-off-keep');
      expect(container.read(noteLockSettingsProvider)['n1']!.enabled, isTrue);
      await tapKey(tester, 'nl-switch');
      await tapKey(tester, 'nl-off-confirm');
      expect(container.read(noteLockSettingsProvider), isEmpty);
      await unmount(tester);
    });

    testWidgets('bản release chưa có xác thực: báo chưa khả dụng và không bật được', (tester) async {
      await pumpWith(tester, const NoteLockPage(noteId: 'n1'), release: true);
      expect(find.byKey(const Key('nl-unavailable')), findsOneWidget);
      await tester.tap(find.byKey(const Key('nl-switch')));
      await tester.pump();
      expect(container.read(noteLockSettingsProvider), isEmpty);
      await unmount(tester);
    });

    testWidgets('chữ lớn 200% không tràn', (tester) async {
      await pumpWith(tester, const NoteLockPage(noteId: 'n1'), scale: 2, prefs: {'pref.noteLocks': jsonEncode({'n1': const NoteLockSettings(enabled: true).toJson()})});
      expect(tester.takeException(), isNull);
      await unmount(tester);
    });
  });

  group('màn hình khóa (NoteLockGate)', () {
    final lockedPrefs = {'pref.noteLocks': jsonEncode({'n1': const NoteLockSettings(enabled: true).toJson()})};
    const secret = Text('NỘI DUNG BÍ MẬT');

    testWidgets('chưa mở khóa: CHỈ hiện màn hình khóa, nội dung không được dựng (cả với trình đọc màn hình)', (tester) async {
      final h = tester.ensureSemantics();
      await pumpWith(tester, const NoteLockGate(noteId: 'n1', child: secret), prefs: lockedPrefs);
      expect(find.byKey(const Key('note-lock-cover')), findsOneWidget);
      expect(find.text('NỘI DUNG BÍ MẬT'), findsNothing);
      expect(find.bySemanticsLabel('NỘI DUNG BÍ MẬT'), findsNothing);
      expect(find.text('Ghi chú đã khóa'), findsOneWidget);
      h.dispose();
      await unmount(tester);
    });

    testWidgets('mở khóa thành công thì hiện nội dung; thất bại thì báo và vẫn khóa; sai 3 lần thì chờ 30 giây', (tester) async {
      await pumpWith(tester, const NoteLockGate(noteId: 'n1', child: secret), prefs: lockedPrefs);
      svc.results = [AuthOutcome.failed];
      await tapKey(tester, 'note-lock-unlock');
      expect(find.byKey(const Key('note-lock-error')), findsOneWidget);
      expect(find.text('NỘI DUNG BÍ MẬT'), findsNothing);
      svc.results = [AuthOutcome.failed, AuthOutcome.failed];
      await tapKey(tester, 'note-lock-unlock');
      await tapKey(tester, 'note-lock-unlock');
      await tapKey(tester, 'note-lock-unlock');
      expect(find.text('Sai quá 3 lần. Thử lại sau 30 giây.'), findsOneWidget);
      expect(find.text('NỘI DUNG BÍ MẬT'), findsNothing);
      await unmount(tester);
    });

    testWidgets('mở khóa xong hiện nội dung; app vào nền che nội dung ngay (đa nhiệm không lộ), quay lại thì hiện lại', (tester) async {
      await pumpWith(tester, const NoteLockGate(noteId: 'n1', child: secret), prefs: lockedPrefs);
      await tapKey(tester, 'note-lock-unlock');
      expect(find.text('NỘI DUNG BÍ MẬT'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
      await tester.pump();
      expect(find.byKey(const Key('note-lock-cover')), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.byKey(const Key('note-lock-cover')), findsNothing);
      expect(find.text('NỘI DUNG BÍ MẬT'), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('đặt "Ngay": vào nền rồi quay lại là khóa lại; mở lại ghi chú cũng phải xác thực lại', (tester) async {
      final prefs = {'pref.noteLocks': jsonEncode({'n1': const NoteLockSettings(enabled: true, relock: NoteRelock.immediately).toJson()})};
      await pumpWith(tester, const NoteLockGate(noteId: 'n1', child: secret), prefs: prefs);
      await tapKey(tester, 'note-lock-unlock');
      expect(find.text('NỘI DUNG BÍ MẬT'), findsOneWidget);
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
      await tester.pump();
      tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
      await tester.pump();
      expect(find.text('NỘI DUNG BÍ MẬT'), findsNothing);
      expect(find.byKey(const Key('note-lock-unlock')), findsOneWidget);
      await unmount(tester);
    });

    testWidgets('ghi chú không bật khóa: không chặn, không che', (tester) async {
      await pumpWith(tester, const NoteLockGate(noteId: 'n1', child: secret));
      expect(find.text('NỘI DUNG BÍ MẬT'), findsOneWidget);
      expect(find.byKey(const Key('note-lock-cover')), findsNothing);
      await unmount(tester);
    });
  });

  group('danh sách', () {
    testWidgets('ghi chú khóa ẩn xem trước, hiện "Ghi chú đã khóa" và đọc là đã khóa; ghi chú thường giữ xem trước', (tester) async {
      final h = tester.ensureSemantics();
      await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
          theme: buildTheme(Brightness.light),
          home: Scaffold(body: Column(children: [NoteRow(note: item('n1').copyWith(locked: true, preview: '')), NoteRow(note: item('n2'))])),
        ),
      ));
      expect(find.byKey(const Key('note-locked-n1')), findsOneWidget);
      expect(find.text('Ghi chú đã khóa'), findsOneWidget);
      expect(find.text('nội dung bí mật'), findsOneWidget, reason: 'ghi chú thường vẫn hiện xem trước');
      expect(find.bySemanticsLabel(RegExp('đã khóa')), findsWidgets);
      expect(find.byKey(const Key('note-locked-n2')), findsNothing);
      h.dispose();
    });
  });
}
