import '../models/member.dart';

/// SCR-EDIT-PRESENCE: ai đang xem ghi chú. Logic thuần.
enum PresenceActivity { viewing, typing }

/// Một mục từ cổng hiện diện: chỉ mã thành viên và trạng thái (tên lấy từ danh sách thành viên của không gian).
class PresenceEntry {
  const PresenceEntry(this.memberId, this.activity);
  final String memberId;
  final PresenceActivity activity;
}

class PresenceViewer {
  const PresenceViewer({required this.member, required this.activity, required this.isMe});
  final Member member;
  final PresenceActivity activity;
  final bool isMe;
}

/// Mốc tối đa hình đại diện ở thanh tóm tắt; người còn lại gộp thành "+N".
const maxPresenceAvatars = 3;

/// Danh sách người đang xem theo thứ tự hiển thị: mình đầu tiên (kể cả khi cổng không liệt kê), rồi người đang gõ, rồi người đang xem.
/// Mục trùng chỉ lấy một lần (ưu tiên đang gõ); người không còn trong không gian bị bỏ.
List<PresenceViewer> resolveViewers(List<PresenceEntry> entries, List<Member> members, {required String meId}) {
  final byId = {for (final m in members) m.id: m};
  final activity = <String, PresenceActivity>{};
  for (final e in entries) {
    if (!byId.containsKey(e.memberId)) continue;
    final cur = activity[e.memberId];
    if (cur == null || e.activity == PresenceActivity.typing) activity[e.memberId] = e.activity;
  }
  final out = <PresenceViewer>[];
  final meMember = byId[meId];
  if (meMember != null) out.add(PresenceViewer(member: meMember, activity: activity[meId] ?? PresenceActivity.viewing, isMe: true));
  for (final a in [PresenceActivity.typing, PresenceActivity.viewing]) {
    for (final e in activity.entries) {
      if (e.key != meId && e.value == a) out.add(PresenceViewer(member: byId[e.key]!, activity: a, isMe: false));
    }
  }
  return out;
}

class PresenceSummary {
  const PresenceSummary({required this.avatars, required this.extra, required this.total});
  final List<PresenceViewer> avatars;
  final int extra, total;
}

PresenceSummary summarize(List<PresenceViewer> viewers, {int maxAvatars = maxPresenceAvatars}) {
  final shown = viewers.take(maxAvatars).toList();
  return PresenceSummary(avatars: shown, extra: viewers.length - shown.length, total: viewers.length);
}

/// Ngoại tuyến thì không hiện ai (và không báo lỗi); ghi chú đang khóa thì không lộ tên người xem.
bool presenceVisible({required bool offline, required bool locked}) => !offline && !locked;

/// Nhãn gọn cho trình đọc màn hình: tên tối đa [maxPresenceAvatars] người và số người còn lại.
String presenceLabel(PresenceSummary s, {required String meLabel}) {
  final names = [for (final v in s.avatars) v.isMe ? meLabel : v.member.name].join(', ');
  return s.extra > 0 ? 'Đang xem: $names và ${s.extra} người khác' : 'Đang xem: $names';
}
