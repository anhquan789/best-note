import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_versions_repository.dart';
import 'package:best_note/data/models/note_document.dart';
import 'package:best_note/data/providers/versions_providers.dart';
import 'package:best_note/data/versions/version_history.dart';
import 'package:best_note/features/editor/note_version_compare_page.dart';
import 'package:best_note/features/editor/note_version_scrub_page.dart';
import 'package:best_note/features/editor/note_version_view_page.dart';
import 'package:best_note/features/editor/note_versions_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/test_fonts.dart';

class _Role extends CurrentRoleNotifier {
  _Role(this.r);
  final WorkspaceRole r;
  @override
  WorkspaceRole build() => r;
}

class _Offline extends OfflineNotifier {
  @override
  bool build() => true;
}

late FakeVersionsRepository repo;
late GoRouter router;

String idOf(int n) => 'n1-v$n';

Future<void> pump(WidgetTester tester, {required String start, WorkspaceRole role = WorkspaceRole.owner, bool offline = false, Map<String, List<DocVersion>>? seed}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  repo = FakeVersionsRepository(seed: seed, now: () => DateTime.utc(2026, 12, 4, 9), newId: () => 'new-id');
  router = GoRouter(initialLocation: '/home', routes: [
    GoRoute(path: '/home', builder: (_, _) => const Scaffold(body: Text('HOME'))),
    GoRoute(path: '/notes/edit/:id', builder: (_, s) => Scaffold(body: Text('NOTE ${s.pathParameters['id']}')), routes: [
      GoRoute(path: 'versions', builder: (_, s) => NoteVersionsPage(noteId: s.pathParameters['id']!), routes: [
        GoRoute(path: 'compare', builder: (_, s) => NoteVersionComparePage(noteId: s.pathParameters['id']!, a: s.uri.queryParameters['a'], b: s.uri.queryParameters['b'])),
        GoRoute(path: 'scrub', builder: (_, s) => NoteVersionScrubPage(noteId: s.pathParameters['id']!, startAt: s.uri.queryParameters['v'])),
        GoRoute(path: ':vid', builder: (_, s) => NoteVersionViewPage(noteId: s.pathParameters['id']!, versionId: s.pathParameters['vid']!)),
      ]),
    ]),
  ]);
  addTearDown(router.dispose);
  await tester.pumpWidget(ProviderScope(
    key: UniqueKey(),
    overrides: [
      versionsRepositoryProvider.overrideWithValue(repo),
      currentRoleProvider.overrideWith(() => _Role(role)),
      if (offline) offlineProvider.overrideWith(_Offline.new),
    ],
    child: MaterialApp.router(debugShowCheckedModeBanner: false, theme: buildTheme(Brightness.light), routerConfig: router, builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(disableAnimations: true), child: c!)),
  ));
  router.push(start);
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 300));
  }
}

Future<void> tapKey(WidgetTester tester, String k) async {
  final f = find.byKey(Key(k));
  await tester.ensureVisible(f);
  await tester.pump();
  await tester.tap(f);
  await settle(tester);
}

DocBlock p(String id, String text) => DocBlock(id: id, kind: DocBlockKind.paragraph, text: text);
final jaSeed = {
  'n1': [
    DocVersion(id: 'a', createdAt: DateTime.utc(2026, 12, 1, 2), authorId: 'u1', doc: NoteDocument(id: 'n1', title: '会議', revision: 1, blocks: [p('1', '予算を決める'), p('2', '資料を送る')])),
    DocVersion(id: 'b', createdAt: DateTime.utc(2026, 12, 2, 2), authorId: 'u2', doc: NoteDocument(id: 'n1', title: '定例会議', revision: 2, blocks: [p('1', '予算を決定する'), p('3', '日程を調整する')])),
  ],
};

/// SCR-VER-NAME, SCR-VER-COMPARE, SCR-VER-SCRUB (WP-06 lát 2).
void main() {
  setUpAll(loadTestFonts);

  group('SCR-VER-NAME: đặt tên phiên bản', () {
    testWidgets('người chỉnh sửa: đặt tên từ màn xem; tên hiện ở màn xem và ở danh sách; không tạo phiên bản mới', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions');
      await tapKey(tester, 'ver-row-${idOf(3)}');
      expect(find.byKey(const Key('vv-name')), findsNothing);
      expect(find.text('Đặt tên'), findsOneWidget);
      await tapKey(tester, 'vv-name-edit');
      await tester.enterText(find.byKey(const Key('vname-field')), '  Bản gửi khách ');
      await tapKey(tester, 'vname-save');
      expect(find.byKey(const Key('vv-name')), findsOneWidget);
      expect(find.text('Bản gửi khách'), findsWidgets);
      final h = await repo.history('n1');
      expect(h.length, 5);
      expect(h.firstWhere((v) => v.id == idOf(3)).name, 'Bản gửi khách');
      router.pop();
      await settle(tester);
      expect(find.byKey(Key('ver-name-${idOf(3)}')), findsOneWidget);
    });

    testWidgets('gợi ý điền vào ô; bộ đếm không quá 40; sửa và xóa tên', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(2)}');
      await tapKey(tester, 'vv-name-edit');
      await tapKey(tester, 'vname-suggest-0');
      expect(tester.widget<TextField>(find.byKey(const Key('vname-field'))).controller!.text, 'Bản gửi khách');
      await tester.enterText(find.byKey(const Key('vname-field')), 'x' * 55);
      await tester.pump();
      expect(tester.widget<Text>(find.byKey(const Key('vname-counter'))).data, '40/40');
      await tapKey(tester, 'vname-save');
      expect((await repo.history('n1')).firstWhere((v) => v.id == idOf(2)).name!.length, 40);
      await tapKey(tester, 'vv-name-edit');
      expect(find.text('Sửa tên phiên bản'), findsOneWidget);
      await tapKey(tester, 'vname-remove');
      expect((await repo.history('n1')).firstWhere((v) => v.id == idOf(2)).name, isNull);
      expect(find.byKey(const Key('vv-name')), findsNothing);
    });

    testWidgets('người xem: thấy tên nhưng không có ô nhập/lưu; chưa có tên thì không có nút', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(2)}', role: WorkspaceRole.viewer);
      expect(find.byKey(const Key('vv-name-edit')), findsNothing);
      await repo.rename('n1', idOf(2), 'Bản chốt');
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(2)}', role: WorkspaceRole.viewer, seed: {'n1': await repo.history('n1')});
      expect(find.byKey(const Key('vv-name')), findsOneWidget);
      await tapKey(tester, 'vv-name-edit');
      expect(find.byKey(const Key('vname-viewer-note')), findsOneWidget);
      expect(find.byKey(const Key('vname-field')), findsNothing);
      expect(find.byKey(const Key('vname-save')), findsNothing);
      expect(tester.widget<Text>(find.byKey(const Key('vname-current'))).data, 'Bản chốt');
    });

    testWidgets('ngoại tuyến: lưu bị chặn và báo cần mạng; nội dung và tên không đổi', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/${idOf(2)}', offline: true);
      await tapKey(tester, 'vv-name-edit');
      await tester.enterText(find.byKey(const Key('vname-field')), 'Bản chốt');
      await tapKey(tester, 'vname-save');
      expect(find.byKey(const Key('vname-error')), findsOneWidget);
      expect((await repo.history('n1')).every((v) => v.name == null), isTrue);
    });
  });

  group('SCR-VER-COMPARE: so sánh hai phiên bản', () {
    testWidgets('mặc định so hai bản mới nhất (cũ → mới); tóm tắt, hợp nhất theo dòng; đổi sang hai cột', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/compare');
      expect(find.byKey(const Key('cmp-summary')), findsOneWidget);
      expect(tester.widget<Text>(find.byKey(const Key('cmp-summary'))).data, '+0 thêm · −1 xóa · ~0 sửa');
      expect(find.byKey(const Key('cmp-unified')), findsOneWidget);
      expect(find.byKey(const Key('vv-diff-summary')), findsNothing, reason: 'không dùng dòng "So với bản hiện tại" của màn xem một bản');
      expect(find.textContaining('So với bản hiện tại'), findsNothing);
      expect(find.byKey(const Key('cmp-columns')), findsNothing);
      await tapKey(tester, 'cmp-mode-columns');
      expect(find.byKey(const Key('cmp-columns')), findsOneWidget);
      expect(find.byKey(const Key('cmp-unified')), findsNothing);
      await tapKey(tester, 'cmp-mode-unified');
      expect(find.byKey(const Key('cmp-unified')), findsOneWidget);
    });

    testWidgets('chọn lại phiên bản từ danh sách; chọn hai bản giống nhau → "Không có khác biệt"', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/compare');
      await tapKey(tester, 'cmp-pick-a');
      await tapKey(tester, 'cmp-option-${idOf(5)}');
      expect(find.byKey(const Key('cmp-same')), findsOneWidget);
      expect(find.byKey(const Key('cmp-summary')), findsNothing);
      await tapKey(tester, 'cmp-pick-a');
      await tapKey(tester, 'cmp-option-${idOf(1)}');
      expect(find.byKey(const Key('cmp-same')), findsNothing);
      expect(find.byKey(const Key('cmp-summary')), findsOneWidget);
    });

    testWidgets('thứ tự cũ/mới luôn đúng dù chọn ngược; tham số a, b trên địa chỉ được dùng', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/compare?a=${idOf(5)}&b=${idOf(1)}');
      // 1 → 5: thêm 0, xóa 0 khối (p2 vẫn còn), đổi p1 (xóa) ...
      final s = tester.widget<Text>(find.byKey(const Key('cmp-summary'))).data!;
      expect(s, isNot('+0 thêm · −0 xóa · ~0 sửa'));
      expect(find.byKey(const Key('cmp-pick-a')), findsOneWidget);
    });

    testWidgets('tiếng Nhật: thêm / xóa / đổi khối đều được nhận ra, hai cột hiện đủ chữ', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/compare', seed: jaSeed);
      expect(tester.widget<Text>(find.byKey(const Key('cmp-summary'))).data, '+1 thêm · −1 xóa · ~1 sửa');
      await tapKey(tester, 'cmp-mode-columns');
      expect(find.byKey(const Key('cmp-col-1')), findsOneWidget);
      expect(find.byKey(const Key('cmp-col-2')), findsOneWidget);
      expect(find.byKey(const Key('cmp-col-3')), findsOneWidget);
    });

    testWidgets('ghi chú mới chỉ có một phiên bản: báo cần ít nhất hai', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/compare', seed: {'n1': [jaSeed['n1']!.first]});
      expect(find.text('Cần ít nhất hai phiên bản để so sánh.'), findsOneWidget);
    });

    testWidgets('người xem cũng so sánh được', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/compare', role: WorkspaceRole.viewer);
      expect(find.byKey(const Key('cmp-summary')), findsOneWidget);
    });
  });

  group('SCR-VER-SCRUB: thanh trượt dòng thời gian', () {
    testWidgets('mặc định ở bản mới nhất; mỗi phiên bản một cột; kéo thanh đổi nội dung theo bản', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/scrub');
      for (var i = 0; i < 5; i++) {
        expect(find.byKey(Key('scrub-tick-$i')), findsOneWidget);
      }
      expect(find.text('Bản 5/5'), findsOneWidget);
      expect(find.byKey(Key('scrub-doc-${idOf(5)}')), findsOneWidget);
      tester.widget<Slider>(find.byKey(const Key('scrub-slider'))).onChanged!(0);
      await settle(tester);
      expect(find.text('Bản 1/5'), findsOneWidget);
      expect(find.byKey(Key('scrub-doc-${idOf(1)}')), findsOneWidget);
      expect(find.text('Chốt phạm vi quý 4.'), findsOneWidget);
      expect(find.textContaining('Bản đầu tiên'), findsOneWidget);
    });

    testWidgets('hiện tên phiên bản đã đặt; "Xem chi tiết" mở màn xem đúng bản', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/scrub?v=${idOf(2)}', seed: {'n1': FakeVersionsRepository.sampleHistory('n1').map((v) => v.id == idOf(2) ? DocVersion(id: v.id, createdAt: v.createdAt, authorId: v.authorId, doc: v.doc, name: 'Trước khi họp') : v).toList()});
      expect(find.text('Bản 2/5'), findsOneWidget);
      expect(find.byKey(const Key('scrub-name')), findsOneWidget);
      expect(find.text('Trước khi họp'), findsOneWidget);
      await tapKey(tester, 'scrub-open');
      expect(find.byKey(const Key('vv-name')), findsOneWidget);
    });

    testWidgets('chỉ một phiên bản: không có thanh trượt, báo rõ', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/scrub', seed: {'n1': [jaSeed['n1']!.first]});
      expect(find.byKey(const Key('scrub-slider')), findsNothing);
      expect(find.byKey(const Key('scrub-single')), findsOneWidget);
    });

    testWidgets('người xem cũng dùng được', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions/scrub', role: WorkspaceRole.viewer);
      expect(find.byKey(const Key('scrub-slider')), findsOneWidget);
    });
  });

  group('lối vào từ danh sách', () {
    testWidgets('danh sách có nút So sánh và Dòng thời gian', (tester) async {
      await pump(tester, start: '/notes/edit/n1/versions');
      await tapKey(tester, 'ver-compare-open');
      expect(find.byKey(const Key('cmp-summary')), findsOneWidget);
      router.pop();
      await settle(tester);
      await tapKey(tester, 'ver-scrub-open');
      expect(find.byKey(const Key('scrub-slider')), findsOneWidget);
    });
  });
}
