import 'package:best_note/features/calendar/meeting_find_page.dart';
import 'package:best_note/features/calendar/meeting_marks_page.dart';
import 'package:best_note/features/calendar/meeting_tasks_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import '../support/meeting_page_fixtures.dart';
import '../support/test_fonts.dart';

String get location => meetingRouter.routerDelegate.currentConfiguration.last.matchedLocation;

/// Lối vào SCR-MEET-FIND và SCR-MEET-TODO từ màn Họp và ghi chú (SCR-MEET-MARKS).
void main() {
  setUpAll(loadTestFonts);

  Future<void> pump(WidgetTester tester) => pumpMeetingPage(
        tester,
        path: '/calendar/meetings',
        page: const MeetingMarksPage(),
        extraRoutes: [
          GoRoute(path: '/calendar/meetings/find', builder: (_, _) => const Scaffold(body: MeetingFindPage())),
          GoRoute(path: '/calendar/meetings/tasks', builder: (_, _) => const Scaffold(body: MeetingTasksPage())),
        ],
      );

  testWidgets('nút tìm mở Tìm trong ghi chú họp; Quay lại về màn họp', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('mk-find')));
    await tester.pumpAndSettle();
    expect(location, '/calendar/meetings/find');
    expect(find.byKey(const Key('mf-field')), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Quay lại'));
    await tester.pumpAndSettle();
    expect(location, '/calendar/meetings');
    await unmountMeeting(tester);
  });

  testWidgets('nút việc mở Việc từ cuộc họp; Quay lại về màn họp', (tester) async {
    await pump(tester);
    await tester.tap(find.byKey(const Key('mk-tasks')));
    await tester.pumpAndSettle();
    expect(location, '/calendar/meetings/tasks');
    expect(find.byKey(const Key('mt-by-meeting')), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Quay lại'));
    await tester.pumpAndSettle();
    expect(location, '/calendar/meetings');
    await unmountMeeting(tester);
  });

  testWidgets('hai nút có nhãn trợ năng', (tester) async {
    final h = tester.ensureSemantics();
    await pump(tester);
    expect(find.bySemanticsLabel('Tìm trong ghi chú họp'), findsOneWidget);
    expect(find.bySemanticsLabel('Việc từ cuộc họp'), findsOneWidget);
    h.dispose();
    await unmountMeeting(tester);
  });
}
