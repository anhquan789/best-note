/// Chốt đồng hồ cho việc tự xóa hẳn (Q264). Xóa không hoàn tác nên chỉ chạy khi giờ máy đáng tin so với lần mở trước.
///
/// Lùi quá [_slack], nhảy tới quá [maxGap] hoặc chưa có lần trước → "giữ" [holdFor]: đồng hồ sai thường được hệ điều hành chỉnh lại
/// trong khoảng đó (khi ấy thành lùi giờ và giữ tiếp). Hết thời gian giữ mà giờ vẫn đi tới thì chạy, nên người mở app thưa vẫn được dọn.
const maxGap = Duration(days: 3);
const holdFor = Duration(hours: 24);
const _slack = Duration(hours: 1);

({bool run, DateTime? holdFrom}) purgeGate({required DateTime now, DateTime? last, DateTime? holdFrom}) {
  if (last != null && now.isBefore(last.subtract(_slack))) return (run: false, holdFrom: now);
  if (holdFrom != null) {
    return now.difference(holdFrom) >= holdFor ? (run: true, holdFrom: null) : (run: false, holdFrom: holdFrom);
  }
  if (last == null || now.difference(last) > maxGap) return (run: false, holdFrom: now);
  return (run: true, holdFrom: null);
}
