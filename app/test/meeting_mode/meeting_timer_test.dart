import 'package:best_note/data/meeting/meeting_timer.dart';
import 'package:flutter_test/flutter_test.dart';

final t0 = DateTime.utc(2026, 12, 5, 2);
DateTime at(int min, [int sec = 0]) => t0.add(Duration(minutes: min, seconds: sec));
Duration mins(int n) => Duration(minutes: n);
const items = [AgendaItem(id: 'a', title: 'Mở đầu', planned: Duration(minutes: 10)), AgendaItem(id: 'b', title: 'Ngân sách', planned: Duration(minutes: 5))];

/// SCR-EVN-MEETING: bấm giờ tạm dừng/tiếp tục.
void main() {
  test('bắt đầu: mục đầu chạy, thời gian trôi theo đồng hồ', () {
    final t = MeetingTimer.start(items, t0);
    expect((t.status, t.index), (TimerStatus.running, 0));
    expect(t.elapsedOf(0, at(3)), mins(3));
    expect(t.elapsedOf(1, at(3)), Duration.zero);
    expect(t.remaining(0, at(3)), mins(7));
  });
  test('tạm dừng: thời gian đứng yên; tiếp tục: chạy tiếp, không tính lúc dừng', () {
    var t = MeetingTimer.start(items, t0).pause(at(3));
    expect(t.status, TimerStatus.paused);
    expect(t.elapsedOf(0, at(30)), mins(3));
    t = t.resume(at(30));
    expect(t.status, TimerStatus.running);
    expect(t.elapsedOf(0, at(32)), mins(5));
    expect(t.totalElapsed(at(32)), mins(5));
  });
  test('pause khi đang dừng và resume khi đang chạy: không đổi gì', () {
    final p = MeetingTimer.start(items, t0).pause(at(1));
    expect(p.pause(at(9)).elapsedOf(0, at(20)), mins(1));
    final r = MeetingTimer.start(items, t0);
    expect(r.resume(at(5)).elapsedOf(0, at(6)), mins(6), reason: 'resume khi đang chạy không đặt lại mốc');
  });
  test('mục tiếp theo: chốt mục cũ, chạy mục mới; mục cuối bấm tiếp là kết thúc', () {
    var t = MeetingTimer.start(items, t0).next(at(4));
    expect((t.index, t.status), (1, TimerStatus.running));
    expect(t.elapsedOf(0, at(60)), mins(4), reason: 'mục cũ đã chốt');
    expect(t.elapsedOf(1, at(6)), mins(2));
    t = t.next(at(7));
    expect(t.status, TimerStatus.finished);
    expect(t.elapsedOf(1, at(99)), mins(3));
    expect(t.totalElapsed(at(99)), mins(7));
  });
  test('next khi đang dừng: sang mục sau ở trạng thái dừng', () {
    final t = MeetingTimer.start(items, t0).pause(at(2)).next(at(5));
    expect((t.index, t.status), (1, TimerStatus.paused));
    expect(t.elapsedOf(1, at(50)), Duration.zero);
  });
  test('vượt giờ: tính phần dư, không âm', () {
    final t = MeetingTimer.start(items, t0);
    expect(t.overrun(0, at(4)), Duration.zero);
    expect(t.overrun(0, at(13)), mins(3));
    expect(t.remaining(0, at(13)), Duration.zero);
  });
  test('kết thúc sớm: đóng mục đang chạy; sau đó mọi thao tác không đổi', () {
    final t = MeetingTimer.start(items, t0).finish(at(2));
    expect(t.status, TimerStatus.finished);
    expect(t.pause(at(3)).status, TimerStatus.finished);
    expect(t.resume(at(3)).status, TimerStatus.finished);
    expect(t.next(at(3)).elapsedOf(0, at(9)), mins(2));
  });
  test('đồng hồ lùi (giờ máy chỉnh): không ra thời gian âm', () {
    final t = MeetingTimer.start(items, at(10));
    expect(t.elapsedOf(0, at(5)), Duration.zero);
  });
  test('chương trình rỗng: một mục "Cuộc họp" không giới hạn không cần; start với danh sách rỗng ném lỗi', () {
    expect(() => MeetingTimer.start(const [], t0), throwsArgumentError);
  });
}
