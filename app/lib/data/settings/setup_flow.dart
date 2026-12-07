import 'setting_scopes.dart';

/// SCR-SET-SETUP: tùy chỉnh lần đầu, bỏ qua được từng bước hoặc tất cả, đặt lại được.
enum SetupStep { language, theme, textSize }

const defSetupDone = SettingDef('setup_done', SettingScope.device, false);

SetupStep? nextStep(SetupStep s) => s.index + 1 < SetupStep.values.length ? SetupStep.values[s.index + 1] : null;
SetupStep? prevStep(SetupStep s) => s.index > 0 ? SetupStep.values[s.index - 1] : null;

bool setupDone(ScopedValues v) => v.valueOf(defSetupDone) == true;
ScopedValues markSetupDone(ScopedValues v) => v.set(defSetupDone, true);
ScopedValues resetSetup(ScopedValues v) => v.reset(defSetupDone);

/// Chỉ gợi ý khi lần đầu: chưa hoàn tất hoặc bỏ qua.
bool shouldOfferSetup(ScopedValues v) => !setupDone(v);
