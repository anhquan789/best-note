import 'setting_scopes.dart';

/// SCR-SET-SETUP: tùy chỉnh lần đầu, bỏ qua được từng bước hoặc tất cả, đặt lại được.
enum SetupStep { language, theme, textSize }

const defSetupDone = SettingDef('setup_done', SettingScope.device, false);

/// Đã hỏi gợi ý thiết lập lần đầu (hỏi đúng một lần, dù chọn gì); không bị "Làm lại" của màn thiết lập xóa.
const defSetupOffered = SettingDef('setup_offered', SettingScope.device, false);

/// Đã thấy (đóng hoặc đã tự tạo sự kiện bằng lưới) gợi ý kéo-để-tạo trên lịch tuần. Chỉ lưu trên máy, hiện đúng một lần.
const defWeekDragHintSeen = SettingDef('week_drag_hint_seen', SettingScope.device, false);

/// Đã thấy (đóng hoặc đã giữ nút +) chú thích "Giữ để chọn mẫu" ở danh sách ghi chú. Chỉ lưu trên máy, hiện đúng một lần.
const defNotesFabHintSeen = SettingDef('notes_fab_hint_seen', SettingScope.device, false);

SetupStep? nextStep(SetupStep s) => s.index + 1 < SetupStep.values.length ? SetupStep.values[s.index + 1] : null;
SetupStep? prevStep(SetupStep s) => s.index > 0 ? SetupStep.values[s.index - 1] : null;

bool setupDone(ScopedValues v) => v.valueOf(defSetupDone) == true;
ScopedValues markSetupDone(ScopedValues v) => v.set(defSetupDone, true);
ScopedValues resetSetup(ScopedValues v) => v.reset(defSetupDone);

ScopedValues markSetupOffered(ScopedValues v) => v.set(defSetupOffered, true);

/// Chỉ gợi ý một lần: chưa hoàn tất, chưa bỏ qua và chưa từng được hỏi.
bool shouldOfferSetup(ScopedValues v) => !setupDone(v) && v.valueOf(defSetupOffered) != true;
