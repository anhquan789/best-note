/// Mỗi cài đặt chỉ có hiệu lực ở MỘT phạm vi.
enum SettingScope { device, account, workspace }

class SettingDef {
  const SettingDef(this.id, this.scope, this.defaultValue);
  final String id;
  final SettingScope scope;

  /// int, bool, String hoặc List<String>. Kiểu của mặc định là kiểu duy nhất được lưu.
  final Object defaultValue;
}

const defLanguage = SettingDef('language', SettingScope.account, 'vi');
const defDarkTheme = SettingDef('dark_theme', SettingScope.device, false);
const defTrashDays = SettingDef('trash_days', SettingScope.workspace, 30);
const defNavItems = SettingDef('nav_items', SettingScope.device, 3);
const defOfflineMonths = SettingDef('offline_months', SettingScope.device, 3);
const defOfflineWorkspaces = SettingDef('offline_workspaces', SettingScope.device, <String>[]);

const settingDefs = [defLanguage, defDarkTheme, defTrashDays, defNavItems, defOfflineMonths, defOfflineWorkspaces];

/// Giá trị đã chỉnh, theo phạm vi. Cài đặt không gian được tách theo mã không gian (không rò giữa các không gian).
class ScopedValues {
  const ScopedValues([this.raw = const {}]);
  final Map<String, Object> raw;

  /// Giá trị hiện hành (mặc định nếu chưa chỉnh). Cài đặt phạm vi không gian cần [workspaceId].
  Object valueOf(SettingDef d, {String? workspaceId}) => throw UnimplementedError();

  /// Ghi giá trị (không sửa đối tượng này). Sai kiểu hoặc thiếu [workspaceId] khi cần thì ném [ArgumentError].
  ScopedValues set(SettingDef d, Object value, {String? workspaceId}) => throw UnimplementedError();

  /// Về mặc định cho một cài đặt.
  ScopedValues reset(SettingDef d, {String? workspaceId}) => throw UnimplementedError();

  /// Về mặc định cho cả phạm vi (phạm vi không gian chỉ cho [workspaceId] đó).
  ScopedValues resetScope(SettingScope s, {String? workspaceId}) => throw UnimplementedError();

  /// Các cài đặt đang khác mặc định trong ngữ cảnh này (máy, tài khoản, và không gian [workspaceId]).
  List<SettingDef> changed({String? workspaceId}) => throw UnimplementedError();

  Map<String, Object?> toJson() => throw UnimplementedError();

  /// Đọc khoan dung: khóa lạ, sai kiểu, JSON hỏng đều bị bỏ (về mặc định).
  static ScopedValues tryParse(String? s) => throw UnimplementedError();
}

class Resolved {
  const Resolved(this.value, {required this.byWorkspace});
  final Object value;

  /// Quy tắc của không gian đang ghi đè lựa chọn của người dùng (phải có chú thích).
  final bool byWorkspace;
}

/// Giá trị hiệu lực: quy tắc của không gian [workspaceRule] (nếu có) thắng cài đặt cá nhân.
Resolved resolve(SettingDef d, ScopedValues v, {String? workspaceId, Object? workspaceRule}) => throw UnimplementedError();
