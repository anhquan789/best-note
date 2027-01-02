import 'package:best_note/data/gcal/gcal.dart';
import 'package:flutter_test/flutter_test.dart';

final t0 = DateTime.utc(2026, 12, 10, 3);
DateTime h(int hours) => t0.add(Duration(hours: hours));

ExternalEvent ev(String id, String cal, int startH, int endH, {bool allDay = false}) => ExternalEvent(id: id, calendarId: cal, title: 'Sự kiện $id', startUtc: h(startH), endUtc: h(endH), allDay: allDay);

final account = GcalAccount(email: 'quan@example.com', connectedAtUtc: t0);
final cals = [const GcalCalendar(id: 'c1', name: 'Cá nhân'), const GcalCalendar(id: 'c2', name: 'Gia đình', colorIndex: 2, selected: false)];
final events = [ev('a', 'c1', 1, 2), ev('b', 'c2', 3, 4), ev('c', 'c1', 30, 31)];

GcalState live() => connected(account: account, calendars: cals, events: events, nowUtc: t0);

/// SCR-GCAL-CONNECT / DISCONNECT / ERROR / OVERLAY: lớp Lịch Google chỉ đọc, chỉ mình tôi thấy.
void main() {
  group('chỉ đọc và quyền xin', () {
    test('chỉ xin quyền calendar.readonly, không có quyền ghi nào', () {
      expect(gcalRequestedScopes, ['https://www.googleapis.com/auth/calendar.readonly']);
      expect(gcalRequestedScopes.every((s) => s.endsWith('.readonly')), isTrue);
    });
    test('sự kiện Google không sửa/xóa/tạo được', () => expect(canModifyExternal(), isFalse));
    test('kết nối cần mạng', () {
      expect(canConnectGcal(offline: false), isTrue);
      expect(canConnectGcal(offline: true), isFalse);
    });
  });

  group('vừa kết nối', () {
    test('trạng thái connected, có tài khoản, lịch, sự kiện, giờ tải; mặc định hiện lớp và không ẩn sự kiện cũ', () {
      final s = live();
      expect(s.status, GcalStatus.connected);
      expect(s.account!.email, 'quan@example.com');
      expect(s.calendars, hasLength(2));
      expect(s.fetchedAtUtc, t0);
      expect((s.layerVisible, s.hideStale, s.revokePending), (true, false, false));
      expect(isStale(s), isFalse);
    });
  });

  group('lớp trên Lịch (overlay)', () {
    test('chỉ lịch được chọn, chỉ sự kiện giao với khoảng, sắp theo giờ bắt đầu', () {
      final s = live();
      final out = overlayEvents(s, from: t0, to: h(24));
      expect(out.map((e) => e.id), ['a']);
      expect(overlayEvents(s, from: t0, to: h(48)).map((e) => e.id), ['a', 'c']);
    });
    test('sự kiện giao khoảng ở rìa: kết thúc đúng lúc bắt đầu khoảng thì không tính; bắt đầu đúng lúc kết thúc khoảng thì không tính', () {
      final s = live().copyWith(events: [ev('x', 'c1', 0, 1), ev('y', 'c1', 5, 6), ev('z', 'c1', 4, 5)]);
      expect(overlayEvents(s, from: h(1), to: h(5)).map((e) => e.id), ['z']);
    });
    test('bật thêm lịch thì thấy thêm; bỏ hết lịch thì rỗng', () {
      var s = toggleCalendar(live(), 'c2');
      expect(overlayEvents(s, from: t0, to: h(24)).map((e) => e.id), ['a', 'b']);
      s = toggleCalendar(toggleCalendar(s, 'c1'), 'c2');
      expect(overlayEvents(s, from: t0, to: h(48)), isEmpty);
    });
    test('tắt lớp: rỗng; bật lại: thấy lại', () {
      final off = withLayerVisible(live(), false);
      expect(overlayEvents(off, from: t0, to: h(48)), isEmpty);
      expect(overlayEvents(withLayerVisible(off, true), from: t0, to: h(48)), isNotEmpty);
    });
    test('chưa kết nối: rỗng', () => expect(overlayEvents(const GcalState(), from: t0, to: h(48)), isEmpty));
    test('chỉ mình tôi thấy: đồng đội và quản trị viên (không phải chủ tài khoản) luôn nhận rỗng', () {
      expect(overlayEvents(live(), from: t0, to: h(48), viewerIsOwner: false), isEmpty);
    });
    test('đổi lịch chọn giữ nguyên các lịch khác; mã lịch lạ không đổi gì', () {
      final s = toggleCalendar(live(), 'c2');
      expect(s.calendars.map((c) => c.selected), [true, true]);
      expect(toggleCalendar(live(), 'khong-co').calendars.map((c) => c.selected), [true, false]);
    });
  });

  group('kết nối hết hạn hoặc lỗi', () {
    test('hết hạn, thu hồi, lỗi: trạng thái tương ứng, đánh dấu cũ, GIỮ dữ liệu đã nạp', () {
      for (final (f, st) in [(markExpired, GcalStatus.expired), (markRevoked, GcalStatus.revoked), (markError, GcalStatus.error)]) {
        final s = f(live());
        expect(s.status, st);
        expect(isStale(s), isTrue);
        expect(s.events, hasLength(3));
        expect(s.account, isNotNull);
        expect(s.calendars, hasLength(2));
      }
    });
    test('kết nối hỏng mà không chọn ẩn: vẫn hiện sự kiện (mờ, có dấu cảnh báo ở giao diện)', () {
      expect(overlayEvents(markExpired(live()), from: t0, to: h(24)).map((e) => e.id), ['a']);
    });
    test('kết nối hỏng + chọn ẩn sự kiện có thể đã cũ: lớp rỗng; bỏ chọn thì hiện lại', () {
      final hidden = withHideStale(markExpired(live()), true);
      expect(overlayEvents(hidden, from: t0, to: h(48)), isEmpty);
      expect(overlayEvents(withHideStale(hidden, false), from: t0, to: h(48)), isNotEmpty);
    });
    test('đang kết nối bình thường thì "ẩn sự kiện cũ" không có tác dụng', () {
      expect(overlayEvents(withHideStale(live(), true), from: t0, to: h(24)).map((e) => e.id), ['a']);
    });
    test('chưa kết nối mà bị đánh dấu lỗi: giữ nguyên trạng thái chưa kết nối', () {
      expect(markExpired(const GcalState()).status, GcalStatus.disconnected);
      expect(markRevoked(const GcalState()).status, GcalStatus.disconnected);
      expect(markError(const GcalState()).status, GcalStatus.disconnected);
    });
    test('kết nối lại: các lịch đã chọn giữ nguyên, sự kiện thay mới, trạng thái connected, giờ tải mới', () {
      var s = toggleCalendar(markExpired(live()), 'c2');
      s = reconnected(s, events: [ev('n', 'c2', 2, 3)], nowUtc: h(5));
      expect(s.status, GcalStatus.connected);
      expect(s.calendars.map((c) => c.selected), [true, true]);
      expect(s.events.map((e) => e.id), ['n']);
      expect(s.fetchedAtUtc, h(5));
      expect(isStale(s), isFalse);
    });
  });

  group('ngắt kết nối xóa sạch dữ liệu đã nạp', () {
    test('trực tuyến: về chưa kết nối, không tài khoản/lịch/sự kiện, không còn việc chờ thu hồi', () {
      final s = disconnect(live(), online: true);
      expect(s.status, GcalStatus.disconnected);
      expect(s.account, isNull);
      expect(s.calendars, isEmpty);
      expect(s.events, isEmpty);
      expect(s.revokePending, isFalse);
      expect(overlayEvents(s, from: t0, to: h(48)), isEmpty);
    });
    test('ngoại tuyến: dữ liệu xóa NGAY; thu hồi ở Google chờ có mạng (revokePending)', () {
      final s = disconnect(live(), online: false);
      expect(s.events, isEmpty);
      expect(s.account, isNull);
      expect(s.revokePending, isTrue);
    });
    test('ngắt kết nối khi đang hỏng cũng xóa sạch; ngắt khi chưa kết nối không lỗi', () {
      expect(disconnect(markRevoked(live()), online: true).events, isEmpty);
      expect(disconnect(const GcalState(), online: true).status, GcalStatus.disconnected);
    });
    test('sau khi ngắt, công tắc lớp và lựa chọn trở về mặc định (không giữ dấu vết)', () {
      final s = disconnect(withHideStale(withLayerVisible(live(), false), true), online: true);
      expect((s.layerVisible, s.hideStale), (true, false));
    });
  });
}
