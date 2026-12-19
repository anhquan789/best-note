import 'package:best_note/data/meeting/meeting_tasks.dart';
import 'package:best_note/data/models/day_task.dart';
import 'package:flutter_test/flutter_test.dart';

final today = DateTime(2026, 12, 4);
const tz = 'Asia/Ho_Chi_Minh';

MeetingSource src(String id, int daysAgo, {String? title}) => MeetingSource(eventId: id, title: title ?? 'Họp $id', day: DateTime(today.year, today.month, today.day - daysAgo), noteId: 'note-$id');

DayTask task(String id, String note, int dueOffset, {bool done = false, String who = 'u1', String title = ''}) {
  final d = DateTime(today.year, today.month, today.day + dueOffset);
  return DayTask.dated(id: id, title: title.isEmpty ? 'Việc $id' : title, dueDate: d, done: done, assigneeId: who, noteId: note, blockId: 'b-$id');
}

List<String> ids(Iterable<MeetingTask> l) => [for (final x in l) x.task.id];

/// SCR-MEET-TODO: việc từ cuộc họp.
void main() {
  final m1 = src('m1', 3), m2 = src('m2', 10);
  final sources = {'note-m1': m1, 'note-m2': m2};

  group('meetingTasks', () {
    test('chỉ lấy việc gắn với ghi chú họp; việc tự do và việc của ghi chú khác bị bỏ', () {
      final r = meetingTasks(
        tasks: [task('a', 'note-m1', 0), task('b', '', 0), task('c', 'note-khac', 0), task('d', 'note-m2', 1)],
        sourceByNote: sources,
        tz: tz,
        today: today,
      );
      expect(ids(r), ['a', 'd']);
      expect(r.first.source.eventId, 'm1');
    });

    test('dueDays: âm khi quá hạn, 0 hôm nay, dương khi sắp tới (theo ngày của người xem)', () {
      final r = meetingTasks(tasks: [task('a', 'note-m1', -3), task('b', 'note-m1', 0), task('c', 'note-m1', 5)], sourceByNote: sources, tz: tz, today: today);
      expect([for (final x in r) x.dueDays], [-3, 0, 5]);
    });

    test('việc có giờ tính hạn theo múi giờ người xem (23:30 UTC hôm qua = 06:30 hôm nay ở Việt Nam)', () {
      final t = DayTask.timed(id: 't', title: 'Có giờ', dueUtc: DateTime.utc(2026, 12, 3, 23, 30), tz: tz, noteId: 'note-m1');
      expect(meetingTasks(tasks: [t], sourceByNote: sources, tz: tz, today: today).single.dueDays, 0);
      expect(meetingTasks(tasks: [t], sourceByNote: sources, tz: 'UTC', today: today).single.dueDays, -1);
    });

    test('không có việc hoặc không có cuộc họp: rỗng', () {
      expect(meetingTasks(tasks: const [], sourceByNote: sources, tz: tz, today: today), isEmpty);
      expect(meetingTasks(tasks: [task('a', 'note-m1', 0)], sourceByNote: const {}, tz: tz, today: today), isEmpty);
    });
  });

  group('filterMeetingTasks và tiến độ', () {
    final all = meetingTasks(
      tasks: [task('a', 'note-m1', -1, who: 'u1'), task('b', 'note-m1', 0, who: 'u2'), task('c', 'note-m2', 2, who: 'u1', done: true), task('d', 'note-m2', 9, who: 'u2', done: true)],
      sourceByNote: sources,
      tz: tz,
      today: today,
    );

    test('mặc định ẩn việc đã xong, mọi người', () {
      expect(ids(filterMeetingTasks(all)), ['a', 'b']);
    });

    test('hiện việc đã xong', () {
      expect(ids(filterMeetingTasks(all, showDone: true)), ['a', 'b', 'c', 'd']);
    });

    test('lọc theo người nhận ("Của tôi")', () {
      expect(ids(filterMeetingTasks(all, assigneeId: 'u1')), ['a']);
      expect(ids(filterMeetingTasks(all, assigneeId: 'u1', showDone: true)), ['a', 'c']);
      expect(filterMeetingTasks(all, assigneeId: 'u9'), isEmpty);
    });

    test('tiến độ tính trên MỌI việc của người đó, không phụ thuộc việc đang hiện', () {
      final p = meetingTaskProgress(all);
      expect((p.done, p.total), (2, 4));
      expect(p.fraction, .5);
      final mine = meetingTaskProgress(all, assigneeId: 'u1');
      expect((mine.done, mine.total), (1, 2));
      final none = meetingTaskProgress(all, assigneeId: 'u9');
      expect((none.done, none.total, none.fraction), (0, 0, 0));
    });
  });

  group('groupMeetingTasks', () {
    final all = meetingTasks(
      tasks: [
        task('over1', 'note-m1', -5),
        task('over2', 'note-m2', -1),
        task('today', 'note-m1', 0),
        task('week', 'note-m2', 6),
        task('later', 'note-m1', 7),
        task('doneOld', 'note-m2', -2, done: true),
        task('doneFuture', 'note-m1', 3, done: true),
      ],
      sourceByNote: sources,
      tz: tz,
      today: today,
    );

    test('theo cuộc họp: họp mới nhất trước; trong nhóm việc chưa xong trước (hạn gần nhất trước), việc xong cuối', () {
      final g = groupMeetingTasks(all, MeetingTaskGrouping.byMeeting);
      expect([for (final x in g) x.source!.eventId], ['m1', 'm2']);
      expect(ids(g[0].tasks), ['over1', 'today', 'later', 'doneFuture']);
      expect(ids(g[1].tasks), ['over2', 'week', 'doneOld']);
      expect(g.every((x) => x.bucket == null), isTrue);
    });

    test('theo hạn: quá hạn, hôm nay, trong tuần (1..6), sau đó, rồi đã xong; nhóm rỗng bị bỏ', () {
      final g = groupMeetingTasks(all, MeetingTaskGrouping.byDue);
      expect([for (final x in g) x.bucket], [MeetingDueBucket.overdue, MeetingDueBucket.today, MeetingDueBucket.week, MeetingDueBucket.later, MeetingDueBucket.done]);
      expect(ids(g[0].tasks), ['over1', 'over2'], reason: 'quá hạn lâu nhất trước');
      expect(ids(g[1].tasks), ['today']);
      expect(ids(g[2].tasks), ['week']);
      expect(ids(g[3].tasks), ['later']);
      expect(ids(g[4].tasks), ['doneOld', 'doneFuture'], reason: 'mọi việc đã xong vào nhóm riêng, hạn cũ trước');
      expect(g.every((x) => x.source == null), isTrue);
    });

    test('nhóm rỗng không xuất hiện', () {
      final only = meetingTasks(tasks: [task('a', 'note-m1', 0)], sourceByNote: sources, tz: tz, today: today);
      expect([for (final x in groupMeetingTasks(only, MeetingTaskGrouping.byDue)) x.bucket], [MeetingDueBucket.today]);
      expect(groupMeetingTasks(const [], MeetingTaskGrouping.byMeeting), isEmpty);
      expect(groupMeetingTasks(const [], MeetingTaskGrouping.byDue), isEmpty);
    });

    test('hai cuộc họp cùng ngày: sắp theo mã để thứ tự ổn định', () {
      final a = src('a', 1), b = src('b', 1);
      final t = meetingTasks(tasks: [task('x', 'note-b', 0), task('y', 'note-a', 0)], sourceByNote: {'note-a': a, 'note-b': b}, tz: tz, today: today);
      expect([for (final g in groupMeetingTasks(t, MeetingTaskGrouping.byMeeting)) g.source!.eventId], ['a', 'b']);
    });
  });
}
