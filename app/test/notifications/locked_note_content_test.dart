import 'package:best_note/l10n/l10n.dart' show viLocalizations;
import 'package:best_note/core/theme/app_theme.dart';
import 'package:best_note/data/fake/fake_notification_inbox_repository.dart';
import 'package:best_note/data/models/calendar_event.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/notifications/inbox.dart';
import 'package:best_note/data/notifications/notification_prefs.dart';
import 'package:best_note/data/providers/inbox_providers.dart';
import 'package:best_note/data/providers/note_lock_providers.dart';
import 'package:best_note/data/providers/reminder_providers.dart' show releaseModeProvider;
import 'package:best_note/data/reminders/reminder_coordinator.dart';
import 'package:best_note/data/security/note_lock.dart';
import 'package:best_note/features/notifications/notifications_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/test_fonts.dart';

const vn = 'Asia/Ho_Chi_Minh';
final t0 = DateTime.utc(2026, 12, 10, 3);

const secretTitle = 'Lương quý 4 của Hà';
const secretBody = 'Tăng 15% từ tháng 1';

class _Repo extends FakeNotificationInboxRepository {
  _Repo() : super(FakeInboxScenario.normal, t0);
  @override
  Future<List<InboxItem>> load() async => [
        InboxItem(id: 'a', kind: NotifyKind.mention, title: secretTitle, body: secretBody, atUtc: t0, noteId: 'secret'),
        InboxItem(id: 'b', kind: NotifyKind.reply, title: 'Bình thường', body: 'Không khóa', atUtc: t0, noteId: 'open'),
        InboxItem(id: 'c', kind: NotifyKind.invited, title: 'Mời họp', body: 'Không gắn ghi chú', atUtc: t0),
      ];
}

class _Locks extends NoteLockSettingsNotifier {
  _Locks(this.m);
  final Map<String, NoteLockSettings> m;
  @override
  Map<String, NoteLockSettings> build() => m;
}

ProviderContainer boot(Map<String, NoteLockSettings> locks) {
  final c = ProviderContainer(overrides: [
    inboxRepositoryProvider.overrideWithValue(_Repo()),
    releaseModeProvider.overrideWithValue(false),
    noteLockSettingsProvider.overrideWith(() => _Locks(locks)),
  ]);
  addTearDown(c.dispose);
  c.listen(inboxProvider, (_, _) {});
  return c;
}

/// Thông báo/lời nhắc của ghi chú đang khóa + "Ẩn xem trước" không bao giờ lộ nội dung ghi chú (cùng quy tắc với danh sách, tìm kiếm, liên kết ngược).
void main() {
  setUpAll(loadTestFonts);

  group('hộp thông báo', () {
    test('mục gắn ghi chú đang khóa + ẩn xem trước: bị ẩn, đánh dấu là do ghi chú khóa; không lộ tiêu đề/nội dung', () async {
      final c = boot({'secret': const NoteLockSettings(enabled: true)});
      final items = await c.read(inboxProvider.future);
      final a = items.firstWhere((e) => e.id == 'a');
      expect((a.hidden, a.lockedNote), (true, true));
      final d = displayText(a);
      expect('${d.title}${d.body}', isNot(contains('Lương')));
      expect('${d.title}${d.body}', isNot(contains('15%')));
    });
    test('câu bảo vệ cho ghi chú khóa khác với câu "không còn quyền"', () async {
      final c = boot({'secret': const NoteLockSettings(enabled: true)});
      final locked = displayText((await c.read(inboxProvider.future)).firstWhere((e) => e.id == 'a'));
      final noAccess = displayText(InboxItem(id: 'x', kind: NotifyKind.mention, title: 't', body: 'b', atUtc: _t, hidden: true));
      expect(locked.title, isNot(noAccess.title));
      expect(locked.title, 'Ghi chú này đang khóa');
    });
    test('không phụ thuộc phiên mở khóa: ghi chú đã mở khóa trong phiên vẫn bị ẩn trong hộp thư', () async {
      final c = boot({'secret': const NoteLockSettings(enabled: true)});
      expect(c.read(noteLockSettingsProvider)['secret']!.enabled, isTrue);
      final items = await c.read(inboxProvider.future);
      expect(items.firstWhere((e) => e.id == 'a').hidden, isTrue);
    });
    test('tắt "Ẩn xem trước": hiện như cũ', () async {
      final c = boot({'secret': const NoteLockSettings(enabled: true, hidePreview: false)});
      final a = (await c.read(inboxProvider.future)).firstWhere((e) => e.id == 'a');
      expect((a.hidden, displayText(a).title), (false, secretTitle));
    });
    test('ghi chú không khóa, mục không gắn ghi chú, ghi chú khác: như cũ', () async {
      final c = boot({'secret': const NoteLockSettings(enabled: true)});
      final items = await c.read(inboxProvider.future);
      expect(items.firstWhere((e) => e.id == 'b').hidden, isFalse);
      expect(items.firstWhere((e) => e.id == 'c').hidden, isFalse);
      final none = boot(const {});
      expect((await none.read(inboxProvider.future)).any((e) => e.hidden), isFalse);
    });
    test('đang khóa nhưng bật rồi tắt khóa (enabled=false): hiện lại', () async {
      final c = boot({'secret': const NoteLockSettings(hidePreview: true)});
      expect((await c.read(inboxProvider.future)).firstWhere((e) => e.id == 'a').hidden, isFalse);
    });
    test('đánh dấu đã đọc giữ nguyên trạng thái ẩn', () async {
      final c = boot({'secret': const NoteLockSettings(enabled: true)});
      await c.read(inboxProvider.future);
      await c.read(inboxProvider.notifier).markRead('a');
      final a = c.read(inboxProvider).requireValue.firstWhere((e) => e.id == 'a');
      expect((a.read, a.hidden, a.lockedNote), (true, true, true));
    });
    testWidgets('màn hình: ghi chú khóa chỉ hiện câu bảo vệ, không có chữ nội dung', (tester) async {
      await tester.binding.setSurfaceSize(const Size(402, 1200));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final c = boot({'secret': const NoteLockSettings(enabled: true)});
      await tester.pumpWidget(UncontrolledProviderScope(container: c, child: MaterialApp(theme: buildTheme(Brightness.light), home: const NotificationsPage())));
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
      expect(find.textContaining('Lương'), findsNothing);
      expect(find.textContaining('15%'), findsNothing);
      expect(find.text('Ghi chú này đang khóa'), findsOneWidget);
      await tester.pump(const Duration(seconds: 1));
    });
  });

  group('lời nhắc việc trong ghi chú khóa', () {
    final now = DateTime.utc(2026, 12, 9, 5);
    DayTask task(String id, String title, String noteId) => DayTask.timed(id: id, title: title, dueUtc: DateTime.utc(2026, 12, 10, 3), tz: vn, noteId: noteId, remindMinutes: 15);

    test('việc thuộc ghi chú bị ẩn: nội dung nhắc là tiêu đề chung, tuyệt đối không có tiêu đề việc', () {
      final p = planAllReminders(const [], [task('t1', secretTitle, 'secret')], now: now, viewerTz: vn, hiddenNoteIds: {'secret'});
      expect(p, hasLength(1));
      expect(p.single.title, viLocalizations().reminderLockedTitle);
      expect(p.single.title, isNot(contains('Lương')));
      expect(viLocalizations().reminderLockedTitle, 'Nhắc việc trong ghi chú đã khóa');
    });
    test('giờ nhắc không đổi (chỉ che nội dung)', () {
      final open = planAllReminders(const [], [task('t1', 'Việc', 'n')], now: now, viewerTz: vn);
      final hidden = planAllReminders(const [], [task('t1', 'Việc', 'n')], now: now, viewerTz: vn, hiddenNoteIds: {'n'});
      expect(hidden.single.fireAtUtc, open.single.fireAtUtc);
    });
    test('việc ở ghi chú khác, việc không gắn ghi chú, hoặc không có ghi chú nào bị ẩn: giữ tiêu đề', () {
      final tasks = [task('t1', 'Việc A', 'open'), task('t2', 'Việc B', ''), task('t3', secretTitle, 'secret')];
      final p = planAllReminders(const [], tasks, now: now, viewerTz: vn, hiddenNoteIds: {'secret'});
      expect(p.map((r) => r.title).toSet(), {'Việc A', 'Việc B', viLocalizations().reminderLockedTitle});
      final none = planAllReminders(const [], tasks, now: now, viewerTz: vn);
      expect(none.map((r) => r.title), containsAll(['Việc A', 'Việc B', secretTitle]));
    });
    test('nhắc sự kiện (tiêu đề sự kiện, không phải nội dung ghi chú) không bị che', () {
      final e = CalendarEvent.timed(id: 'e', title: 'Họp sáng', startUtc: DateTime.utc(2026, 12, 10, 3), endUtc: DateTime.utc(2026, 12, 10, 4), tz: vn, noteId: 'secret', reminders: const [30]);
      final p = planAllReminders([e], const [], now: now, viewerTz: vn, hiddenNoteIds: {'secret'});
      expect(p.single.title, 'Họp sáng');
    });
    test('kết hợp với lựa chọn thông báo: vẫn che nội dung và áp giờ yên lặng', () {
      final late = DayTask.timed(id: 't9', title: secretTitle, dueUtc: DateTime.utc(2026, 12, 10, 23), tz: vn, noteId: 'secret', remindMinutes: 0); // 06:00 giờ VN ngày 11 = trong giờ yên lặng
      final p = planAllReminders(const [], [late], now: now, viewerTz: vn, prefs: const NotificationPrefs(), hiddenNoteIds: {'secret'});
      expect(p.single.title, isNot(secretTitle));
      expect(p.single.silent, isTrue, reason: 'đến trong giờ yên lặng nên im lặng, không bỏ');
    });
  });
}

final _t = DateTime.utc(2026, 12, 10, 3);
