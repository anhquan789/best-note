import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class _Session extends SessionNotifier {
  _Session(this.initial);
  final SessionState initial;
  @override
  SessionState build() => initial;
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Các nút/vùng chạm KHÔNG có tên cho trình đọc màn hình: node có hành động chạm nhưng không có nhãn, giá trị hay gợi ý nào (kể cả từ con gộp vào).
List<String> unnamedTargets(WidgetTester tester) {
  final out = <String>[];
  void walk(SemanticsNode n) {
    final data = n.getSemanticsData();
    final tappable = data.hasAction(SemanticsAction.tap) && !data.flagsCollection.isHidden;
    final named = data.label.trim().isNotEmpty || data.value.trim().isNotEmpty || data.tooltip.trim().isNotEmpty || data.hint.trim().isNotEmpty;
    if (tappable && !named && !data.flagsCollection.isTextField) {
      out.add('${n.rect.size.width.round()}x${n.rect.size.height.round()} @(${n.rect.left.round()},${n.rect.top.round()})');
    }
    n.visitChildren((c) {
      walk(c);
      return true;
    });
  }

  // ignore: deprecated_member_use
  walk(tester.binding.pipelineOwner.semanticsOwner!.rootSemanticsNode!);
  return out;
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

void main() {
  setUpAll(loadTestFonts);

  // Màn có thể mở mà không cần dữ liệu đặc biệt; mỗi màn phải không có vùng chạm vô danh.
  const routes = [
    '/notes',
    '/notes/new',
    '/notes/templates',
    '/notes/tags',
    '/notes/folders',
    '/notes/trash',
    '/notes/sync',
    '/notes/search',
    '/calendar',
    '/calendar/list',
    '/calendar/week',
    '/calendar/day',
    '/settings',
    '/settings/profile',
    '/settings/appearance',
    '/settings/language',
    '/notes/editor',
    '/notes/sync/pending',
    '/calendar/date/2026-10-26',
    '/calendar/event/e2',
    '/calendar/event/e2/edit',
  ];

  // Màn giới thiệu/đăng nhập: mỗi bước cần một trạng thái phiên khác nhau.
  const onboarding = {
    '/welcome': SessionState(),
    '/login': SessionState(),
    '/legal': SessionState(),
    '/consent': SessionState(signedIn: true),
    '/intro': SessionState(signedIn: true, consented: true),
    '/choose': SessionState(signedIn: true, consented: true),
  };

  Future<void> check(WidgetTester tester, String route, SessionState session) async {
    final handle = tester.ensureSemantics();
    final prev = FlutterError.onError;
    FlutterError.onError = (d) {
      if (!d.exceptionAsString().contains('overflowed')) prev?.call(d);
    };
    addTearDown(() => FlutterError.onError = prev);
    await tester.binding.setSurfaceSize(const Size(402, 874));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(ProviderScope(
      overrides: [sessionProvider.overrideWith(() => _Session(session)), currentRoleProvider.overrideWith(_Owner.new)],
      child: const BestNoteApp(),
    ));
    await settle(tester);
    final container = ProviderScope.containerOf(tester.element(find.byType(BestNoteApp)));
    container.read(routerProvider).go(route);
    await settle(tester);
    final unnamed = unnamedTargets(tester);
    handle.dispose(); // phải giải phóng trước khi test kết thúc
    expect(unnamed, isEmpty, reason: 'vùng chạm vô danh ở $route (kích thước @vị trí)');
  }

  for (final route in routes) {
    testWidgets('mọi vùng chạm ở $route đều có tên cho trình đọc màn hình', (tester) => check(tester, route, const SessionState(signedIn: true, consented: true, workspaceChosen: true)));
  }
  for (final e in onboarding.entries) {
    testWidgets('mọi vùng chạm ở ${e.key} (chưa vào app) đều có tên cho trình đọc màn hình', (tester) => check(tester, e.key, e.value));
  }
}
