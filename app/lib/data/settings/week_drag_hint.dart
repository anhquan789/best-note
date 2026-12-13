import 'setting_scopes.dart';

/// Đã thấy (đóng hoặc đã tự tạo sự kiện bằng lưới) gợi ý kéo-để-tạo trên lịch tuần. Chỉ lưu trên máy, hiện đúng một lần.
const defWeekDragHintSeen = SettingDef(
  'week_drag_hint_seen',
  SettingScope.device,
  false,
);
