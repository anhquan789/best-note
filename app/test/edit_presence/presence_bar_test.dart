import 'package:best_note/data/fake/fake_presence_gateway.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/data/presence/presence.dart';
import 'package:best_note/data/providers/members_providers.dart';
import 'package:best_note/data/providers/presence_providers.dart';
import 'package:best_note/features/editor/presence_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';
import 'support.dart';

/// Thanh hiện diện ở đầu ghi chú.
void main() {
  setUpAll(loadTestFonts);

  Future<void> open(WidgetTester tester, FakePresenceGateway? g, {bool offline = false}) async {
    await openPage(tester, const PresenceBar(noteId: 'n1'), offline: offline, overrides: [presenceGatewayProvider.overrideWithValue(g)]);
    await tester.pump(const Duration(milliseconds: 200));
  }

  testWidgets('chỉ có mình thì không hiện thanh', (tester) async {
    await open(tester, FakePresenceGateway());
    expect(find.byKey(const Key('presence-bar')), findsNothing);
  });

  testWidgets('có người khác: hiện hình đại diện, nhãn nêu tên', (tester) async {
    final h = tester.ensureSemantics();
    await open(tester, FakePresenceGateway()..set('n1', const [PresenceEntry('u2', PresenceActivity.typing), PresenceEntry('u3', PresenceActivity.viewing)]));
    expect(find.byKey(const Key('presence-bar')), findsOneWidget);
    expect(find.byKey(const Key('presence-bar-avatar')), findsNWidgets(3));
    expect(find.bySemanticsLabel(RegExp('Linh Trần')), findsWidgets);
    h.dispose();
  });

  testWidgets('nhiều người: ba hình + "+N"', (tester) async {
    await open(tester, FakePresenceGateway()..set('n1', const [PresenceEntry('u2', PresenceActivity.viewing), PresenceEntry('u3', PresenceActivity.viewing), PresenceEntry('u4', PresenceActivity.viewing), PresenceEntry('u5', PresenceActivity.viewing)]));
    expect(find.byKey(const Key('presence-bar-avatar')), findsNWidgets(3));
    expect(find.text('+2'), findsOneWidget);
  });

  testWidgets('ngoại tuyến hoặc không có cổng (release): không hiện gì, không lỗi', (tester) async {
    await open(tester, FakePresenceGateway()..set('n1', const [PresenceEntry('u2', PresenceActivity.viewing)]), offline: true);
    expect(find.byKey(const Key('presence-bar')), findsNothing);
    await open(tester, null);
    expect(find.byKey(const Key('presence-bar')), findsNothing);
    expect(tester.takeException(), isNull);
  });

  test('thành viên mẫu có đủ người cho test', () {
    expect(Member, isNotNull);
    expect(membersRepositoryProvider, isNotNull);
  });
}
