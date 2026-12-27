import 'package:best_note/core/state/app_state.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_report_gateway.dart';
import 'package:best_note/data/providers/report_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/security/abuse_report.dart';
import 'package:best_note/features/settings/report_page.dart';
import 'package:best_note/features/settings/settings_catalog.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

class TestOffline extends OfflineNotifier {
  TestOffline(this.v);
  final bool v;
  @override
  bool build() => v;
}

Future<FakeReportGateway> open(WidgetTester tester, {bool offline = false, bool release = false, String contentId = 'n2', double scale = 1, Brightness b = Brightness.light, bool fail = false}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final gw = FakeReportGateway()..fail = fail;
  final c = ProviderContainer(overrides: [
    offlineProvider.overrideWith(() => TestOffline(offline)),
    releaseModeProvider.overrideWithValue(release),
    if (!release) reportGatewayProvider.overrideWithValue(gw),
  ]);
  addTearDown(c.dispose);
  await tester.pumpWidget(UncontrolledProviderScope(
    container: c,
    child: MaterialApp(
      theme: buildTheme(b),
      builder: (ctx, w) => MediaQuery(data: MediaQuery.of(ctx).copyWith(textScaler: TextScaler.linear(scale)), child: w!),
      home: Scaffold(body: ReportPage(kind: ReportKind.note, contentId: contentId, workspaceId: 'w1')),
    ),
  ));
  await tester.pump();
  return gw;
}

Future<void> pickSpam(WidgetTester t) async {
  await t.ensureVisible(find.byKey(const Key('report-reason-spam')));
  await t.tap(find.byKey(const Key('report-reason-spam')));
  await t.pump();
}

/// SCR-SET-REPORT
void main() {
  setUpAll(loadTestFonts);

  test('mục Báo cáo trong Cài đặt dẫn tới màn thật', () {
    final item = [for (final g in settingsGroups) ...g.items].firstWhere((i) => i.id == 'report');
    expect(item.route, '/settings/report');
  });

  testWidgets('chưa chọn lý do thì nút Gửi bị khóa; chọn rồi gửi được và hiện mã báo cáo', (tester) async {
    final gw = await open(tester);
    await tester.ensureVisible(find.byKey(const Key('report-send')));
    await tester.tap(find.byKey(const Key('report-send')));
    await tester.pump();
    expect(gw.sent, isEmpty);
    await pickSpam(tester);
    await tester.ensureVisible(find.byKey(const Key('report-send')));
    await tester.tap(find.byKey(const Key('report-send')));
    await tester.pumpAndSettle();
    expect(gw.sent, hasLength(1));
    expect(gw.sent.single['contentId'], 'n2');
    expect(gw.sent.single.containsKey('title'), isFalse);
    expect(find.byKey(const Key('report-done')), findsOneWidget);
    expect(find.text('HT-0001'), findsOneWidget);
  });

  testWidgets('lý do "Khác" cần ghi chú mới gửi được', (tester) async {
    final gw = await open(tester);
    await tester.ensureVisible(find.byKey(const Key('report-reason-other')));
    await tester.tap(find.byKey(const Key('report-reason-other')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('report-send')));
    await tester.tap(find.byKey(const Key('report-send')));
    await tester.pump();
    expect(gw.sent, isEmpty);
    await tester.enterText(find.byKey(const Key('report-note')), 'nội dung lạ');
    await tester.pump();
    await tester.tap(find.byKey(const Key('report-send')));
    await tester.pumpAndSettle();
    expect(gw.sent.single['note'], 'nội dung lạ');
  });

  testWidgets('ngoại tuyến: có biểu ngữ và không gửi được', (tester) async {
    final gw = await open(tester, offline: true);
    expect(find.byKey(const Key('report-offline')), findsOneWidget);
    await pickSpam(tester);
    await tester.ensureVisible(find.byKey(const Key('report-send')));
    await tester.tap(find.byKey(const Key('report-send')));
    await tester.pump();
    expect(gw.sent, isEmpty);
  });

  testWidgets('gửi lỗi: báo lỗi, chữ đã nhập vẫn còn', (tester) async {
    await open(tester, fail: true);
    await pickSpam(tester);
    await tester.ensureVisible(find.byKey(const Key('report-note')));
    await tester.enterText(find.byKey(const Key('report-note')), 'giữ lại');
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('report-send')));
    await tester.tap(find.byKey(const Key('report-send')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('report-error')), findsOneWidget);
    expect(find.text('giữ lại'), findsOneWidget);
  });

  testWidgets('không có mã nội dung: hiện ô nhập mã thay vì thẻ ngữ cảnh', (tester) async {
    await open(tester, contentId: '');
    expect(find.byKey(const Key('report-code')), findsOneWidget);
  });

  testWidgets('release chưa có cổng: báo chưa khả dụng', (tester) async {
    await open(tester, release: true);
    expect(find.byKey(const Key('report-unavailable')), findsOneWidget);
  });

  testWidgets('chữ 200% và giao diện tối không tràn', (tester) async {
    await open(tester, scale: 2, b: Brightness.dark);
    expect(tester.takeException(), isNull);
  });

  testWidgets('trình đọc màn hình đọc được tên ô ghi chú (nhãn nằm ngoài ô, Q347)', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    final field = find.byKey(const Key('report-note'));
    await tester.ensureVisible(field);
    await tester.pump();
    final data = tester.getSemantics(field).getSemanticsData();
    expect(data.flagsCollection.isTextField, isTrue);
    expect(data.label, contains(lookupAppLocalizations(const Locale('vi')).settingsSecNoteLabel));
    handle.dispose();
  });
}
