import 'setting_scopes.dart';

const offlineMonthChoices = [1, 3, 6, 12];

/// Tải sẵn để dùng ngoại tuyến: không gian nào giữ bản sao trên máy và bao nhiêu tháng lịch. Cài đặt của MÁY này.
class OfflinePrefs {
  const OfflinePrefs({this.workspaceIds = const [], this.months = 3});
  final List<String> workspaceIds;
  final int months;
}

/// Số tháng hợp lệ gần nhất (hòa thì chọn lớn hơn).
int snapMonths(int m) => throw UnimplementedError();

OfflinePrefs readOfflinePrefs(ScopedValues v) => throw UnimplementedError();

ScopedValues writeOfflinePrefs(ScopedValues v, OfflinePrefs p) => throw UnimplementedError();

/// Bật/tắt giữ sẵn một không gian. Mã không có trong [known] bị bỏ qua; kết quả không trùng và giữ thứ tự thêm.
OfflinePrefs toggleOfflineWorkspace(OfflinePrefs p, String id, {required Set<String> known}) => throw UnimplementedError();
