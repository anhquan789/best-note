import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/features/calendar/assign_task_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

const members = [
  Member(id: 'u1', name: 'Quân Phạm', initial: 'Q', colorIndex: 0, role: WorkspaceRole.owner),
  Member(id: 'u2', name: 'Linh Trần', initial: 'L', colorIndex: 3, role: WorkspaceRole.admin),
  Member(id: 'u3', name: 'Minh Nguyễn', initial: 'M', colorIndex: 4, role: WorkspaceRole.commenter),
];
final _today = DateTime(2026, 10, 26);

class Host {
  AssignResult? result;
  bool closed = false;
}

Future<Host> open(WidgetTester tester, {String assignee = '', DateTime? due, int? time, bool canEdit = true, bool dark = false, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final host = Host();
  await tester.pumpWidget(MaterialApp(
    theme: buildTheme(dark ? Brightness.dark : Brightness.light),
    builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () async {
              host.result = await showAssignTaskSheet(context, taskTitle: 'Gửi báo giá cho Kuma', members: members, initialAssignee: assignee, initialDue: due ?? _today, initialTimeMinutes: time, today: _today, canEdit: canEdit);
              host.closed = true;
            },
            child: const Text('Mở'),
          ),
        ),
      ),
    ),
  ));
  await tester.tap(find.text('Mở'));
  await tester.pumpAndSettle();
  return host;
}

Future<void> tapKey(WidgetTester tester, String k) async {
  await tester.ensureVisible(find.byKey(Key(k)));
  await tester.tap(find.byKey(Key(k)));
  await tester.pumpAndSettle();
}

void main() {
  setUpAll(() async {
    await loadTestFonts();
    useTolerantGoldenComparator();
  });

  testWidgets('hiện tên việc, người đã giao được chọn, có mục "Chưa giao" và đủ thành viên', (tester) async {
    await open(tester, assignee: 'u2');
    expect(find.text('Gửi báo giá cho Kuma'), findsOneWidget);
    expect(find.byKey(const Key('as-assignee-none')), findsOneWidget);
    for (final m in members) {
      expect(find.byKey(Key('as-assignee-${m.id}')), findsOneWidget, reason: m.id);
    }
    expect(find.byKey(const Key('as-radio-on')), findsOneWidget);
    expect(find.descendant(of: find.byKey(const Key('as-assignee-u2')), matching: find.byKey(const Key('as-radio-on'))), findsOneWidget);
  });

  testWidgets('người đã giao nhưng không còn là thành viên: sheet chọn "Chưa giao" (không giữ mã lạ)', (tester) async {
    final h = await open(tester, assignee: 'ghost');
    expect(find.descendant(of: find.byKey(const Key('as-assignee-none')), matching: find.byKey(const Key('as-radio-on'))), findsOneWidget);
    await tapKey(tester, 'as-done');
    expect(h.result!.assigneeId, '');
  });

  testWidgets('chọn người rồi Xong trả về người nhận, hạn (ngày) và không giờ; Hủy trả null', (tester) async {
    final a = await open(tester);
    await tapKey(tester, 'as-assignee-u3');
    await tapKey(tester, 'as-done');
    expect(a.result!.assigneeId, 'u3');
    expect(a.result!.due, DateTime(2026, 10, 26));
    expect(a.result!.timeMinutes, isNull);
    final b = await open(tester, assignee: 'u2');
    await tapKey(tester, 'as-assignee-u3');
    await tapKey(tester, 'as-cancel');
    expect(b.closed, isTrue);
    expect(b.result, isNull);
  });

  testWidgets('chọn "Chưa giao" trả về mã rỗng', (tester) async {
    final h = await open(tester, assignee: 'u2');
    await tapKey(tester, 'as-assignee-none');
    await tapKey(tester, 'as-done');
    expect(h.result!.assigneeId, '');
  });

  testWidgets('hạn nhanh: Hôm nay / Ngày mai / Tuần sau (+7 ngày) và nhãn ngày cập nhật', (tester) async {
    final h = await open(tester, due: DateTime(2026, 11, 3));
    expect(find.descendant(of: find.byKey(const Key('as-due')), matching: find.text('Thứ Ba, 3/11')), findsOneWidget);
    await tapKey(tester, 'as-quick-today');
    expect(find.descendant(of: find.byKey(const Key('as-due')), matching: find.text('Thứ Hai, 26/10')), findsOneWidget);
    await tapKey(tester, 'as-quick-tomorrow');
    expect(find.descendant(of: find.byKey(const Key('as-due')), matching: find.text('Thứ Ba, 27/10')), findsOneWidget);
    await tapKey(tester, 'as-quick-nextweek');
    expect(find.descendant(of: find.byKey(const Key('as-due')), matching: find.text('Thứ Hai, 2/11')), findsOneWidget);
    await tapKey(tester, 'as-done');
    expect(h.result!.due, DateTime(2026, 11, 2));
  });

  testWidgets('chọn ngày bằng bộ chọn ngày của hệ thống', (tester) async {
    final h = await open(tester);
    await tapKey(tester, 'as-due');
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await tester.tap(find.text('28'));
    await tester.pump();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'as-done');
    expect(h.result!.due, DateTime(2026, 10, 28));
  });

  testWidgets('bật giờ: mặc định 09:00; tắt thì không giờ; mở lại với việc đã có giờ thì bật sẵn', (tester) async {
    final h = await open(tester);
    expect(find.byKey(const Key('as-time')), findsNothing);
    await tapKey(tester, 'as-time-toggle');
    expect(find.descendant(of: find.byKey(const Key('as-time')), matching: find.text('09:00')), findsOneWidget);
    await tapKey(tester, 'as-done');
    expect(h.result!.timeMinutes, 540);
    final g = await open(tester, time: 15 * 60 + 30);
    expect(find.descendant(of: find.byKey(const Key('as-time')), matching: find.text('15:30')), findsOneWidget);
    await tapKey(tester, 'as-time-toggle');
    await tapKey(tester, 'as-done');
    expect(g.result!.timeMinutes, isNull);
  });

  testWidgets('chỉ xem: không đổi được, chỉ có nút Đóng', (tester) async {
    final h = await open(tester, assignee: 'u2', canEdit: false);
    await tester.tap(find.byKey(const Key('as-assignee-u3')));
    await tester.pumpAndSettle();
    expect(find.descendant(of: find.byKey(const Key('as-assignee-u2')), matching: find.byKey(const Key('as-radio-on'))), findsOneWidget);
    await tester.tap(find.byKey(const Key('as-quick-tomorrow')));
    await tester.pump();
    await tester.ensureVisible(find.byKey(const Key('as-time-toggle')));
    await tester.tap(find.byKey(const Key('as-time-toggle')));
    await tester.pump();
    expect(find.byKey(const Key('as-time')), findsNothing, reason: 'chỉ xem: không bật được giờ');
    expect(find.byKey(const Key('as-done')), findsNothing);
    await tapKey(tester, 'as-close');
    expect(h.result, isNull);
  });

  testWidgets('vùng chạm ≥ 44dp và chữ 200% không tràn', (tester) async {
    await open(tester, assignee: 'u2', scale: 2);
    expect(tester.takeException(), isNull);
    for (final k in ['as-assignee-none', 'as-assignee-u2', 'as-due', 'as-quick-today', 'as-quick-tomorrow', 'as-quick-nextweek', 'as-time-toggle', 'as-done', 'as-cancel']) {
      expect(tester.getSize(find.byKey(Key(k))).height, greaterThanOrEqualTo(44), reason: k);
    }
  });

  for (final dark in [false, true]) {
    testWidgets('golden giao việc ${dark ? 'tối' : 'sáng'}', (tester) async {
      await open(tester, assignee: 'u2', time: 15 * 60, dark: dark);
      await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/assign_task_${dark ? 'dark' : 'light'}.png'));
    });
  }
}
