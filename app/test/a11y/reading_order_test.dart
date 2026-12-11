import 'package:best_note/bootstrap.dart';
import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/router/app_router.dart';
import 'package:best_note/core/router/guards.dart';
import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/state/prefs.dart';
import 'package:best_note/core/theme/tokens.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/test_fonts.dart';

/// Q75: THỨ TỰ ĐỌC của trình đọc màn hình ở 8 màn chính (cùng danh sách golden Q70), ở vi và ja:
/// thanh trên (Quay lại/tiêu đề) đứng trước nội dung; nút hành động chính đứng sau nội dung nó tác động; không có hai nút liền kề trùng nhãn;
/// không có nút chạm được thiếu nhãn; nhãn không tự lặp ("A A"); vùng chạm >= 44.
class _Sess extends SessionNotifier {
  @override
  SessionState build() => const SessionState(signedIn: true, consented: true, workspaceChosen: true);
}

class _Owner extends CurrentRoleNotifier {
  @override
  WorkspaceRole build() => WorkspaceRole.owner;
}

class N {
  N(this.index, this.label, this.rect, {required this.tap, required this.textField, required this.header});
  final int index;
  final String label;
  final Rect rect;
  final bool tap, textField, header;
  @override
  String toString() => '#$index "${label.length > 40 ? '${label.substring(0, 40)}…' : label}" @(${rect.left.round()},${rect.top.round()} ${rect.width.round()}x${rect.height.round()})';
}

List<N> readingOrder(WidgetTester tester) {
  final out = <N>[];
  void walk(SemanticsNode n) {
    final d = n.getSemanticsData();
    final chain = <SemanticsNode>[];
    SemanticsNode? p = n;
    while (p != null) {
      chain.add(p);
      p = p.parent;
    }
    var m = Matrix4.identity();
    for (final c in chain.reversed) {
      if (c.transform != null) m = m.multiplied(c.transform!);
    }
    final label = [d.label, d.value, d.tooltip].map((s) => s.trim()).firstWhere((s) => s.isNotEmpty, orElse: () => '').replaceAll('\n', ' ');
    final tap = d.hasAction(SemanticsAction.tap);
    if (!d.flagsCollection.isHidden && (tap || label.isNotEmpty)) {
      out.add(N(out.length, label, MatrixUtils.transformRect(m, n.rect), tap: tap, textField: d.flagsCollection.isTextField, header: d.flagsCollection.isHeader));
    }
    for (final c in n.debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)) {
      walk(c);
    }
  }

  // ignore: deprecated_member_use
  walk(tester.binding.pipelineOwner.semanticsOwner!.rootSemanticsNode!);
  return out;
}

const _screens = {
  'Ghi chú': '/notes',
  'Soạn ghi chú': '/notes/edit/n2',
  'Lịch ngày': '/calendar/day',
  'Chi tiết sự kiện': '/calendar/event/e1',
  'Tìm kiếm': '/notes/search',
  'Cài đặt': '/settings',
  'Gói và giới hạn': '/settings/plan',
  'Thông báo': '/notifications',
};

/// Nút hành động chính của màn (nếu có), theo ngôn ngữ.
String? _primary(String screen, AppLocalizations l) => switch (screen) {
      'Ghi chú' => l.notesCreate,
      'Lịch ngày' => l.calCreateEvent,
      'Chi tiết sự kiện' => l.calEdit,
      _ => null,
    };

const _navTop = 806.0; // thanh điều hướng dưới nằm từ y ~812
const _tolerance = 0.5;

/// Mọi vi phạm của một màn; mỗi dòng nêu màn, ngôn ngữ và nút.
List<String> violations(String screen, String lang, List<N> ns) {
  final v = <String>[];
  String at(String rule, Object detail) => '[$lang] $screen: $rule: $detail';
  bool nav(N n) => n.rect.top >= _navTop;

  // 1. Thanh trên / tiêu đề đứng trước nội dung (vùng y >= 120).
  final firstTop = ns.indexWhere((n) => n.rect.bottom <= 120 && (n.tap || n.header || n.label.isNotEmpty));
  if (firstTop >= 0) {
    for (final n in ns.take(firstTop)) {
      if (n.rect.top >= 120 && !nav(n)) v.add(at('nội dung đứng trước thanh trên/tiêu đề', '${ns[firstTop]} đứng sau $n'));
    }
  }

  // 2. Nút hành động chính đứng sau nội dung nó tác động (nội dung bắt đầu cao hơn nút, trừ thanh điều hướng dưới).
  final pl = _primary(screen, lookupAppLocalizations(Locale(lang)));
  if (pl != null) {
    final p = ns.where((n) => n.tap && n.label.contains(pl)).toList();
    if (p.isEmpty) {
      v.add(at('không tìm thấy nút hành động chính', '"$pl"'));
    } else {
      final primary = p.first;
      for (final n in ns) {
        if (n.tap && n.index > primary.index && n.rect.top < primary.rect.top - _tolerance && !nav(n)) v.add(at('nút chính đứng trước nội dung nó tác động', '$primary đứng trước $n'));
      }
    }
  }

  // 3. Không có hai nút liền kề trùng nhãn.
  final taps = ns.where((n) => n.tap && n.label.isNotEmpty).toList();
  for (var i = 1; i < taps.length; i++) {
    if (taps[i].label == taps[i - 1].label) v.add(at('hai nút liền kề trùng nhãn', '${taps[i - 1]} và ${taps[i]}'));
  }

  // 4. Không có nút chạm được thiếu nhãn (ô nhập văn bản có nhãn riêng của trường nên bỏ qua).
  for (final n in ns) {
    if (n.tap && !n.textField && n.label.isEmpty) v.add(at('nút chạm được thiếu nhãn', n));
  }

  // 5. Nhãn không tự lặp ("Ngày Ngày": trình đọc sẽ đọc hai lần).
  for (final n in ns) {
    if (!n.tap) continue;
    final w = n.label.split(' ');
    if (w.length >= 2 && w.length.isEven && w.take(w.length ~/ 2).join(' ') == w.skip(w.length ~/ 2).join(' ')) v.add(at('nhãn tự lặp', n));
  }

  // 6. Vùng chạm >= 44 (bỏ phần bị cắt ở mép màn hình và dải sát thanh điều hướng dưới).
  for (final n in ns) {
    if (!n.tap || n.textField) continue;
    final r = n.rect;
    // Bị cắt ở mép màn hình (thanh công cụ cuộn ngang: nút cuối chỉ còn 1px trong khung nhìn) thì chưa phải vùng chạm đầy đủ.
    final clipped = r.top < 0.5 || r.left < -0.5 || r.right > 402.5 || r.bottom > 873.5 || (r.bottom > 774 && r.height < AppTokens.touchMin) || (r.right > 401.5 && r.width < AppTokens.touchMin);
    if (!clipped && (r.width < AppTokens.touchMin - 0.5 || r.height < AppTokens.touchMin - 0.5)) v.add(at('vùng chạm nhỏ hơn ${AppTokens.touchMin}', n));
  }
  return v;
}

void main() {
  setUpAll(loadTestFonts);

  test('bộ dò: bắt đúng từng loại vi phạm trên cây mẫu', () {
    final ok = [N(0, 'Quay lại', const Rect.fromLTWH(0, 4, 48, 48), tap: true, textField: false, header: false), N(1, 'Nội dung', const Rect.fromLTWH(0, 200, 300, 60), tap: true, textField: false, header: false)];
    expect(violations('Cài đặt', 'vi', ok), isEmpty);
    final bad = [
      N(0, 'Nội dung', const Rect.fromLTWH(0, 200, 300, 60), tap: true, textField: false, header: false),
      N(1, 'Quay lại', const Rect.fromLTWH(0, 4, 48, 48), tap: true, textField: false, header: false),
      N(2, 'Lưu', const Rect.fromLTWH(0, 300, 48, 48), tap: true, textField: false, header: false),
      N(3, 'Lưu', const Rect.fromLTWH(60, 300, 48, 48), tap: true, textField: false, header: false),
      N(4, '', const Rect.fromLTWH(0, 400, 48, 48), tap: true, textField: false, header: false),
      N(5, 'Ngày Ngày', const Rect.fromLTWH(0, 460, 48, 48), tap: true, textField: false, header: false),
      N(6, 'Bé', const Rect.fromLTWH(0, 520, 20, 20), tap: true, textField: false, header: false),
    ];
    final got = violations('Cài đặt', 'vi', bad).join('\n');
    for (final rule in ['nội dung đứng trước thanh trên', 'hai nút liền kề trùng nhãn', 'nút chạm được thiếu nhãn', 'nhãn tự lặp', 'vùng chạm nhỏ hơn']) {
      expect(got, contains(rule));
    }
    final fab = [N(0, 'Tạo ghi chú', const Rect.fromLTWH(300, 700, 56, 56), tap: true, textField: false, header: false), N(1, 'Ghi chú A', const Rect.fromLTWH(0, 300, 300, 60), tap: true, textField: false, header: false)];
    expect(violations('Ghi chú', 'vi', fab).join('\n'), contains('nút chính đứng trước nội dung'));
  });

  for (final lang in ['vi', 'ja']) {
    for (final e in _screens.entries) {
      testWidgets('thứ tự đọc: ${e.key} ($lang)', (tester) async {
        final handle = tester.ensureSemantics();
        SharedPreferences.setMockInitialValues({'pref.language': lang});
        final sp = await SharedPreferences.getInstance();
        tester.view.physicalSize = const Size(402, 874);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(ProviderScope(
          overrides: [
            sharedPreferencesProvider.overrideWithValue(sp),
            sessionProvider.overrideWith(_Sess.new),
            currentRoleProvider.overrideWith(_Owner.new),
            clockProvider.overrideWithValue(() => DateTime(2026, 12, 10, 9)),
          ],
          child: const BestNoteApp(),
        ));
        await tester.pump(const Duration(milliseconds: 500));
        ProviderScope.containerOf(tester.element(find.byType(BestNoteApp))).read(routerProvider).go(e.value);
        for (var i = 0; i < 6; i++) {
          await tester.pump(const Duration(milliseconds: 300));
        }
        final ns = readingOrder(tester);
        handle.dispose();
        expect(ns, isNotEmpty, reason: '[$lang] ${e.key}: không đọc được nút nào');
        expect(violations(e.key, lang, ns), isEmpty);
        await tester.pumpWidget(const SizedBox());
        await tester.pump(const Duration(seconds: 3));
      });
    }
  }
}
