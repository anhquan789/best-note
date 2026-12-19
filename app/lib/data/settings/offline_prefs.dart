import 'setting_scopes.dart';

const offlineMonthChoices = [1, 3, 6, 12];

/// Tải sẵn để dùng ngoại tuyến: không gian nào giữ bản sao trên máy và bao nhiêu tháng lịch. Cài đặt của MÁY này.
class OfflinePrefs {
  const OfflinePrefs({this.workspaceIds = const [], this.months = 3});
  final List<String> workspaceIds;
  final int months;
}

/// Số tháng hợp lệ gần nhất (hòa thì chọn lớn hơn).
int snapMonths(int m) {
  var best = offlineMonthChoices.first;
  for (final c in offlineMonthChoices) {
    final dc = (c - m).abs(), db = (best - m).abs();
    if (dc < db || (dc == db && c > best)) best = c;
  }
  return best;
}

OfflinePrefs readOfflinePrefs(ScopedValues v) => OfflinePrefs(
  workspaceIds: List<String>.from(v.valueOf(defOfflineWorkspaces) as List),
  months: v.valueOf(defOfflineMonths) as int,
);

ScopedValues writeOfflinePrefs(ScopedValues v, OfflinePrefs p) => v
    .set(defOfflineWorkspaces, p.workspaceIds)
    .set(defOfflineMonths, snapMonths(p.months));

/// Bật/tắt giữ sẵn một không gian. Mã không có trong [known] bị bỏ qua; kết quả không trùng và giữ thứ tự thêm.
OfflinePrefs toggleOfflineWorkspacePrefs(
  OfflinePrefs p,
  String id, {
  required Set<String> known,
}) {
  if (!known.contains(id)) return p;
  final has = p.workspaceIds.contains(id);
  return OfflinePrefs(
    workspaceIds: has
        ? [
            for (final w in p.workspaceIds)
              if (w != id) w,
          ]
        : [...p.workspaceIds, id],
    months: p.months,
  );
}
