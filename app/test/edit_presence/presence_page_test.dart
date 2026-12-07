import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/data/fake/fake_presence_gateway.dart';
import 'package:best_note/data/presence/presence.dart';
import 'package:best_note/data/providers/presence_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/features/editor/presence_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

const few = [PresenceEntry('u2', PresenceActivity.typing), PresenceEntry('u3', PresenceActivity.viewing)];
const lots = [
  PresenceEntry('u2', PresenceActivity.typing),
  PresenceEntry('u3', PresenceActivity.typing),
  PresenceEntry('u4', PresenceActivity.viewing),
  PresenceEntry('u5', PresenceActivity.viewing),
  PresenceEntry('u6', PresenceActivity.viewing),
];

FakePresenceGateway gw(List<PresenceEntry> e) => FakePresenceGateway()..set('n1', e);

Future<void> open(WidgetTester tester, FakePresenceGateway? g, {bool offline = false, double scale = 1, Brightness b = Brightness.light}) async {
  await openPage(tester, const PresencePage(noteId: 'n1'), offline: offline, scale: scale, b: b, overrides: [presenceGatewayProvider.overrideWithValue(g)]);
  await tester.pump(const Duration(milliseconds: 200));
}

/// SCR-EDIT-PRESENCE
void main() {
  setUpAll(loadTestFonts);

  testWidgets('mặc định: tiêu đề có số người, mình + người khác, trạng thái gõ/xem, ba hình đại diện không có +N khi ≤ 3 người', (tester) async {
    await open(tester, gw(few));
    expect(find.text('Đang xem · 3'), findsOneWidget);
    expect(find.byKey(const Key('presence-row-u1')), findsOneWidget);
    expect(find.byKey(const Key('presence-row-u2')), findsOneWidget);
    expect(find.textContaining('Đang gõ'), findsWidgets);
    expect(find.byKey(const Key('presence-more')), findsNothing);
  });

  testWidgets('nhiều người: tối đa 3 hình đại diện ở thanh tóm tắt và "+N", danh sách vẫn đủ tên', (tester) async {
    await open(tester, gw(lots));
    expect(find.text('Đang xem · 6'), findsOneWidget);
    expect(find.byKey(const Key('presence-more')), findsOneWidget);
    expect(find.text('+3'), findsOneWidget);
    expect(find.byKey(const Key('presence-bar-avatar')), findsNWidgets(3));
    for (final id in ['u1', 'u2', 'u3', 'u4', 'u5', 'u6']) {
      expect(find.byKey(Key('presence-row-$id')), findsOneWidget, reason: id);
    }
  });

  testWidgets('có nhãn Semantics cho thanh tóm tắt và từng hàng', (tester) async {
    final h = tester.ensureSemantics();
    await open(tester, gw(lots));
    expect(find.bySemanticsLabel(RegExp('Đang xem')), findsWidgets);
    expect(find.bySemanticsLabel(RegExp('Linh Trần.*Đang gõ')), findsOneWidget);
    h.dispose();
  });

  testWidgets('ngoại tuyến: không hiện ai, có ghi chú vàng, không báo lỗi', (tester) async {
    await open(tester, gw(lots), offline: true);
    expect(find.byKey(const Key('presence-offline')), findsOneWidget);
    expect(find.byKey(const Key('presence-row-u2')), findsNothing);
    expect(find.textContaining('lỗi'), findsNothing);
  });

  testWidgets('bản release chưa có cổng thật: báo chưa khả dụng, không giả âm thầm', (tester) async {
    await open(tester, null);
    expect(find.byKey(const Key('presence-unavailable')), findsOneWidget);
    expect(find.byKey(const Key('presence-row-u2')), findsNothing);
  });

  testWidgets('người rời đi thì biến khỏi danh sách', (tester) async {
    final g = gw(few);
    await open(tester, g);
    expect(find.byKey(const Key('presence-row-u3')), findsOneWidget);
    g.set('n1', const [PresenceEntry('u2', PresenceActivity.typing)]);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('presence-row-u3')), findsNothing);
    expect(find.text('Đang xem · 2'), findsOneWidget);
  });

  testWidgets('không tràn ở chữ 200% và giao diện tối', (tester) async {
    await open(tester, gw(lots), scale: 2, b: Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  test('provider cổng: release null, debug có bản giả', () {
    final r = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(true)]);
    addTearDown(r.dispose);
    expect(r.read(presenceGatewayProvider), isNull);
    final d = ProviderContainer(overrides: [releaseModeProvider.overrideWithValue(false), clockProvider.overrideWithValue(DateTime.now)]);
    addTearDown(d.dispose);
    expect(d.read(presenceGatewayProvider), isA<FakePresenceGateway>());
  });
}
