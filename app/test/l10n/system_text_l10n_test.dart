import 'package:best_note/data/notifications/notification_prefs.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:best_note/data/notifications/inbox.dart';
import 'package:best_note/data/reminders/event_reminders.dart';
import 'package:best_note/data/reminders/reminder_coordinator.dart';
import 'package:best_note/l10n/app_localizations.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

AppLocalizations l(String c) => lookupAppLocalizations(Locale(c));

/// WP-18 lát 3: nội dung thông báo hệ thống (nhắc việc, hộp thông báo) theo ngôn ngữ đang chọn.
void main() {
  final t0 = DateTime.utc(2026, 10, 1);

  test('câu bảo vệ trong hộp thông báo đổi theo ngôn ngữ; mặc định vẫn là tiếng Việt', () {
    final locked = InboxItem(id: 'a', kind: NotifyKind.mention, title: 't', body: 'b', atUtc: t0, hidden: true, lockedNote: true);
    final noAccess = InboxItem(id: 'b', kind: NotifyKind.mention, title: 't', body: 'b', atUtc: t0, hidden: true);
    expect(displayText(locked).title, 'Ghi chú này đang khóa');
    expect(displayText(locked, l('en')).title, 'This note is locked');
    expect(displayText(noAccess, l('en')).title, 'You no longer have access to this item');
    expect(displayText(locked, l('ja')).title, isNot(displayText(locked, l('en')).title));
    expect(displayText(noAccess, l('ja')).body, contains('ワークスペース'));
  });

  test('tiêu đề nhắc việc của ghi chú khóa theo ngôn ngữ', () {
    DayTask task() => DayTask.timed(id: 't1', title: 'Bí mật', noteId: 'secret', dueUtc: DateTime.utc(2026, 12, 10, 3), tz: 'Asia/Ho_Chi_Minh', remindMinutes: 15);
    final now = DateTime.utc(2026, 12, 9, 5);
    String title(AppLocalizations? x) => planAllReminders(const [], [task()], now: now, viewerTz: 'Asia/Ho_Chi_Minh', hiddenNoteIds: {'secret'}, l10n: x).single.title;
    expect(title(null), 'Nhắc việc trong ghi chú đã khóa');
    expect(title(l('en')), 'Reminder in a locked note');
    expect(title(l('ja')), isNot(title(l('en'))));
  });

  test('nhãn thời điểm nhắc theo ngôn ngữ', () {
    expect((reminderLabel(0), reminderLabel(90), reminderLabel(1440)), ('Khi bắt đầu', '90 phút', '1 ngày'));
    expect((reminderLabel(0, l('en')), reminderLabel(90, l('en')), reminderLabel(1440, l('en')), reminderLabel(20160, l('en'))), ('At start', '90 min', '1 day', '2 weeks'));
    expect((reminderLabel(60, l('ja')), reminderLabel(10080, l('ja'))), ('1時間', '1週間'));
  });
}
