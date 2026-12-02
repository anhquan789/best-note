import 'package:best_note/core/models/workspace_role.dart';
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/models/member.dart';
import 'package:best_note/features/calendar/invitees_sheet.dart';
import 'package:best_note/features/calendar/location_sheet.dart';
import 'package:best_note/features/calendar/timezone_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/golden_comparator.dart';
import '../support/test_fonts.dart';

const members = [
  Member(id: 'u1', name: 'Quân Phạm', initial: 'Q', colorIndex: 0, role: WorkspaceRole.owner),
  Member(id: 'u2', name: 'Linh Trần', initial: 'L', colorIndex: 3, role: WorkspaceRole.admin),
  Member(id: 'u3', name: '田中 優子', initial: '田', colorIndex: 1, role: WorkspaceRole.editor),
  Member(id: 'u4', name: 'Minh Nguyễn', initial: 'M', colorIndex: 4, role: WorkspaceRole.commenter),
];

class Host<T> {
  T? result;
  bool closed = false;
}

/// Mở một sheet bằng [show] từ nút "Mở"; kết quả khi đóng ghi vào [Host.result].
Future<Host<T>> open<T>(WidgetTester tester, Future<T?> Function(BuildContext) show, {bool dark = false, double scale = 1}) async {
  await tester.binding.setSurfaceSize(const Size(402, 874));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  final host = Host<T>();
  await tester.pumpWidget(MaterialApp(
    theme: buildTheme(dark ? Brightness.dark : Brightness.light),
    builder: (context, c) => MediaQuery(data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(scale), disableAnimations: true), child: c!),
    home: Scaffold(
      body: Builder(
        builder: (context) => Center(
          child: TextButton(
            onPressed: () async {
              host.result = await show(context);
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

  group('sheet địa điểm', () {
    Future<Host<String>> loc(WidgetTester tester, {String initial = '', bool canEdit = true, bool dark = false, double scale = 1}) =>
        open<String>(tester, (c) => showLocationSheet(c, initial: initial, canEdit: canEdit), dark: dark, scale: scale);

    testWidgets('điền sẵn; Xong trả về chuỗi đã cắt khoảng trắng; Hủy trả về null', (tester) async {
      final a = await loc(tester, initial: 'Phòng Sen');
      expect(tester.widget<TextField>(find.byKey(const Key('loc-field'))).controller!.text, 'Phòng Sen');
      await tester.enterText(find.byKey(const Key('loc-field')), '  Phòng Hoa · 2F  ');
      await tester.pump();
      await tapKey(tester, 'loc-done');
      expect(a.result, 'Phòng Hoa · 2F');
      final b = await loc(tester, initial: 'x');
      await tapKey(tester, 'loc-cancel');
      expect(b.closed, isTrue);
      expect(b.result, isNull);
    });

    testWidgets('nút xóa chỉ hiện khi có chữ và xóa sạch; Xong khi rỗng trả về chuỗi rỗng', (tester) async {
      final h = await loc(tester);
      expect(find.byKey(const Key('loc-clear')), findsNothing);
      await tester.enterText(find.byKey(const Key('loc-field')), 'abc');
      await tester.pump();
      expect(find.byKey(const Key('loc-clear')), findsOneWidget);
      await tapKey(tester, 'loc-clear');
      expect(tester.widget<TextField>(find.byKey(const Key('loc-field'))).controller!.text, '');
      expect(find.byKey(const Key('loc-clear')), findsNothing);
      await tapKey(tester, 'loc-done');
      expect(h.result, '');
    });

    testWidgets('quá 200 ký tự: báo lỗi và Xong không đóng; đúng 200 (kể cả emoji) thì đóng', (tester) async {
      final h = await loc(tester);
      await tester.enterText(find.byKey(const Key('loc-field')), 'a' * 201);
      await tester.pump();
      expect(find.byKey(const Key('loc-error')), findsOneWidget);
      await tester.tap(find.byKey(const Key('loc-done')));
      await tester.pumpAndSettle();
      expect(h.closed, isFalse);
      await tester.enterText(find.byKey(const Key('loc-field')), '😀' * 200);
      await tester.pump();
      expect(find.byKey(const Key('loc-error')), findsNothing);
      await tapKey(tester, 'loc-done');
      expect(h.result, '😀' * 200);
    });

    testWidgets('liên kết http(s) hiện thẻ "Liên kết họp trực tuyến"; chữ thường thì không', (tester) async {
      await loc(tester);
      await tester.enterText(find.byKey(const Key('loc-field')), 'https://meet.example.com/abc');
      await tester.pump();
      expect(find.byKey(const Key('loc-link-preview')), findsOneWidget);
      expect(find.text('Liên kết họp trực tuyến'), findsOneWidget);
      await tester.enterText(find.byKey(const Key('loc-field')), 'Phòng Sen');
      await tester.pump();
      expect(find.byKey(const Key('loc-link-preview')), findsNothing);
    });

    testWidgets('chỉ xem: ô nhập khóa, có ghi chú, chỉ có nút Đóng và không đổi được', (tester) async {
      final h = await loc(tester, initial: 'Phòng Sen', canEdit: false);
      expect(tester.widget<TextField>(find.byKey(const Key('loc-field'))).enabled, isFalse);
      expect(find.text('Bạn xem được địa điểm nhưng không sửa.'), findsOneWidget);
      expect(find.byKey(const Key('loc-done')), findsNothing);
      await tapKey(tester, 'loc-close');
      expect(h.result, isNull);
    });

    testWidgets('vùng chạm ≥ 44dp và chữ 200% không tràn', (tester) async {
      await loc(tester, initial: 'https://meet.example.com/abc', scale: 2);
      expect(tester.takeException(), isNull);
      for (final k in ['loc-field', 'loc-clear', 'loc-done', 'loc-cancel']) {
        expect(tester.getSize(find.byKey(Key(k))).height, greaterThanOrEqualTo(44), reason: k);
      }
    });

    for (final dark in [false, true]) {
      testWidgets('golden địa điểm ${dark ? 'tối' : 'sáng'}', (tester) async {
        await loc(tester, initial: 'https://meet.example.com/kuma-dev', dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/location_sheet_${dark ? 'dark' : 'light'}.png'));
      });
    }
  });

  group('sheet người tham gia', () {
    Future<Host<List<String>>> inv(WidgetTester tester, {List<String> selected = const ['u1'], bool canEdit = true, bool dark = false, double scale = 1}) =>
        open<List<String>>(tester, (c) => showInviteesSheet(c, members: members, selected: selected, meId: 'u1', canEdit: canEdit), dark: dark, scale: scale);

    testWidgets('liệt kê đủ thành viên, đánh dấu người đã chọn', (tester) async {
      await inv(tester, selected: ['u1', 'u3']);
      for (final m in members) {
        expect(find.byKey(Key('inv-row-${m.id}')), findsOneWidget, reason: m.id);
      }
      expect(find.byKey(const Key('inv-check-u3')), findsOneWidget);
      expect(find.byKey(const Key('inv-check-u2')), findsNothing);
      expect(find.byKey(const Key('inv-pill-u3')), findsOneWidget);
    });

    testWidgets('chọn/bỏ chọn; Xong trả về theo thứ tự đã chọn, người tổ chức luôn đứng đầu', (tester) async {
      final h = await inv(tester);
      await tapKey(tester, 'inv-row-u3');
      await tapKey(tester, 'inv-row-u2');
      await tapKey(tester, 'inv-row-u3');
      await tapKey(tester, 'inv-row-u4');
      await tapKey(tester, 'inv-done');
      expect(h.result, ['u1', 'u2', 'u4']);
    });

    testWidgets('người tổ chức (tôi) không bỏ chọn được và không có nút gỡ', (tester) async {
      final h = await inv(tester);
      await tapKey(tester, 'inv-row-u1');
      expect(find.byKey(const Key('inv-check-u1')), findsOneWidget);
      expect(find.byKey(const Key('inv-rm-u1')), findsNothing);
      await tapKey(tester, 'inv-done');
      expect(h.result, ['u1']);
    });

    testWidgets('gỡ bằng nút trên thẻ đã chọn', (tester) async {
      final h = await inv(tester, selected: ['u1', 'u2']);
      await tapKey(tester, 'inv-rm-u2');
      expect(find.byKey(const Key('inv-pill-u2')), findsNothing);
      await tapKey(tester, 'inv-done');
      expect(h.result, ['u1']);
    });

    testWidgets('mã không còn là thành viên bị loại ngay khi mở', (tester) async {
      final h = await inv(tester, selected: ['u1', 'ghost', 'u3']);
      expect(find.byKey(const Key('inv-pill-ghost')), findsNothing);
      await tapKey(tester, 'inv-done');
      expect(h.result, ['u1', 'u3']);
    });

    testWidgets('tìm không dấu/hoa thường/tiếng Nhật; không thấy thì có thông báo', (tester) async {
      await inv(tester);
      await tester.enterText(find.byKey(const Key('inv-search')), 'linh');
      await tester.pump();
      expect(find.byKey(const Key('inv-row-u2')), findsOneWidget);
      expect(find.byKey(const Key('inv-row-u4')), findsNothing);
      await tester.enterText(find.byKey(const Key('inv-search')), '田中');
      await tester.pump();
      expect(find.byKey(const Key('inv-row-u3')), findsOneWidget);
      await tester.enterText(find.byKey(const Key('inv-search')), 'zzz');
      await tester.pump();
      expect(find.text('Không tìm thấy thành viên nào.'), findsOneWidget);
    });

    testWidgets('Chọn tất cả / Bỏ chọn tất cả (luôn giữ người tổ chức)', (tester) async {
      final h = await inv(tester);
      expect(find.text('Chọn tất cả'), findsOneWidget);
      await tapKey(tester, 'inv-all');
      expect(find.text('Bỏ chọn tất cả'), findsOneWidget);
      for (final m in members) {
        expect(find.byKey(Key('inv-check-${m.id}')), findsOneWidget, reason: m.id);
      }
      await tapKey(tester, 'inv-all');
      expect(find.byKey(const Key('inv-check-u2')), findsNothing);
      await tapKey(tester, 'inv-done');
      expect(h.result, ['u1']);
    });

    testWidgets('Hủy trả về null', (tester) async {
      final h = await inv(tester);
      await tapKey(tester, 'inv-row-u2');
      await tapKey(tester, 'inv-cancel');
      expect(h.result, isNull);
    });

    testWidgets('chỉ xem: không đổi được, chỉ có nút Đóng', (tester) async {
      final h = await inv(tester, canEdit: false, selected: ['u1', 'u2']);
      await tester.tap(find.byKey(const Key('inv-row-u3')));
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('inv-check-u3')), findsNothing);
      expect(find.byKey(const Key('inv-done')), findsNothing);
      expect(find.byKey(const Key('inv-rm-u2')), findsNothing);
      await tapKey(tester, 'inv-close');
      expect(h.result, isNull);
    });

    testWidgets('vùng chạm ≥ 44dp và chữ 200% không tràn', (tester) async {
      await inv(tester, selected: ['u1', 'u2'], scale: 2);
      expect(tester.takeException(), isNull);
      for (final k in ['inv-search', 'inv-row-u2', 'inv-rm-u2', 'inv-all', 'inv-done', 'inv-cancel']) {
        final s = tester.getSize(find.byKey(Key(k)));
        expect(s.height, greaterThanOrEqualTo(44), reason: '$k cao ${s.height}');
      }
    });

    for (final dark in [false, true]) {
      testWidgets('golden người tham gia ${dark ? 'tối' : 'sáng'}', (tester) async {
        await inv(tester, selected: ['u1', 'u3'], dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/invitees_sheet_${dark ? 'dark' : 'light'}.png'));
      });
    }
  });

  group('sheet múi giờ', () {
    final at = DateTime.utc(2026, 11, 2, 2); // 09:00 Hà Nội
    Future<Host<String>> tz(WidgetTester tester, {String current = 'Asia/Ho_Chi_Minh', bool canEdit = true, bool dark = false, double scale = 1}) =>
        open<String>(tester, (c) => showTimeZoneSheet(c, current: current, viewerTz: 'Asia/Ho_Chi_Minh', atUtc: at, canEdit: canEdit), dark: dark, scale: scale);

    testWidgets('mười múi giờ, múi giờ hiện tại được chọn, thẻ quy đổi', (tester) async {
      await tz(tester, current: 'Asia/Tokyo');
      expect(find.byKey(const Key('tz-row-Asia/Tokyo')), findsOneWidget);
      expect(find.byKey(const Key('tz-radio-on')), findsOneWidget);
      expect(find.byKey(const Key('tz-card')), findsOneWidget);
      expect(find.text('09:00'), findsWidgets);
      expect(find.text('11:00'), findsWidgets);
      expect(find.text('+2 giờ'), findsOneWidget);
    });

    testWidgets('chọn múi giờ khác cập nhật thẻ (New York mùa đông: −12 giờ, hôm trước); Xong trả về mã IANA', (tester) async {
      final h = await tz(tester);
      expect(find.text('Cùng giờ'), findsOneWidget);
      await tapKey(tester, 'tz-row-America/New_York');
      expect(find.text('−12 giờ'), findsOneWidget);
      await tapKey(tester, 'tz-done');
      expect(h.result, 'America/New_York');
    });

    testWidgets('tìm theo tên; không thấy thì có thông báo; Hủy trả về null', (tester) async {
      final h = await tz(tester);
      await tester.enterText(find.byKey(const Key('tz-search')), '東京');
      await tester.pump();
      expect(find.byKey(const Key('tz-row-Asia/Tokyo')), findsOneWidget);
      expect(find.byKey(const Key('tz-row-Asia/Seoul')), findsNothing);
      await tester.enterText(find.byKey(const Key('tz-search')), 'zzzz');
      await tester.pump();
      expect(find.text('Không tìm thấy múi giờ nào.'), findsOneWidget);
      await tapKey(tester, 'tz-cancel');
      expect(h.result, isNull);
    });

    testWidgets('ghi chú ngày so với người xem: múi giờ đi trước sang hôm sau', (tester) async {
      await open<String>(tester, (c) => showTimeZoneSheet(c, current: 'America/Los_Angeles', viewerTz: 'America/Los_Angeles', atUtc: DateTime.utc(2026, 11, 2, 4), canEdit: true));
      expect(find.text('hôm sau'), findsWidgets, reason: 'Hà Nội/Tokyo… đã sang ngày 2/11 khi Los Angeles còn 1/11');
      expect(find.text('hôm trước'), findsNothing);
    });

    testWidgets('ghi chú ngày so với người xem: múi giờ đi sau về hôm trước', (tester) async {
      await open<String>(tester, (c) => showTimeZoneSheet(c, current: 'Asia/Tokyo', viewerTz: 'Asia/Tokyo', atUtc: DateTime.utc(2026, 11, 2, 0), canEdit: true));
      expect(find.text('hôm trước'), findsWidgets, reason: 'New York/Los Angeles còn ở ngày 1/11 khi Tokyo là 9:00 2/11');
      expect(find.text('hôm sau'), findsNothing);
    });

    testWidgets('huy hiệu giờ mùa hè chỉ có ở múi giờ có đổi giờ', (tester) async {
      await tz(tester);
      expect(find.byKey(const Key('tz-dst-America/New_York')), findsOneWidget);
      expect(find.byKey(const Key('tz-dst-Asia/Ho_Chi_Minh')), findsNothing);
    });

    testWidgets('chỉ xem: không đổi được, chỉ có nút Đóng', (tester) async {
      final h = await tz(tester, canEdit: false);
      await tester.tap(find.byKey(const Key('tz-row-Asia/Tokyo')));
      await tester.pumpAndSettle();
      expect(find.text('Cùng giờ'), findsOneWidget, reason: 'thẻ quy đổi không đổi khi chỉ xem');
      expect(find.byKey(const Key('tz-done')), findsNothing);
      await tapKey(tester, 'tz-close');
      expect(h.result, isNull);
    });

    testWidgets('vùng chạm ≥ 44dp và chữ 200% không tràn', (tester) async {
      await tz(tester, scale: 2);
      expect(tester.takeException(), isNull);
      for (final k in ['tz-search', 'tz-row-Asia/Tokyo', 'tz-done', 'tz-cancel']) {
        expect(tester.getSize(find.byKey(Key(k))).height, greaterThanOrEqualTo(44), reason: k);
      }
    });

    for (final dark in [false, true]) {
      testWidgets('golden múi giờ ${dark ? 'tối' : 'sáng'}', (tester) async {
        await tz(tester, current: 'America/New_York', dark: dark);
        await expectLater(find.byType(MaterialApp), matchesGoldenFile('goldens/timezone_sheet_${dark ? 'dark' : 'light'}.png'));
      });
    }
  });
}
