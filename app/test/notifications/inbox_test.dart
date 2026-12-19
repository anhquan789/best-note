import 'package:best_note/data/notifications/inbox.dart';
import 'package:best_note/data/notifications/notification_prefs.dart';
import 'package:flutter_test/flutter_test.dart';

const vn = 'Asia/Ho_Chi_Minh';
InboxItem it(String id, DateTime at, {NotifyKind kind = NotifyKind.invited, bool read = false, bool hidden = false}) => InboxItem(id: id, kind: kind, title: 'Tiêu đề $id', body: 'Nội dung bí mật $id', atUtc: at, read: read, hidden: hidden);

/// SCR-NOTIF-LIST: thứ tự, đã đọc, nhóm ngày, lọc theo lựa chọn, không lộ nội dung khi mất quyền.
void main() {
  final t0 = DateTime.utc(2026, 12, 10, 3); // 10:00 giờ Việt Nam ngày 10/12

  test('sắp mới nhất trước; hòa thì theo id; không đổi danh sách gốc', () {
    final input = [it('b', t0), it('a', t0), it('c', t0.add(const Duration(hours: 1)))];
    expect(sortInbox(input).map((e) => e.id), ['c', 'a', 'b']);
    expect(input.map((e) => e.id), ['b', 'a', 'c']);
  });

  test('đếm chưa đọc; đánh dấu một mục; đánh dấu tất cả', () {
    final items = [it('a', t0), it('b', t0, read: true), it('c', t0)];
    expect(unreadCount(items), 2);
    final one = markRead(items, 'a');
    expect(one.firstWhere((e) => e.id == 'a').read, isTrue);
    expect(unreadCount(one), 1);
    expect(unreadCount(markAllRead(items)), 0);
    expect(items.first.read, isFalse, reason: 'bất biến');
  });
  test('đánh dấu mã không có: không đổi gì; danh sách rỗng', () {
    final items = [it('a', t0)];
    expect(unreadCount(markRead(items, 'zz')), 1);
    expect(unreadCount(const []), 0);
    expect(markAllRead(const []), isEmpty);
  });

  group('nhóm theo ngày của người xem', () {
    test('hôm nay, hôm qua, trước đó — theo giờ Việt Nam chứ không theo UTC', () {
      final today = it('t', DateTime.utc(2026, 12, 9, 20)); // 03:00 ngày 10 giờ VN
      final yesterday = it('y', DateTime.utc(2026, 12, 9, 16, 59)); // 23:59 ngày 9 giờ VN
      final earlier = it('e', DateTime.utc(2026, 12, 8, 3));
      expect(dayOf(today, nowUtc: t0, viewerTz: vn), InboxDay.today);
      expect(dayOf(yesterday, nowUtc: t0, viewerTz: vn), InboxDay.yesterday);
      expect(dayOf(earlier, nowUtc: t0, viewerTz: vn), InboxDay.earlier);
    });
    test('mốc nửa đêm giờ VN: 00:00 ngày 10 là hôm nay, 23:59:59 ngày 9 là hôm qua', () {
      expect(dayOf(it('a', DateTime.utc(2026, 12, 9, 17)), nowUtc: t0, viewerTz: vn), InboxDay.today);
      expect(dayOf(it('b', DateTime.utc(2026, 12, 9, 16, 59, 59)), nowUtc: t0, viewerTz: vn), InboxDay.yesterday);
    });
    test('thời điểm ở tương lai (lệch đồng hồ) coi là hôm nay', () {
      expect(dayOf(it('f', t0.add(const Duration(days: 2))), nowUtc: t0, viewerTz: vn), InboxDay.today);
    });
    test('groupInbox giữ thứ tự mới nhất trước trong từng nhóm và bỏ nhóm rỗng', () {
      final g = groupInbox([it('old', DateTime.utc(2026, 12, 1)), it('a', t0), it('b', t0.add(const Duration(minutes: 5)))], nowUtc: t0, viewerTz: vn);
      expect(g[InboxDay.today]!.map((e) => e.id), ['b', 'a']);
      expect(g[InboxDay.earlier]!.map((e) => e.id), ['old']);
      expect(g.containsKey(InboxDay.yesterday), isFalse);
    });
  });

  test('visibleFor: loại đã tắt không hiện trong hộp (kể cả mục bị ẩn)', () {
    final items = [it('a', t0), it('b', t0, kind: NotifyKind.mention), it('c', t0, kind: NotifyKind.mention, hidden: true), it('d', t0, kind: NotifyKind.task)];
    final prefs = const NotificationPrefs().withKind(NotifyKind.mention, false);
    expect(visibleFor(items, prefs).map((e) => e.id), ['a', 'd']);
    expect(visibleFor(items, const NotificationPrefs()).length, 4);
  });

  group('displayText', () {
    test('bình thường: tiêu đề và nội dung thật', () {
      final r = displayText(it('a', t0));
      expect((r.title, r.body), ('Tiêu đề a', 'Nội dung bí mật a'));
    });
    test('mất quyền: chỉ câu bảo vệ, tuyệt đối không có nội dung gốc', () {
      final r = displayText(it('a', t0, hidden: true));
      expect(r.title, 'Bạn không còn quyền xem mục này');
      expect(r.body, 'Nội dung đã được ẩn để bảo vệ không gian làm việc. Liên hệ quản trị viên nếu bạn cần xem lại.');
      expect('${r.title}${r.body}', isNot(contains('bí mật')));
      expect('${r.title}${r.body}', isNot(contains('Tiêu đề a')));
    });
  });
}
