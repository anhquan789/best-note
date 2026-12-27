import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/tokens.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

/// Ghim đồng hồ để kết quả không đổi theo ngày chạy (tuần hiển thị, cột của sự kiện).
final _fixedNow = DateTime(2026, 10, 26, 12);

class _Session extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

/// Một nút chạm được trong cây Semantics, theo thứ tự đọc.
class Target {
  Target(this.label, this.rect);
  final String label;
  final Rect rect;
  @override
  String toString() => '"$label" ${rect.width.round()}x${rect.height.round()} @(${rect.left.round()},${rect.top.round()})';
}

/// Mọi nút chạm được (có hành động chạm, không ẩn) theo THỨ TỰ ĐỌC (thứ tự duyệt của cây Semantics), kích thước theo toạ độ màn hình.
List<Target> readingOrderTargets(WidgetTester tester) {
  final out = <Target>[];
  Rect global(SemanticsNode n) {
    var r = n.rect;
    SemanticsNode? p = n;
    final chain = <SemanticsNode>[];
    while (p != null) {
      chain.add(p);
      p = p.parent;
    }
    var m = Matrix4.identity();
    for (final c in chain.reversed) {
      if (c.transform != null) m = m.multiplied(c.transform!);
    }
    r = MatrixUtils.transformRect(m, n.rect);
    return r;
  }

  void walk(SemanticsNode n) {
    final data = n.getSemanticsData();
    // Nút con đã gộp vào cha (MergeSemantics, vd công tắc trong SmSwitchRow) không phải nút riêng với trình đọc màn hình.
    if (!n.isMergedIntoParent && data.hasAction(SemanticsAction.tap) && !data.flagsCollection.isHidden && !data.flagsCollection.isTextField) {
      final label = [data.label, data.value, data.tooltip].map((s) => s.trim()).firstWhere((s) => s.isNotEmpty, orElse: () => '');
      out.add(Target(label.replaceAll('\n', ' '), global(n)));
    }
    for (final c in n.debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)) {
      walk(c);
    }
  }

  // ignore: deprecated_member_use
  walk(tester.binding.pipelineOwner.semanticsOwner!.rootSemanticsNode!);
  return out;
}

/// Dải ở đáy bị thanh điều hướng che: mục danh sách nằm dở dưới đó chưa phải vùng chạm đầy đủ (người dùng cuộn lên mới chạm).
const _navZone = 100.0;

final _timeBlock = RegExp(r'\d{2}:\d{2} – \d{2}:\d{2}');

/// Vùng chạm nhỏ hơn [AppTokens.touchMin] (44) ở một chiều. Bỏ qua: phần bị cắt ở mép màn hình (cuộn dở, nút vuốt ẩn) và khối giờ của sự kiện
/// (cao theo thời lượng nên có thể rất ngắn; vẫn mở được từ danh sách và chi tiết).
List<Target> tooSmall(List<Target> ts, {Size screen = const Size(402, 874)}) {
  bool clipped(Rect r) => r.top < 0.5 || r.left < -0.5 || r.bottom > screen.height - 0.5 || (r.bottom > screen.height - _navZone && r.height < AppTokens.touchMin) || r.right > screen.width + 0.5 || r.width < 8 || r.height < 8;
  return [
    for (final t in ts)
      if (!clipped(t.rect) && !_timeBlock.hasMatch(t.label) && (t.rect.width < AppTokens.touchMin - 0.5 || t.rect.height < AppTokens.touchMin - 0.5)) t,
  ];
}

/// Nút nằm cao hơn nút đứng trước nó trong thứ tự đọc quá [tolerance] px (đọc nhảy ngược lên): dấu hiệu thứ tự đọc sai.
///
/// [byColumn] cho lưới đọc theo CỘT (lưới tuần: hết cột ngày này sang cột kế): chỉ so các nút liên tiếp nằm cùng một cột (cách nhau < 20px theo chiều ngang);
/// nhảy ngược theo chiều dọc giữa hai cột là đúng thiết kế.
List<String> readingJumps(List<Target> ts, {double tolerance = 40, bool byColumn = false}) {
  final out = <String>[];
  for (var i = 1; i < ts.length; i++) {
    if (byColumn && (ts[i].rect.left - ts[i - 1].rect.left).abs() >= 20) continue;
    if (ts[i].rect.top < ts[i - 1].rect.top - tolerance && ts[i].rect.top < ts[i - 1].rect.bottom - tolerance) out.add('${ts[i - 1]} → ${ts[i]}');
  }
  return out;
}

Future<void> settle(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

Future<List<Target>> open(WidgetTester tester, String route) async {
  final handle = tester.ensureSemantics();
  final prev = FlutterError.onError;
  FlutterError.onError = (d) {
    if (!d.exceptionAsString().contains('overflowed')) prev?.call(d);
  };
  addTearDown(() => FlutterError.onError = prev);
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(ProviderScope(overrides: [sessionProvider.overrideWith(_Session.new), currentRoleProvider.overrideWith(_Owner.new), clockProvider.overrideWithValue(() => _fixedNow)], child: const BestNoteApp()));
  await settle(tester);
  ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider).go(route);
  await settle(tester);
  final ts = readingOrderTargets(tester);
  handle.dispose();
  return ts;
}

/// WP-19 lát 2: các màn chính (Ghi chú, Lịch, Soạn thảo, Cài đặt) — vùng chạm ≥ touchMin và thứ tự đọc hợp lý.
void main() {
  setUpAll(loadTestFonts);

  const screens = {
    'Ghi chú': ['/notes', '/notes/search', '/notes/trash', '/notes/folders', '/notes/tags'],
    'Lịch': ['/calendar', '/calendar/list', '/calendar/week', '/calendar/day', '/calendar/event/e2'],
    'Soạn thảo': ['/notes/editor', '/notes/new'],
    'Cài đặt': ['/settings', '/settings/appearance', '/settings/language', '/settings/text', '/settings/help', '/settings/about', '/settings/notes', '/settings/gestures'],
  };

  for (final g in screens.entries) {
    for (final route in g.value) {
      testWidgets('${g.key}: $route — vùng chạm ≥ 44 và thứ tự đọc từ trên xuống', (tester) async {
        final ts = await open(tester, route);
        expect(ts, isNotEmpty, reason: 'không đọc được nút nào ở $route');
        expect(tooSmall(ts), isEmpty, reason: 'vùng chạm nhỏ hơn ${AppTokens.touchMin} ở $route');
        // Lưới tuần đọc theo từng cột ngày nên chỉ so trong cùng cột.
        // Chú thích nổi trên nút "+" đè lên danh sách nên được đọc sau nội dung dù nằm cao hơn dòng cuối: không tính vào thứ tự đọc.
        // Nó vẫn được kiểm vùng chạm ở trên. Trước Q304 nút đóng không có thao tác bấm nên bài này không thấy nó.
        final inFlow = [for (final t in ts) if (t.label != 'Đóng gợi ý') t];
        expect(readingJumps(inFlow, byColumn: route == '/calendar/week'), isEmpty, reason: 'thứ tự đọc nhảy ngược ở $route');
      });
    }
  }
}
